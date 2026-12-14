output "vpc" {
  value = google_compute_network.vpc.name
}

output "clusters" {
  value = [google_container_cluster.primary.name, google_container_cluster.secondary.name]
}

output "image_registry" {
  value = "${google_artifact_registry_repository.images.location}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.images.repository_id}"
}
