variable "project_id" {
  type    = string
  default = "project-3809ec9e-25dc-4085-ac7"
}

variable "neg_zone_primary" {
  description = "Zone where GKE created the NEGs for gke-primary (check with: gcloud compute network-endpoint-groups list)"
  type        = string
  default     = "us-central1-b"
}

variable "neg_zone_secondary" {
  description = "Zone where GKE created the NEGs for gke-secondary"
  type        = string
  default     = "us-east1-d"
}

variable "apps" {
  type    = set(string)
  default = ["a", "b"]
}
