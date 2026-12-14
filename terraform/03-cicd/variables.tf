variable "project_id" {
  type    = string
  default = "project-3809ec9e-25dc-4085-ac7"
}

variable "project_number" {
  type    = string
  default = "719315457063"
}

variable "region" {
  type    = string
  default = "us-central1"
}

variable "git_repository_link" {
  description = <<-EOT
    Developer Connect repository link for the Web App B GitHub repository.
    The GitHub connection itself needs an interactive GitHub login and is created once by hand (console: Developer Connect).
    Format: projects/PROJECT/locations/us-central1/connections/github-conn/gitRepositoryLinks/REPO
  EOT
  type        = string
}

variable "cicd_service_account_id" {
  description = "Account name of the CI/CD service account created in 01-platform"
  type        = string
  default     = "cicd-sa"
}
