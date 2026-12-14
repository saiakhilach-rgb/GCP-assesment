terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }
}

provider "google" {
  project = "project-3809ec9e-25dc-4085-ac7"
  region  = "us-central1"
}
