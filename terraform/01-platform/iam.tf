# One service account per team, each with only the roles its job needs (least privilege).
locals {
  team_accounts = {
    "dev-team-sa" = {
      display_name = "Dev Team"
      roles        = ["roles/container.developer", "roles/logging.viewer"]
    }
    "ops-team-sa" = {
      display_name = "Ops Team"
      roles        = ["roles/container.admin", "roles/compute.networkAdmin"]
    }
    "sre-team-sa" = {
      display_name = "SRE Team"
      roles        = ["roles/monitoring.admin", "roles/logging.admin", "roles/container.viewer"]
    }
    "cicd-sa" = {
      display_name = "CI/CD Pipeline"
      roles = [
        "roles/container.developer",
        "roles/artifactregistry.writer",
        "roles/artifactregistry.admin",
        "roles/logging.logWriter",
        "roles/cloudbuild.builds.builder",
      ]
    }
    "grafana-sa" = {
      display_name = "Grafana read-only"
      roles        = ["roles/bigquery.dataViewer", "roles/bigquery.jobUser", "roles/monitoring.viewer"]
    }
  }

  role_bindings = flatten([
    for sa, cfg in local.team_accounts : [
      for role in cfg.roles : {
        sa   = sa
        role = role
      }
    ]
  ])
}

resource "google_service_account" "team" {
  for_each     = local.team_accounts
  account_id   = each.key
  display_name = each.value.display_name
  depends_on   = [google_project_service.apis]
}

resource "google_project_iam_member" "team" {
  for_each = { for b in local.role_bindings : "${b.sa}|${b.role}" => b }
  project  = var.project_id
  role     = each.value.role
  member   = "serviceAccount:${google_service_account.team[each.value.sa].email}"
}

# Nodes run as the default Compute Engine service account and need read access to the private registry.
resource "google_artifact_registry_repository_iam_member" "nodes_reader" {
  project    = var.project_id
  location   = google_artifact_registry_repository.images.location
  repository = google_artifact_registry_repository.images.name
  role       = "roles/artifactregistry.reader"
  member     = "serviceAccount:${var.project_number}-compute@developer.gserviceaccount.com"
}
