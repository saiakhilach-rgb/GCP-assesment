variable "org_id" {
  description = "Numeric organization ID (gcloud organizations list)"
  type        = string
}

variable "billing_account" {
  description = "Billing account ID to link to the project, for example 000000-AAAAAA-BBBBBB"
  type        = string
}

variable "project_id" {
  description = "Globally unique ID for the new project"
  type        = string
}

variable "project_name" {
  type    = string
  default = "gke-assessment"
}

variable "folder_name" {
  type    = string
  default = "gke-platform"
}
