terraform {
  required_version = ">= 1.5"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }
}

# No project is set: this phase creates the project. Run it as a user who can create folders and projects
# in the organization and who may link the billing account.
provider "google" {}
