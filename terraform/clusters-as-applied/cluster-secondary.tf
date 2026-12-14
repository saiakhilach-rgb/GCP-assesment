resource "google_container_cluster" "secondary" {
  name     = "gke-secondary"
  location = "us-east1"

  enable_autopilot    = true
  deletion_protection = false

  network    = "gke-vpc"
  subnetwork = "gke-secondary-subnet"

  ip_allocation_policy {
    cluster_secondary_range_name  = "pods"
    services_secondary_range_name = "services"
  }

  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = false
  }
}
