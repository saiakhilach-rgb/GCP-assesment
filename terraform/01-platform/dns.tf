# Private zone for internal service names, visible only inside gke-vpc.
resource "google_dns_managed_zone" "internal" {
  name        = "internal-zone"
  dns_name    = "internal.example.com."
  description = "Private zone for internal service names"
  visibility  = "private"

  private_visibility_config {
    networks {
      network_url = google_compute_network.vpc.id
    }
  }

  depends_on = [google_project_service.apis]
}

resource "google_dns_record_set" "web_b" {
  name         = "web-b.${google_dns_managed_zone.internal.dns_name}"
  managed_zone = google_dns_managed_zone.internal.name
  type         = "A"
  ttl          = 300
  rrdatas      = [var.internal_lb_ip]
}
