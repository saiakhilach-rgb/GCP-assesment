# Cloud NAT gives private nodes outbound-only internet access. One per region.
resource "google_compute_router" "central" {
  name    = "router-central"
  region  = var.region_primary
  network = google_compute_network.vpc.id
}

resource "google_compute_router_nat" "central" {
  name                               = "nat-central"
  router                             = google_compute_router.central.name
  region                             = var.region_primary
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
}

resource "google_compute_router" "east" {
  name    = "router-east"
  region  = var.region_secondary
  network = google_compute_network.vpc.id
}

resource "google_compute_router_nat" "east" {
  name                               = "nat-east"
  router                             = google_compute_router.east.name
  region                             = var.region_secondary
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
}
