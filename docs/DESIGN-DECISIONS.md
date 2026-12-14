# Design decisions and rationale

| Area | Decision | Why | Trade-off |
| --- | --- | --- | --- |
| Project | Reused the auto-created default project, renamed `gke-assessment` | Already linked to billing | Only the display name can change, never the ID |
| Hierarchy | Organization > folder `gke-platform` > project | Landing-zone idea: policies and IAM set once and inherited | Needed an extra grant (`folderAdmin`) and `gcloud beta projects move` |
| IAM | One service account per team (dev, ops, SRE, CI/CD, Grafana), narrow roles | Least privilege, and a personal Gmail account cannot invite teammates | In a company these roles go to Google Groups |
| Network | Custom-mode VPC, one subnet per cluster, plus ops and load balancer subnets | Segregation; secondary ranges make clusters VPC-native | The global external load balancer needs no subnet, `lb-subnet` serves the internal one |
| Firewall | Two ingress rules with specific sources (`10.0.0.0/8`, Google health check ranges) | Ingress is blocked by default; egress is already allowed | Logging was off at first, then turned on for both rules for the review. The internal rule matches all east-west traffic (about 80 entries a minute), so it was switched off again afterwards; the health check rule still logs |
| Egress | Cloud NAT in both regions | Nodes are private and have no public IP | Small hourly cost |
| Managed services | Private Service Access range and connection | Cloud SQL and Memorystore can use private IPs later | Nothing uses it yet |
| Clusters | Autopilot, private nodes, public control plane endpoint | Less to manage, cheaper at small scale, reachable from Cloud Shell | Node pools are managed by Google, so no custom pools |
| Infrastructure as code | Terraform for the two clusters (applied), then a four-phase package for the rest | The package was written after the manual build, and its load balancer phase needs the endpoint groups to exist first | Only the clusters were applied here. The package is validated, not applied |
| Web App A | Stateless Deployment, 3 replicas, ConfigMap, HPA 3 to 6 at 60% CPU | Multi-pod, autoscaling and externalized config requirements | CPU requests are required for the HPA to work |
| Web App B | Flask app built and deployed by CI/CD | Shows the full pipeline with a real image | Needed a registry read grant for the nodes |
| CI/CD | Cloud Build with Developer Connect, running as `cicd-sa` | Runs inside the project, no keys, one image for both clusters | GitHub token sits in Secret Manager; `artifactregistry.admin` was granted so the pipeline can create the registry, broader than `writer` |
| Global ingress | One global external Application Load Balancer, standalone NEGs from both clusters as backends | Same result as Multi-cluster Ingress (one IP, nearest healthy cluster, failover) | MCI needs fleet and GKE Enterprise features |
| TLS | Google-managed certificate for `34-117-154-249.nip.io` | No domain owned, and nip.io resolves to the IP | A real domain should replace it for production |
| Logging | Sink to BigQuery with partitioned tables, then Grafana | Required export plus cheaper queries | A sink only copies logs written after it exists |
| Grafana | Grafana Cloud with a read-only service account | Hosted, needs no cluster capacity | Its access has since been removed, so the dashboard no longer loads live data. Self-hosting in GKE was rejected because it competes for scarce free-trial quota |
| WAF | Cloud Armor designed, not deployed | Free-trial quota for security policies is zero | Scanner traffic reaches the apps, and unknown paths get a 200 from Web App A |
| Mesh, Binary Authorization, Cloud SQL, Redis, Pub/Sub | Skipped | Optional, costly or heavy for a free trial | Documented as future work |
| Cost control | Left running until the review, cleanup script prepared | A live endpoint is part of the first deliverable | About 200 to 250 rupees a day of trial credit |
