# Centralized logging: copy application, cluster, node, pod and load balancer logs into BigQuery.
resource "google_bigquery_dataset" "gke_logs" {
  dataset_id = "gke_logs"
  location   = "US"
  depends_on = [google_project_service.apis]
}

resource "google_logging_project_sink" "gke_logs" {
  name                   = "gke-logs-sink"
  destination            = "bigquery.googleapis.com/projects/${var.project_id}/datasets/${google_bigquery_dataset.gke_logs.dataset_id}"
  filter                 = "resource.type=(\"k8s_container\" OR \"k8s_cluster\" OR \"k8s_pod\" OR \"k8s_node\" OR \"http_load_balancer\")"
  unique_writer_identity = true

  bigquery_options {
    use_partitioned_tables = true
  }
}

# Tighter than the project-wide grant used during manual setup: write access on this dataset only.
resource "google_bigquery_dataset_iam_member" "sink_writer" {
  dataset_id = google_bigquery_dataset.gke_logs.dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = google_logging_project_sink.gke_logs.writer_identity
}
