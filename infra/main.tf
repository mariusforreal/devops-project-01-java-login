locals {
  name              = "${var.project_name}-${var.environment}"
  app_log_group     = "/aws/ec2/${local.name}/tomcat"
  metrics_namespace = "${var.project_name}/${var.environment}"
}

module "network" {
  source = "./modules/network"

  name               = local.name
  vpc_cidr           = var.vpc_cidr
  az_count           = var.az_count
  single_nat_gateway = var.single_nat_gateway
}

module "security" {
  source = "./modules/security"

  name   = local.name
  vpc_id = module.network.vpc_id
}

module "rds" {
  source = "./modules/rds"

  name              = local.name
  subnet_ids        = module.network.database_subnet_ids
  security_group_id = module.security.db_sg_id
  instance_class    = var.db_instance_class
  multi_az          = var.db_multi_az
  db_name           = var.db_name
  db_username       = var.db_username
}

module "artifacts" {
  source = "./modules/artifacts"

  name     = local.name
  war_path = "${path.root}/../app/target/dptweb-1.0.war"
}

module "alb" {
  source = "./modules/alb"

  name              = local.name
  vpc_id            = module.network.vpc_id
  public_subnet_ids = module.network.public_subnet_ids
  security_group_id = module.security.alb_sg_id
  certificate_arn   = var.acm_certificate_arn
}

module "asg" {
  source = "./modules/asg"

  name                = local.name
  aws_region          = var.aws_region
  private_subnet_ids  = module.network.private_subnet_ids
  security_group_id   = module.security.app_sg_id
  target_group_arn    = module.alb.target_group_arn
  instance_type       = var.instance_type
  min_size            = var.asg_min_size
  max_size            = var.asg_max_size
  desired_capacity    = var.asg_desired_capacity
  tomcat_version      = var.tomcat_version
  artifact_bucket     = module.artifacts.bucket_name
  artifact_bucket_arn = module.artifacts.bucket_arn
  artifact_key        = module.artifacts.war_key
  war_hash            = module.artifacts.war_hash
  db_secret_arn       = module.rds.secret_arn
  log_group_name      = local.app_log_group
  metrics_namespace   = local.metrics_namespace
}

module "monitoring" {
  source = "./modules/monitoring"

  name                    = local.name
  log_group_name          = local.app_log_group
  asg_name                = module.asg.asg_name
  rds_instance_id         = module.rds.instance_id
  alb_arn_suffix          = module.alb.arn_suffix
  target_group_arn_suffix = module.alb.target_group_arn_suffix
  alert_email             = var.alert_email
}
