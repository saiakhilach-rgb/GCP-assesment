resource "google_compute_firewall" "allow_internal" {
  name      = "gke-vpc-allow-internal"
  network   = google_compute_network.vpc.name
  direction = "INGRESS"
  priority  = 1000

  source_ranges = ["10.0.0.0/8"]

  allow {
    protocol = "tcp"
  }
  allow {
    protocol = "udp"
  }
  allow {
    protocol = "icmp"
  }

  # No log_config: this rule matches all traffic inside the VPC (about 80 log entries a minute).
  # Logging was switched on for the review screenshots on 14 December 2026 and then switched off again.
  # To log it, add: log_config { metadata = "INCLUDE_ALL_METADATA" }
}

# Google load balancer and health check source ranges. Logging stays on for this rule.
resource "google_compute_firewall" "allow_health_checks" {
  name      = "gke-vpc-allow-health-checks"
  network   = google_compute_network.vpc.name
  direction = "INGRESS"
  priority  = 1000

  source_ranges = ["130.211.0.0/22", "35.191.0.0/16"]

  allow {
    protocol = "tcp"
    ports    = ["80", "8080"]
  }

  log_config {
    metadata = "INCLUDE_ALL_METADATA"
  }
}
