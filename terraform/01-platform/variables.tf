variable "project_id" {
  description = "GCP project ID"
  type        = string
  default     = "project-3809ec9e-25dc-4085-ac7"
}

variable "project_number" {
  description = "GCP project number (used for the default Compute Engine service account)"
  type        = string
  default     = "719315457063"
}

variable "region_primary" {
  type    = string
  default = "us-central1"
}

variable "region_secondary" {
  type    = string
  default = "us-east1"
}

variable "internal_lb_ip" {
  description = "Address GKE assigns to the internal load balancer Service (web-app-b-internal). Known only after that Service exists."
  type        = string
  default     = "10.3.0.2"
}
