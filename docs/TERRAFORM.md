# Terraform

Four phases, applied in order. Each folder has its own state.

| Phase | Folder | Builds |
| --- | --- | --- |
| 0 | `terraform/00-bootstrap` | Folder `gke-platform`, the project inside it, billing link, no default network |
| 1 | `terraform/01-platform` | APIs, VPC and four subnets, Private Service Access, firewall, Cloud NAT, IAM service accounts and roles, registry, both clusters, BigQuery dataset and log sink, private DNS |
| 2 | `terraform/02-load-balancer` | Global load balancer with both clusters as backends, URL map, managed certificate, uptime check |
| 3 | `terraform/03-cicd` | Cloud Build trigger for Web App B and the token permission it needs. Needs provider 7.32 or newer, so it is kept apart from the phases validated on 6.x |

## What was applied and what was not

- **Applied:** the two clusters, with `terraform apply`, from the configuration in `terraform/clusters-as-applied/`. Both show `Apply complete! Resources: 1 added` and carry the label `goog-terraform-provisioned: true`.
- **Built by hand:** the network, firewall, NAT, Private Service Access, IAM, registry, load balancer, logging, DNS, applications and pipeline.
- **Validated, not applied:** the four-phase package below. It was written after the manual build, so applying it here would try to create resources that already exist, including the two clusters.

## What it covers and what stays manual

| Part of the setup | How |
| --- | --- |
| Folder, project, billing link | Terraform (phase 0) |
| Network, firewall, NAT, Private Service Access, IAM, registry, clusters, logging, DNS | Terraform (phase 1) |
| Cloud Build trigger | Terraform (phase 3), after the GitHub connection and repository link exist |
| Global load balancer, certificate, uptime check | Terraform (phase 2) |
| Web App A, its autoscaler, the internal load balancer Service | `scripts/deploy-apps.sh` (the manifests are in `k8s/`) |
| Web App B | Cloud Build pipeline, started by a push to `main` or `scripts/deploy-apps.sh --run-pipeline` |
| GitHub connection (`github-conn`) and repository link | By hand, once. Authorizing the Google app on GitHub needs a person logged in |
| Grafana stack, data sources, dashboard | By hand. The dashboard is imported from `observability/GKE_Observability.json` |
| Free trial, organization, Cloud Armor | Not available or not possible: free-trial quota for security policies is zero |

## Order of use on a new project

1. Phase 0: `cd terraform/00-bootstrap`, copy `terraform.tfvars.example` to `terraform.tfvars`, fill it in, `terraform init && terraform apply`.
2. Phase 1: `cd ../01-platform`, set `project_id` and `project_number` from the phase 0 outputs, `terraform init && terraform apply`.
3. Create the GitHub connection and link the repository in the console (Developer Connect), then phase 3: `cd ../03-cicd`, copy `terraform.tfvars.example` to `terraform.tfvars`, `terraform init && terraform apply`.
4. Connect kubectl (`scripts/login.sh`), then `scripts/deploy-apps.sh --run-pipeline`.
5. Check the NEGs exist: `gcloud compute network-endpoint-groups list`. Set `neg_zone_primary` and `neg_zone_secondary` in phase 2 if the zones differ.
6. Phase 2: `cd ../02-load-balancer && terraform init && terraform apply`. The certificate takes 15 to 60 minutes to become active.
7. Set `internal_lb_ip` in phase 1 to the address printed by `deploy-apps.sh` and apply phase 1 again for the DNS record.

## Verification status

| Phase | Result | Provider |
| --- | --- | --- |
| 0 `00-bootstrap` | `Success! The configuration is valid.` | google 6.x |
| 1 `01-platform` | `Success! The configuration is valid.` (also on the final firewall file: logging only on the health check rule) | google 6.x (6.50.0 when first validated) |
| 2 `02-load-balancer` | `Success! The configuration is valid.` | google 6.x (6.50.0 when first validated) |
| 3 `03-cicd` | `Success! The configuration is valid.` | google 7.46.2 |

- Phase 3 first sat inside phase 1 and failed validation on 6.50.0 (`Blocks of type "developer_connect_event_config" are not expected here`). The block exists only in newer provider versions, so the trigger moved to its own folder pinned to `~> 7.32`.
- `validate` checks the configuration, not the real project. The four-phase package was not planned or applied: the resources already exist in the original project, so a plan there would show name clashes (the clusters are defined in `terraform/clusters-as-applied/` as well). Use a fresh project.
- The two variables that depend on things created later (`internal_lb_ip` and `git_repository_link`) are the usual places for a first run to need adjusting.
