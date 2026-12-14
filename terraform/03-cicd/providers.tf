terraform {
  required_version = ">= 1.5"
  required_providers {
    google = {
      source = "hashicorp/google"
      # developer_connect_event_config on google_cloudbuild_trigger is documented from provider 7.32.0.
      # The other phases stay on 6.x, where they were validated.
      version = "~> 7.32"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}
