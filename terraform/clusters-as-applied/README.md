# Clusters as applied

This is the Terraform that was actually run (`terraform init`, `validate`, `plan`, `apply`) to create the two GKE clusters, from the Cloud Shell folder `~/gke-terraform`.
It is kept here unchanged as evidence of what was applied.

| File | Creates | Result |
| --- | --- | --- |
| `providers.tf` | Google provider `~> 6.0`, project and region | `terraform init` succeeded |
| `cluster-primary.tf` | `gke-primary` in us-central1 | `Plan: 1 to add`, then `Apply complete! Resources: 1 added, 0 changed, 0 destroyed.` |
| `cluster-secondary.tf` | `gke-secondary` in us-east1 | The same plan and result |

Both clusters carry the label `goog-terraform-provisioned: true`, which the Google provider sets on what it creates.

**What was not done with Terraform.** The network, subnets, firewall rules, Cloud NAT, Private Service Access, IAM, registry, load balancer, logging, DNS, applications and pipeline were built by hand with the console, `gcloud` and `kubectl`.
The four-phase package in the folders `00-bootstrap` to `03-cicd` was written afterwards from what exists. It was validated but not applied.

**Do not apply this and the package together.** The package's `01-platform/clusters.tf` defines the same two clusters, so applying both would collide.
This folder has no state in the repository. The state was a local file in Cloud Shell, and `.gitignore` excludes state files.
