resource "google_artifact_registry_repository" "images" {
  location      = var.region_primary
  repository_id = "web-images"
  format        = "DOCKER"
  description   = "Docker images for web apps"
  depends_on    = [google_project_service.apis]
}
