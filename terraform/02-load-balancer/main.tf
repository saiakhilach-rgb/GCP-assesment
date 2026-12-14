# Phase 2: run only AFTER the apps are deployed with the NEG annotation, because GKE creates the NEGs.
# One global external Application Load Balancer, two backend services (one per app),
# each with the NEG from BOTH clusters. This replaces Multi-cluster Ingress.

data "google_compute_network_endpoint_group" "primary" {
  for_each = var.apps
  name     = "app-${each.key}-neg"
  zone     = var.neg_zone_primary
}

data "google_compute_network_endpoint_group" "secondary" {
  for_each = var.apps
  name     = "app-${each.key}-neg"
  zone     = var.neg_zone_secondary
}

resource "google_compute_health_check" "app" {
  name                = "app-health-check"
  check_interval_sec  = 10
  timeout_sec         = 5
  healthy_threshold   = 2
  unhealthy_threshold = 3

  http_health_check {
    request_path       = "/"
    port_specification = "USE_SERVING_PORT"
  }
}

resource "google_compute_backend_service" "app" {
  for_each              = var.apps
  name                  = "app-${each.key}-backend"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  protocol              = "HTTP"
  health_checks         = [google_compute_health_check.app.id]

  log_config {
    enable      = true
    sample_rate = 1.0
  }

  backend {
    group                 = data.google_compute_network_endpoint_group.primary[each.key].self_link
    balancing_mode        = "RATE"
    max_rate_per_endpoint = 100
  }

  backend {
    group                 = data.google_compute_network_endpoint_group.secondary[each.key].self_link
    balancing_mode        = "RATE"
    max_rate_per_endpoint = 100
  }
}

resource "google_compute_url_map" "web" {
  name            = "web-url-map"
  default_service = google_compute_backend_service.app["a"].self_link

  host_rule {
    hosts        = ["*"]
    path_matcher = "paths"
  }

  path_matcher {
    name            = "paths"
    default_service = google_compute_backend_service.app["a"].self_link

    route_rules {
      priority = 1
      match_rules {
        prefix_match = "/a"
      }
      route_action {
        url_rewrite {
          path_prefix_rewrite = "/"
        }
        weighted_backend_services {
          backend_service = google_compute_backend_service.app["a"].self_link
          weight          = 100
        }
      }
    }

    route_rules {
      priority = 2
      match_rules {
        prefix_match = "/b"
      }
      route_action {
        url_rewrite {
          path_prefix_rewrite = "/"
        }
        weighted_backend_services {
          backend_service = google_compute_backend_service.app["b"].self_link
          weight          = 100
        }
      }
    }
  }
}

resource "google_compute_global_address" "lb_ip" {
  name = "web-lb-ip"
}

locals {
  # Free wildcard DNS name that resolves to the load balancer IP (no domain was owned).
  lb_domain = "${replace(google_compute_global_address.lb_ip.address, ".", "-")}.nip.io"
}

resource "google_compute_managed_ssl_certificate" "web" {
  name = "web-cert"

  managed {
    domains = [local.lb_domain]
  }
}

resource "google_compute_target_http_proxy" "web" {
  name    = "web-http-proxy"
  url_map = google_compute_url_map.web.id
}

resource "google_compute_target_https_proxy" "web" {
  name             = "web-https-proxy"
  url_map          = google_compute_url_map.web.id
  ssl_certificates = [google_compute_managed_ssl_certificate.web.id]
}

resource "google_compute_global_forwarding_rule" "http" {
  name                  = "web-http-rule"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  ip_address            = google_compute_global_address.lb_ip.id
  target                = google_compute_target_http_proxy.web.id
  port_range            = "80"
}

resource "google_compute_global_forwarding_rule" "https" {
  name                  = "web-https-rule"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  ip_address            = google_compute_global_address.lb_ip.id
  target                = google_compute_target_https_proxy.web.id
  port_range            = "443"
}
