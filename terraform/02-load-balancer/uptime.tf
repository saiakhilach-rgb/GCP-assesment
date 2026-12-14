# Cloud Monitoring uptime check on the public HTTPS endpoint (runs from Google's own locations).
resource "google_monitoring_uptime_check_config" "web_app_b_https" {
  display_name = "web-app-b-https"
  timeout      = "10s"
  period       = "300s"

  http_check {
    path           = "/b"
    port           = 443
    use_ssl        = true
    validate_ssl   = true
    request_method = "GET"
  }

  monitored_resource {
    type = "uptime_url"
    labels = {
      project_id = var.project_id
      host       = local.lb_domain
    }
  }

  # The certificate must be ACTIVE before the check can pass.
  depends_on = [google_compute_global_forwarding_rule.https]
}
