# GKE assessment: two clusters, two web apps, full observability

A new Google Cloud project with two private GKE Autopilot clusters in two regions, two stateless web applications,
one global load balancer with health-check failover, a CI/CD pipeline from GitHub, logs exported to BigQuery, and a Grafana dashboard.
Everything was built step by step on a free trial, and every problem met on the way is recorded.

![Architecture](docs/architecture.svg)

## Assessment deliverables

| Deliverable | Where |
| --- | --- |
| Working cluster with an accessible application endpoint | `gke-primary` (us-central1) and `gke-secondary` (us-east1) behind one global IP: `http://34.117.154.249/a` and `/b`, `https://34-117-154-249.nip.io/b`. Evidence: `evidence/13` to `16` |
| Screenshot or export of the Grafana dashboard | `observability/GKE_Observability.json`, screenshots `evidence/18`, `19` and `24` to `28` |
| Sample BigQuery queries demonstrating log analysis | `bigquery/` (six queries plus the two dashboard queries) |
| Troubleshooting scenario | `docs/TROUBLESHOOTING.md`: four problems with symptom, cause and fix (J, K, S, L), the registry 403 in full, and `evidence/T01` and `T02` |
| Infrastructure as code | The clusters were created with Terraform (`terraform/clusters-as-applied/`). A four-phase package (`terraform/`, validated, not applied) and `scripts/deploy-apps.sh` reproduce the rest |
| Documentation | `docs/` (step-by-step, design decisions, architecture) |

## What is in this repository

| Folder | Content |
| --- | --- |
| `app/` | Web App B (Flask), its Dockerfile and the Cloud Build pipeline |
| `k8s/` | Manifests: Web App A, its autoscaler, Web App B, the internal load balancer Service |
| `terraform/00-bootstrap` | Folder, project inside it, billing link |
| `terraform/01-platform` | APIs, VPC and four subnets, Private Service Access, firewall, Cloud NAT, IAM, registry, both clusters, BigQuery log sink, private DNS |
| `terraform/02-load-balancer` | Global load balancer, backends from both clusters, URL map, managed certificate, uptime check (run after the apps are deployed) |
| `terraform/03-cicd` | Cloud Build trigger for Web App B (needs Terraform provider 7.32 or newer) |
| `bigquery/` | Log analysis queries and schema notes |
| `observability/` | Grafana dashboard export and data source notes |
| `scripts/` | Login helper, app deployment, verification, traffic and failover tests, clean-up |
| `evidence/` | Screenshots with an index |
| `docs/` | Step-by-step guide, design decisions, troubleshooting log, review Q&A, architecture diagram |

## How it works

Customers reach one global HTTPS load balancer. Its URL map sends `/a` to Web App A and `/b` to Web App B. Each app's backend service holds a
network endpoint group (NEG) from both clusters, so traffic goes to the nearest healthy cluster and a 10 second health check removes a failed one.
A push to the `main` branch of the Web App B repository starts Cloud Build, which builds the image, pushes it to Artifact Registry and deploys it to both clusters.
Logs and metrics flow to BigQuery and Cloud Monitoring and are shown in Grafana Cloud.

Tested end to end: both apps answer through the load balancer, the failover test moved Web App B traffic to `gke-secondary` and back,
and the pipeline deployed from a commit with no manual `kubectl`.

## Honest status

- **Applied:** the two GKE clusters were created with `terraform apply`, from the small configuration in `terraform/clusters-as-applied/` (both clusters carry the label `goog-terraform-provisioned: true`). Everything else was built by hand with the console, `gcloud` and `kubectl`.
- Terraform covers the folder, project, network, IAM, clusters, logging, DNS, load balancer, Cloud Build trigger and uptime check, in four phases (`docs/TERRAFORM.md`). The apps are deployed with `scripts/deploy-apps.sh` and the pipeline.
- All four Terraform phases pass `terraform init` and `terraform validate` in Cloud Shell: phases 0 to 2 on provider google 6.x, phase 3 (the Cloud Build trigger) on 7.46.2, because that block exists only in newer provider versions. Phase 1 was validated again after the final firewall change (logging only on the health check rule, matching the live setup). The four-phase package was written afterwards from what exists. It was validated but not applied: applying it in this project would try to create resources that already exist, including the two clusters. Use a fresh project to reproduce.
- Manual by necessity: the GitHub connection (an interactive login), and the Grafana stack and dashboard import.
- Grafana: the dashboard was built and screenshotted while it read BigQuery and Cloud Monitoring. Its read-only access has since been removed, so it no longer loads live data. The JSON export and the screenshots in `evidence/` show it working.
- Not built, with reasons in `docs/DESIGN-DECISIONS.md`: Cloud Armor (free-trial quota is zero), Multi-cluster Ingress (needs fleet and GKE Enterprise features, replaced by a global load balancer with NEG backends), service mesh, Binary Authorization, Cloud SQL, Memorystore and Pub/Sub (optional), Trace and Profiler data (sample apps not instrumented).
- The load balancer endpoint is public and the logs show internet scanner traffic. Web App A answers every path with a 200, which is harmless but should return 404 on a real system.

## Security notes

- **No credentials are in this repository.** `.gitignore` blocks key and credential files.
- The Web App B repository's `k8s/deployment.yaml` now uses the named-NEG annotation (corrected on 14 December 2026: commit 7ce7e09, build 883450b4, backends HEALTHY in both zones afterwards). Keep it: the older `{"ingress": true}` would replace the named NEG on the next deploy and break the load balancer.
- Screenshots show the project ID, project number and Cloud Shell user name. Keep this repository private unless you want those public.

## Cost

About 200 to 250 rupees per day of the free trial credit with everything running (two clusters, load balancer, two NAT gateways, logging).
On 13 December 2026 the report showed 26,770.71 of 27,732.38 rupees remaining and nothing charged to the card.

## Quick start

```bash
. scripts/login.sh        # log in and set up kubectl contexts
scripts/verify.sh         # read-only health check
scripts/traffic-test.sh   # requests through the load balancer
```
