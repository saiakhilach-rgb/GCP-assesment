# Review questions and answers

Short, honest answers to what a reviewer is likely to ask. Evidence is indexed in `evidence/README.md`; the full story is in the report.

## What was built

**What did you build?**
Two private Autopilot GKE clusters (`gke-primary` in us-central1, `gke-secondary` in us-east1) in one VPC, two stateless web apps on both, one global external HTTPS load balancer in front, a Cloud Build pipeline for Web App B, logs exported to BigQuery, and a four-panel Grafana dashboard.

**What is Web App A and Web App B?**
A is Google's `hello-app` sample with 3 or more pods and an autoscaler (3 to 6 pods at 60% CPU). B is a small Flask app that returns its pod and cluster name, built and deployed by CI/CD.

**Where is the evidence?**
`evidence/` (screenshots with an index), `observability/GKE_Observability.json` (dashboard), `bigquery/` (queries), `docs/TROUBLESHOOTING.md` (problems and fixes).

## Choices

**Why Autopilot and not Standard?**
Less to manage and pay-per-pod, which suits a small free-trial setup. The trade-off is less control: Google manages the node pools, so there is no custom node pool design to show.

**Why a global load balancer with NEGs instead of Multi-cluster Ingress?**
Multi-cluster Ingress and Services need fleet and GKE Enterprise features, which I expected to cost extra on a free trial (I did not price them). A global load balancer with the NEGs of both clusters as backends gives the same result: one IP, nearest healthy cluster, health-check failover. The failover test proves it.

**How does failover work and how fast is it?**
A health check runs every 10 seconds and three failures remove an endpoint, so failover takes about 30 seconds. In the first run one request failed during that window; a second run, after the annotation fix, had none. It can be shortened with a faster check, at the cost of more check traffic and a higher risk of false alarms. `scripts/failover-test.sh` repeats the test.

**Why nip.io?**
No domain was owned. `34-117-154-249.nip.io` resolves to the load balancer IP and Google issued a managed certificate for it (status ACTIVE). In production a real domain with a public Cloud DNS zone replaces it.

**Why a private DNS zone and an internal load balancer?**
East-west traffic: `web-b.internal.example.com` points to an internal load balancer at `10.3.0.2` in `lb-subnet`. A test pod inside the cluster resolved the name and received Web App B's reply.

**Why four subnets?**
One per cluster (each with `pods` and `services` ranges, which makes the clusters VPC-native), `ops-subnet` for monitoring and operations tools, and `lb-subnet` for internal load balancers. The global external load balancer sits outside the VPC and needs no subnet.

**Why Private Service Access when there is no database?**
It prepares Cloud SQL or Memorystore for Web App B, and holding the range and connection is free. Nothing uses it yet.

## Security

**Why is there no Cloud Armor?**
The free trial's quota for security policies is zero. The design is documented (preconfigured rules for local file inclusion and remote code execution). The logs show real scanner traffic, so it would be the first addition on a paid account.

**The scanners got HTTP 200. Is that a hole?**
Not by itself: Web App A answers every path with a greeting and the URL map sends unknown paths to it, so nothing sensitive is returned. It is untidy. Returning 404 for unknown hosts and paths is the better design and has not been done.

**Is HTTP still open?**
Yes. Port 80 serves plain HTTP and does not redirect to HTTPS. A redirect is a standard improvement that was not made, because it would break the plain-HTTP tests and the managed certificate covers only the nip.io name.

**How are permissions handled?**
One service account per team (dev, ops, SRE, CI/CD, Grafana) with narrow roles. The CI/CD account has `artifactregistry.admin`, broader than needed, so the pipeline can create the registry. In production the registry would come from Terraform and the pipeline would only push.

**Where are the secrets?**
The GitHub token sits in Secret Manager. No credentials are in the repository (`.gitignore` blocks key files, and the whole tree was scanned).

**Why is the cluster control plane public?**
So it can be managed from Cloud Shell. Nodes are private. In production authorized networks or a private endpoint would restrict it.

## Operations

**How is Web App B deployed?**
A push to `main` starts Cloud Build, which runs as the least-privilege account `cicd-sa`, builds the image, pushes it to Artifact Registry and deploys it to both clusters. For example build 883450b4 (commit 7ce7e09) took 43 seconds.

**What went wrong along the way?**
Four problems are written up with cause and fix (`docs/TROUBLESHOOTING.md`): nodes could not pull from the private registry (403, fixed with a repository-level reader grant), a pod stuck Pending on free-trial quota after a rolling restart, one request failing in the failover switch-over window, and the Cloud Armor policy blocked by a zero quota.

**Can the setup be reproduced?**
Mostly. Terraform has four phases (`terraform/00-bootstrap` to `03-cicd`) and `scripts/deploy-apps.sh` deploys the apps. All four phases pass `terraform validate`. Only the two clusters were created with Terraform (`terraform/clusters-as-applied/`, applied). The rest was built by hand and then written as this package, which was validated but not applied, because its resources already exist in this project and applying it would collide with them. A fresh project is needed. The GitHub connection and the Grafana stack are manual by necessity.

**What was skipped, and why?**
Cloud Armor (quota zero), Multi-cluster Ingress (replaced), Shared VPC, service mesh and Binary Authorization (optional), Cloud SQL, Memorystore and Pub/Sub (optional), Trace and Profiler data (the sample apps are not instrumented), an HTTP-to-HTTPS redirect and a 404 default route.

**How does the observability work?**
A log sink copies container, cluster, pod, node and load balancer logs into BigQuery (partitioned tables). Six sample queries analyse them. Grafana Cloud shows four panels: error rate and latency percentiles from BigQuery, pod restarts and CPU and memory from Cloud Monitoring. Error Reporting and an uptime check complement them. Trace and Profiler are enabled but empty.

**Why is the restart panel flat?**
No containers restarted in that window, and the panel plots the raw cumulative counter per container. The earlier problems were pods that never started, which is not a restart.

**Why do CPU and memory read above 1?**
The axis is a ratio to each container's resource request, so 1.0 is 100% of what it asked for. Values above 1 mean a container used more than it requested.

## Cost and next steps

**What does it cost?**
About 200 to 250 rupees a day of the free-trial credit with everything running. On 13 December 2026 the billing report showed 26,770.71 of 27,732.38 rupees remaining and nothing charged to the card.

**What would you do next with more time?**
Cloud Armor, a 404 default route, an HTTP-to-HTTPS redirect, a real domain and public DNS zone, OpenTelemetry tracing in the apps, dataset-level IAM grants instead of project-wide ones, Binary Authorization, and applying the Terraform in a fresh project.

**What would you do differently?**
Create the registry in Terraform and let the pipeline only push, and keep manifests as the single source of truth so a hand-made change on a live object never needs to be copied back.
