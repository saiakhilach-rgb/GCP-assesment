# Step-by-step setup

Commands in the order they were run. `P` is the project ID. Every phase was verified before the next one began.
Run `. scripts/login.sh` first whenever Cloud Shell says "no credentialed accounts".
The commands below are what was run by hand, except the clusters, which were created with Terraform (`terraform/clusters-as-applied/`). `docs/TERRAFORM.md` describes how the same setup is reproduced with Terraform and `scripts/deploy-apps.sh`.

```bash
P=project-3809ec9e-25dc-4085-ac7
gcloud config set project $P
```

## 1. Account and project
Create a Google account, start the free trial (Individual profile, UPI needed a refundable 1,000 rupee prepayment), open https://shell.cloud.google.com.

## 2. Resource hierarchy
```bash
gcloud organizations list
gcloud organizations add-iam-policy-binding ORG_ID --member="user:YOU" --role="roles/resourcemanager.folderAdmin"
gcloud resource-manager folders create --display-name="gke-platform" --organization=ORG_ID
gcloud beta projects move $P --folder=FOLDER_ID
gcloud projects get-ancestors $P        # project, folder, organization
```

## 3. APIs and IAM
```bash
gcloud services enable container.googleapis.com compute.googleapis.com logging.googleapis.com monitoring.googleapis.com \
  bigquery.googleapis.com iam.googleapis.com artifactregistry.googleapis.com
for sa in dev-team-sa ops-team-sa sre-team-sa cicd-sa; do gcloud iam service-accounts create $sa; done
# roles: see terraform/01-platform/iam.tf for the exact binding of each account
```

## 4. Network (console or Terraform `01-platform`)
VPC `gke-vpc` (custom mode) with `gke-primary-subnet` 10.0.0.0/20 (pods 10.4.0.0/14, services 10.8.0.0/20, us-central1),
`gke-secondary-subnet` 10.1.0.0/20 (pods 10.12.0.0/14, services 10.16.0.0/20, us-east1), `ops-subnet` 10.2.0.0/24, `lb-subnet` 10.3.0.0/24.
Firewall: `gke-vpc-allow-internal` (10.0.0.0/8, tcp/udp/icmp) and `gke-vpc-allow-health-checks` (130.211.0.0/22 and 35.191.0.0/16, tcp 80 and 8080).
Firewall logging was switched on afterwards for both rules (`gcloud compute firewall-rules update RULE --enable-logging --logging-metadata=include-all`). The internal rule logged about 80 entries a minute, so it was switched off again afterwards (`--no-enable-logging`). Only the health check rule keeps `log_config` in Terraform. View it in Logs Explorer with `log_id("compute.googleapis.com/firewall")`.
Cloud NAT `nat-central` and `nat-east` with routers `router-central` and `router-east`.
Private Service Access: allocated range `google-managed-services-gke-vpc` plus the private connection.

## 5. Clusters
```bash
cd terraform/clusters-as-applied && terraform init && terraform apply   # what was actually run: gke-primary and gke-secondary, Autopilot, private nodes
gcloud container clusters get-credentials gke-primary   --region us-central1
gcloud container clusters get-credentials gke-secondary --region us-east1
kubectl config rename-context gke_${P}_us-central1_gke-primary primary
kubectl config rename-context gke_${P}_us-east1_gke-secondary  secondary
```

## 6. Web App A and its autoscaler (both clusters)
```bash
for c in primary secondary; do
  kubectl --context=$c apply -f k8s/web-app-a.yaml
  kubectl --context=$c apply -f k8s/hpa-app-a.yaml
done
kubectl --context=primary get pods -n app-a ; kubectl --context=primary get hpa -n app-a
```

## 7. Web App B through CI/CD
1. GitHub repository with `app/app.py`, `app/requirements.txt`, `app/Dockerfile`, `k8s/deployment.yaml` (this repo's `k8s/web-app-b.yaml`) and `cloudbuild.yaml`.
2. `gcloud services enable cloudbuild.googleapis.com developerconnect.googleapis.com secretmanager.googleapis.com`
3. Extra roles for `cicd-sa`: `logging.logWriter`, `artifactregistry.admin`, `cloudbuild.builds.builder`.
4. Console: Developer Connect connection `github-conn` (us-central1) to the single repository; grant the Cloud Build service agent `developerconnect.tokenAccessor`.
5. Cloud Build trigger `deploy-web-app-b`: push to `^main$`, file `cloudbuild.yaml`, service account `cicd-sa`.
6. Let the nodes pull images: `gcloud artifacts repositories add-iam-policy-binding web-images --location=us-central1 --member="serviceAccount:PROJECT_NUMBER-compute@developer.gserviceaccount.com" --role="roles/artifactregistry.reader"`

## 8. Global load balancer
```bash
# named NEGs (already in k8s/web-app-a.yaml and k8s/web-app-b.yaml)
kubectl --context=primary annotate service web-app-a -n app-a --overwrite cloud.google.com/neg='{"exposed_ports":{"80":{"name":"app-a-neg"}}}'
# ...same for secondary, and for web-app-b / app-b-neg
gcloud compute network-endpoint-groups list
# Terraform equivalent of the hand-made load balancer (validated, not applied here):
# cd terraform/02-load-balancer && terraform init && terraform apply
```
Created by hand in the original build: health check `app-health-check`, backend services `app-a-backend` and `app-b-backend` with both NEGs,
URL map `web-url-map` (`/a`, `/b`, prefix rewrite to `/`), global IP `web-lb-ip`, proxies and forwarding rules on 80 and 443, managed certificate `web-cert`.

## 9. Internal load balancer and private DNS
```bash
gcloud services enable dns.googleapis.com
kubectl --context=primary apply -f k8s/web-b-internal.yaml     # address appears in lb-subnet, for example 10.3.0.2
gcloud dns managed-zones create internal-zone --dns-name="internal.example.com." --visibility=private --networks=gke-vpc --description="Private zone"
gcloud dns record-sets create web-b.internal.example.com. --zone=internal-zone --type=A --ttl=300 --rrdatas=10.3.0.2
```

## 10. Logging to BigQuery
```bash
bq --location=US mk --dataset $P:gke_logs
gcloud logging sinks create gke-logs-sink bigquery.googleapis.com/projects/$P/datasets/gke_logs \
  --log-filter='resource.type=("k8s_container" OR "k8s_cluster" OR "k8s_pod" OR "k8s_node" OR "http_load_balancer")' --use-partitioned-tables
# grant the sink's writer identity BigQuery Data Editor (project-wide in the original, dataset-only in Terraform)
gcloud compute backend-services update app-a-backend --global --enable-logging --logging-sample-rate=1.0
gcloud compute backend-services update app-b-backend --global --enable-logging --logging-sample-rate=1.0
```
Queries: `bigquery/`.

## 11. Grafana, Trace, Profiler, Error Reporting, uptime check
See `observability/README.md`. Enable `cloudtrace.googleapis.com cloudprofiler.googleapis.com clouderrorreporting.googleapis.com`.
Uptime check `web-app-b-https`: HTTPS, host `34-117-154-249.nip.io`, path `/b`, every 5 minutes.

## 12. Verification
`scripts/verify.sh`, `scripts/traffic-test.sh`, `scripts/failover-test.sh`.

## 13. Clean-up
`CONFIRM=yes scripts/cleanup.sh` after the review.
