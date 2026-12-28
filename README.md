# DevOps Project 01: Java login app on AWS, built with Terraform

A rebuild of [NotHarshhaa/DevOps-Projects / DevOps-Project-01](https://github.com/NotHarshhaa/DevOps-Projects/tree/master/DevOps-Project-01)
where **every piece of infrastructure is code**. The original walks through the AWS console and CLI by hand. Here a single
`terraform apply` builds the whole three-tier stack.

## Architecture

```
                Internet
                   |
            +--------------+       public subnets (2 AZs)
            |     ALB      |       HTTP :80 (HTTPS :443 + redirect when a certificate is supplied)
            +--------------+
                   | :8080
      +------------------------+   private subnets (2 AZs)
      |  Auto Scaling group    |   Amazon Linux 2023, Java 17, Tomcat 9, app WAR (ROOT.war)
      |  (EC2, IMDSv2, SSM)    |   outbound via NAT gateway, S3 via gateway endpoint
      +------------------------+
                   | :3306
            +--------------+       database subnets (2 AZs, no internet route)
            |  RDS MySQL 8 |       encrypted, backups, credentials in Secrets Manager
            +--------------+
```

| Area | What is built | Module |
|---|---|---|
| Network | VPC, 3 subnet tiers across 2 AZs, IGW, NAT, S3 endpoint, VPC flow logs | `infra/modules/network` |
| Security | ALB, app and DB security groups chained so each tier only accepts the tier above it | `infra/modules/security` |
| Database | RDS MySQL 8, encrypted, private; random password kept in Secrets Manager | `infra/modules/rds` |
| Artifacts | Private, versioned, encrypted S3 bucket holding the WAR (replaces JFrog Artifactory) | `infra/modules/artifacts` |
| Load balancing | Application Load Balancer, target group, optional HTTPS | `infra/modules/alb` |
| Compute | Launch template and Auto Scaling group (rolling refresh, CPU target tracking), least-privilege IAM role | `infra/modules/asg` |
| Monitoring | App log group, SNS topic, alarms for RDS, ASG CPU, ALB 5xx and unhealthy hosts, CloudWatch agent | `infra/modules/monitoring` |

The application (`app/`) is a Spring Boot 2.7 WAR with JSP pages for register, login and a welcome page. It runs on a
standalone Tomcat 9, as in the original project.

## What changed from the original, and why

| Original | This repo | Reason |
|---|---|---|
| Hand-run `aws` CLI commands | Terraform modules | Repeatable, reviewable, destroyable |
| `settings.xml` with JFrog credentials and `application.properties` with a DB password committed to git | Secrets Manager; the app reads `DB_*` environment variables; `settings.xml` is git-ignored | Never commit credentials |
| SQL built by string concatenation, plaintext passwords | Parameterised queries (`JdbcTemplate`), BCrypt hashes, CSRF protection, output escaping | The original login was SQL-injectable |
| SSH bastion host | No SSH; SSM Session Manager | Smaller attack surface |
| JFrog Artifactory | S3 bucket | No third-party account needed |
| Hardcoded AMI ID, Java 11 | Latest Amazon Linux 2023 AMI via SSM parameter, Java 17 | Current and portable across regions |
| `Employee` table created by hand | `schema.sql` creates it on startup | Zero manual database steps |

Not carried over: SonarCloud, CloudFront, Route 53 and the Nginx tier. They need external accounts or a domain.
HTTPS is supported by passing `acm_certificate_arn`.

## Prerequisites

- AWS credentials allowed to create the resources above. Terraform also needs `ec2:DescribeAvailabilityZones` and
  `ssm:GetParameter` (used to pick AZs and the latest AMI); an organization SCP that denies them makes `plan` fail.
- Terraform >= 1.5
- JDK 17 and Maven 3.9+ (`brew install openjdk@17 maven`)

## Deploy

```bash
cp infra/terraform.tfvars.example infra/terraform.tfvars   # optional: sizes, alert_email, certificate
scripts/deploy.sh plan      # builds the WAR, then terraform plan
scripts/deploy.sh apply     # builds the WAR, then terraform apply, then prints app_url
```

Allow about 5 minutes after `apply` for the instances to install Tomcat and pass ALB health checks.

- **New release:** rebuild the WAR and run `terraform apply`. The WAR checksum is part of the launch template, so the
  Auto Scaling group does a rolling instance refresh.
- **Shell access:** `aws ssm start-session --target <instance-id>` (there is no SSH).

## Run locally

```bash
cd app
mvn spring-boot:run -Dspring-boot.run.useTestClasspath=true \
  -Dspring-boot.run.arguments="--spring.datasource.url=jdbc:h2:mem:local;MODE=MySQL --spring.datasource.username=sa --spring.datasource.driver-class-name=org.h2.Driver"
```

Against a real MySQL, set `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USERNAME` and `DB_PASSWORD` and run `mvn spring-boot:run`.

## Test

```bash
cd app && mvn test      # register, login, CSRF, validation, duplicate user, SQL injection attempt
cd infra && terraform fmt -check -recursive && terraform init -backend=false && terraform validate
```

GitHub Actions (`.github/workflows/ci.yml`) runs both on every push and pull request.

## Verification status

| Check | Result |
|---|---|
| `mvn clean package` (8 tests) | Passing, produces `dptweb-1.0.war` |
| Local smoke test with curl (JSP pages, register, login, bad password, SQLi, CSRF) | Passing |
| `terraform fmt` and `terraform validate` | Passing |
| `terraform apply` on real AWS (66 resources, us-east-1) | Passing |
| Both ASG instances bootstrap Tomcat from user data and pass ALB health checks | Passing |
| Register, login, wrong password, duplicate user, SQL injection and missing CSRF token, through the ALB against RDS | Passing (200 / Welcome / 401 / 409 / 401 / 403) |

### First-apply hiccup

On a brand-new AWS account the first `terraform apply` can fail while creating the Auto Scaling group with
*"Access denied when attempting to assume role ... AWSServiceRoleForAutoScaling"*. AWS creates that service-linked role
on first use and it takes a few seconds to propagate. The group itself is created and works. Run
`terraform untaint module.asg.aws_autoscaling_group.app` and then `terraform apply` again to finish (a plain re-apply would
replace the group instead).

## Cost and teardown

Running resources cost money: the NAT gateway (about $33/month), the ALB (about $17/month), 2 EC2 instances and RDS.
Defaults favour low cost (`single_nat_gateway = true`, `db_multi_az = false`). The original used Multi-AZ RDS and one NAT
per AZ; flip those variables for resilience.

```bash
cd infra && terraform destroy
```

## Known limitations

- **State is local.** For a team, add an S3 backend with DynamoDB locking. The generated DB password is stored in the
  state, so keep the state private.
- **HTTP only by default.** Without a domain and ACM certificate the ALB serves plain HTTP, so credentials travel
  unencrypted. Set `acm_certificate_arn` before using this with real users.
- **Demo-grade database teardown.** `deletion_protection = false` and `skip_final_snapshot = true` make `destroy` easy.
  Change both for anything real.
- Login is stateless (no session after the welcome page); this is a demo app, not a full authentication system.
- Instances download Tomcat from `archive.apache.org` at boot, so they need outbound internet through the NAT gateway.
