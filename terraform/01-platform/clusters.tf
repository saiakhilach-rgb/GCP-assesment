# Two Autopilot clusters, VPC-native, private nodes, in two regions.
resource "google_container_cluster" "primary" {
  name     = "gke-primary"
  location = var.region_primary

  enable_autopilot    = true
  deletion_protection = false

  network    = google_compute_network.vpc.name
  subnetwork = google_compute_subnetwork.gke_primary.name

  ip_allocation_policy {
    cluster_secondary_range_name  = "pods"
    services_secondary_range_name = "services"
  }

  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = false
  }

  depends_on = [google_compute_router_nat.central]
}

resource "google_container_cluster" "secondary" {
  name     = "gke-secondary"
  location = var.region_secondary

  enable_autopilot    = true
  deletion_protection = false

  network    = google_compute_network.vpc.name
  subnetwork = google_compute_subnetwork.gke_secondary.name

  ip_allocation_policy {
    cluster_secondary_range_name  = "pods"
    services_secondary_range_name = "services"
  }

  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = false
  }

  depends_on = [google_compute_router_nat.east]
}
