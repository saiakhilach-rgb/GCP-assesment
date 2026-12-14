# CI/CD for Web App B. Run AFTER 01-platform (it creates cicd-sa) and after the GitHub connection and the
# repository link exist (authorizing the Google app on GitHub is an interactive step done once in the console).

# Lets Cloud Build read the GitHub token that Developer Connect keeps in Secret Manager.
resource "google_project_iam_member" "cloudbuild_token_accessor" {
  project = var.project_id
  role    = "roles/developerconnect.tokenAccessor"
  member  = "serviceAccount:service-${var.project_number}@gcp-sa-cloudbuild.iam.gserviceaccount.com"
}

resource "google_cloudbuild_trigger" "web_app_b" {
  name     = "deploy-web-app-b"
  location = var.region
  filename = "cloudbuild.yaml"

  # The pipeline runs as the least-privilege CI/CD account, never as a default account.
  service_account = "projects/${var.project_id}/serviceAccounts/${var.cicd_service_account_id}@${var.project_id}.iam.gserviceaccount.com"

  developer_connect_event_config {
    git_repository_link = var.git_repository_link

    push {
      branch = "^main$"
    }
  }

  depends_on = [google_project_iam_member.cloudbuild_token_accessor]
}
