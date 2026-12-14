# VPC with custom subnets: one per cluster, one for ops tooling, one for internal load balancers.
resource "google_compute_network" "vpc" {
  name                    = "gke-vpc"
  auto_create_subnetworks = false
  depends_on              = [google_project_service.apis]
}

resource "google_compute_subnetwork" "gke_primary" {
  name                     = "gke-primary-subnet"
  region                   = var.region_primary
  network                  = google_compute_network.vpc.id
  ip_cidr_range            = "10.0.0.0/20"
  private_ip_google_access = true

  secondary_ip_range {
    range_name    = "pods"
    ip_cidr_range = "10.4.0.0/14"
  }
  secondary_ip_range {
    range_name    = "services"
    ip_cidr_range = "10.8.0.0/20"
  }
}

resource "google_compute_subnetwork" "gke_secondary" {
  name                     = "gke-secondary-subnet"
  region                   = var.region_secondary
  network                  = google_compute_network.vpc.id
  ip_cidr_range            = "10.1.0.0/20"
  private_ip_google_access = true

  secondary_ip_range {
    range_name    = "pods"
    ip_cidr_range = "10.12.0.0/14"
  }
  secondary_ip_range {
    range_name    = "services"
    ip_cidr_range = "10.16.0.0/20"
  }
}

resource "google_compute_subnetwork" "ops" {
  name                     = "ops-subnet"
  region                   = var.region_primary
  network                  = google_compute_network.vpc.id
  ip_cidr_range            = "10.2.0.0/24"
  private_ip_google_access = true
}

resource "google_compute_subnetwork" "lb" {
  name                     = "lb-subnet"
  region                   = var.region_primary
  network                  = google_compute_network.vpc.id
  ip_cidr_range            = "10.3.0.0/24"
  private_ip_google_access = true
}

# Private Service Access: reserved range plus the peering to Google's service network.
resource "google_compute_global_address" "psa_range" {
  name          = "google-managed-services-gke-vpc"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = google_compute_network.vpc.id
}

resource "google_service_networking_connection" "psa" {
  network                 = google_compute_network.vpc.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.psa_range.name]
}
