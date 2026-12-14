# Organization > folder > project, as in the resource hierarchy requirement.
resource "google_folder" "platform" {
  display_name = var.folder_name
  parent       = "organizations/${var.org_id}"
}

resource "google_project" "this" {
  name                = var.project_name
  project_id          = var.project_id
  folder_id           = google_folder.platform.name
  billing_account     = var.billing_account
  auto_create_network = false # the default network (42 auto subnets) is not wanted; gke-vpc is created instead
}
