package com.dpt.demo;

import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;

/**
 * Identifies the EC2 instance serving the request so the UI can show the load balancer at work.
 * Reads the instance metadata service (IMDSv2) once at startup; when it is not reachable
 * (local development, CI) the app simply reports that it is running locally.
 */
@Component
public class InstanceInfo {

	private static final Logger log = LoggerFactory.getLogger(InstanceInfo.class);
	private static final String METADATA = "http://169.254.169.254/latest";

	private final String id;
	private final String zone;

	public InstanceInfo() {
		String foundId = null;
		String foundZone = null;
		try {
			HttpClient client = HttpClient.newBuilder().connectTimeout(Duration.ofMillis(500)).build();
			HttpRequest tokenRequest = HttpRequest.newBuilder(URI.create(METADATA + "/api/token"))
					.timeout(Duration.ofSeconds(1))
					.header("X-aws-ec2-metadata-token-ttl-seconds", "60")
					.PUT(HttpRequest.BodyPublishers.noBody())
					.build();
			String token = send(client, tokenRequest);
			String candidateId = get(client, token, "/meta-data/instance-id");
			String candidateZone = get(client, token, "/meta-data/placement/availability-zone");
			if (candidateId.matches("i-[0-9a-f]+") && candidateZone.matches("[a-z0-9-]+")) {
				foundId = candidateId;
				foundZone = candidateZone;
			}
		} catch (IOException e) {
			log.info("EC2 instance metadata not available, assuming a local run ({})", e.toString());
		} catch (InterruptedException e) {
			Thread.currentThread().interrupt();
		}
		this.id = foundId;
		this.zone = foundZone;
	}

	private static String get(HttpClient client, String token, String path) throws IOException, InterruptedException {
		return send(client, HttpRequest.newBuilder(URI.create(METADATA + path))
				.timeout(Duration.ofSeconds(1))
				.header("X-aws-ec2-metadata-token", token)
				.GET()
				.build());
	}

	private static String send(HttpClient client, HttpRequest request) throws IOException, InterruptedException {
		HttpResponse<String> response = client.send(request, HttpResponse.BodyHandlers.ofString());
		if (response.statusCode() != 200) {
			throw new IOException("HTTP " + response.statusCode());
		}
		return response.body().trim();
	}

	public boolean isOnAws() {
		return id != null;
	}

	public String getId() {
		return id;
	}

	public String getZone() {
		return zone;
	}

}
