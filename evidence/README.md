# Evidence

Screenshots taken during the build. In full-window shots the browser tab strip, bookmarks bar and taskbar were blanked out for privacy; the page content is unchanged.
The project ID, project number and the Cloud Shell user name are still visible. Keep this repository private unless you are happy to publish them.

## Deliverables and infrastructure

| File | What it shows | Requirement |
| --- | --- | --- |
| `01-hierarchy-project-folder-org.png` | Project, folder and organization ancestry | Resource hierarchy (Folder to Project) |
| `02-folder-created.png` | Folder gke-platform created | Resource hierarchy |
| `03-iam-service-accounts.png` | Four team service accounts exist | IAM roles for Dev, Ops, SRE, CI/CD |
| `04-iam-role-bindings.png` | Role bindings per service account | IAM roles for Dev, Ops, SRE, CI/CD |
| `05-apis-enabled.png` | Core APIs enabled | Project setup |
| `06-vpc-created-3-subnets.png` | VPC gke-vpc with 3 subnets (a fourth, lb-subnet, was added later) | VPC with segregated subnets |
| `07-subnet-secondary-ranges.png` | pods and services ranges on gke-primary-subnet | VPC-native clusters |
| `08-firewall-rules.png` | Internal and health check firewall rules | Firewall rules |
| `09-cloud-nat-gateways.png` | nat-central and nat-east running | Cloud NAT |
| `10-private-service-access-range.png` | Allocated range 172.27.0.0/16 | Private Service Access |
| `11-private-service-access-connection.png` | Private connection to Google services | Private Service Access |
| `12-terraform-validate-cluster.png` | terraform validate on the cluster file | Infrastructure as code |
| `13-gke-clusters-running.png` | gke-primary and gke-secondary running | Two GKE clusters |
| `14-web-app-a-pods-running.png` | Web App A: 3 pods Running | Multi-pod deployment |
| `15-cloud-build-trigger.png` | Trigger deploy-web-app-b | CI/CD |
| `16-cloud-build-success.png` | Build succeeded, 6 of 6 steps | CI/CD |
| `17-bigquery-events-query.png` | Events by namespace and reason | BigQuery sample queries |
| `18-grafana-dashboard-first.png` | Dashboard with 4 panels, first version | Grafana dashboard |
| `19-grafana-dashboard-final.png` | Dashboard after fixing the Monitoring query | Grafana dashboard |
| `20-cloud-trace-empty.png` | Trace explorer, no spans (apps not instrumented) | Observability |
| `21-cloud-profiler-empty.png` | Profiler, no agent configured | Observability |
| `22-error-reporting.png` | Error Reporting captured the pod incidents | Observability |
| `23-uptime-check-test.png` | Uptime check test: 200 OK in 233 ms | Observability |
| `24-grafana-panel-error-rate.png` | Panel 1 full size: error rate (%), last 12 hours | Grafana dashboard |
| `25-grafana-panel-latency.png` | Panel 3 full size: latency p50, p95, p99, last 12 hours | Grafana dashboard |
| `26-grafana-panel-pod-restarts.png` | Panel 2 full size: restart count per container by namespace, flat at 0 | Grafana dashboard |
| `27-grafana-panel-resource-utilization.png` | Panel 4 full size: CPU and memory request utilization by namespace | Grafana dashboard |
| `28-grafana-dashboard-12h.png` | Whole dashboard with all four panels, last 12 hours | Grafana dashboard |
| `29-cloud-build-history-annotation-fix.png` | Build 883450b4 (commit 7ce7e09) succeeded after the Service annotation was corrected | CI/CD |
| `30-firewall-logs.png` | Logs Explorer: 1,259 firewall log entries (disposition ALLOWED) in 15 minutes after logging was enabled | Firewall logs |
| `31-failover-run2-baseline.png` | Failover run 2: six requests, all answered by `gke-primary` | High availability |
| `32-failover-run2-secondary-answers.png` | Failover run 2: Web App B scaled to zero on the primary, ten requests all answered by `gke-secondary` | High availability |
| `33-failover-run2-restore.png` | Failover run 2: scaled back to 3, three pods Running 1/1, 0 restarts | High availability |

## Troubleshooting

| File | What it shows | Issue (see docs/TROUBLESHOOTING.md) |
| --- | --- | --- |
| `T01-J-image-pull-backoff.png` | Pod errors: ImagePullBackOff | J |
| `T02-K-pod-unschedulable.png` | PodUnschedulable, insufficient memory | K |

## Evidence kept as text

These were shown in the terminal and are not screenshots in this folder. Re-run `scripts/verify.sh` to reproduce them:
- Load balancer test: `curl http://34.117.154.249/a` and `/b`, `get-health` HEALTHY in both clusters
- Failover run 1: replies from `gke-secondary` while Web App B was scaled to zero on the primary, one failed request in the switch-over window, then back on `gke-primary` (run 2 is in screenshots 31 to 33)
- HPA: `cpu: 0%/60%`, min 3, max 6
- `terraform validate` on all four Terraform phases
- BigQuery queries 01 to 05 and their results (`bigquery/`)
- Dashboard export: `observability/GKE_Observability.json`

## Reading the resource utilization panel

The axis is a ratio to each container's resource request, so 1.0 means 100% of what it asked for. Lines above 1 are containers using more than they requested.
Colours repeat across the CPU and memory series, so hover a line in Grafana to see which series it is.

## Firewall logging

Firewall logging was switched on for both rules and `30-firewall-logs.png` shows the entries in Logs Explorer (query `log_id("compute.googleapis.com/firewall")`, 1,259 entries in 15 minutes).
The screenshot was taken while both rules logged. Logging was then switched off on `gke-vpc-allow-internal` (`logConfig.enable` returned False), because that rule matches all traffic inside the VPC. `gke-vpc-allow-health-checks` still logs.
