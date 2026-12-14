#!/usr/bin/env bash
# Removes what the assessment created. IRREVERSIBLE and it takes the live endpoint down.
# Do not run until the assessment has been reviewed and the evidence is saved.
# Usage: CONFIRM=yes scripts/cleanup.sh
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"
[ "$CONFIRM" = "yes" ] || { echo "Refusing to run. Set CONFIRM=yes to proceed."; exit 1; }
set +e   # keep going if one item is already gone

echo "== 1. Load balancer"
gcloud compute forwarding-rules delete web-http-rule web-https-rule --global -q
gcloud compute target-http-proxies  delete web-http-proxy  --global -q
gcloud compute target-https-proxies delete web-https-proxy --global -q
gcloud compute ssl-certificates delete web-cert --global -q
gcloud compute url-maps delete web-url-map --global -q
gcloud compute backend-services delete app-a-backend app-b-backend --global -q
gcloud compute health-checks delete app-health-check --global -q
gcloud compute addresses delete web-lb-ip --global -q

echo "== 2. Internal load balancer and private DNS"
kubectl --context=primary delete service web-app-b-internal -n app-b
gcloud dns record-sets delete web-b.internal.example.com. --zone=internal-zone --type=A -q
gcloud dns managed-zones delete internal-zone -q

echo "== 3. Clusters (this removes every pod and Service)"
gcloud container clusters delete gke-primary   --region us-central1 -q
gcloud container clusters delete gke-secondary --region us-east1   -q

echo "== 4. Network"
gcloud compute routers nats delete nat-central --router=router-central --region=us-central1 -q
gcloud compute routers nats delete nat-east    --router=router-east    --region=us-east1 -q
gcloud compute routers delete router-central --region=us-central1 -q
gcloud compute routers delete router-east    --region=us-east1 -q
gcloud compute firewall-rules delete gke-vpc-allow-internal gke-vpc-allow-health-checks -q
gcloud services vpc-peerings delete --network=gke-vpc --service=servicenetworking.googleapis.com -q
gcloud compute addresses delete google-managed-services-gke-vpc --global -q
gcloud compute networks subnets delete gke-primary-subnet ops-subnet lb-subnet --region=us-central1 -q
gcloud compute networks subnets delete gke-secondary-subnet --region=us-east1 -q
gcloud compute networks delete gke-vpc -q

echo "== 5. Registry, logging, service accounts"
gcloud artifacts repositories delete web-images --location=us-central1 -q
gcloud logging sinks delete gke-logs-sink -q
bq rm -r -f -d "$P:gke_logs"
for sa in dev-team-sa ops-team-sa sre-team-sa cicd-sa grafana-sa; do gcloud iam service-accounts delete "$sa@$P.iam.gserviceaccount.com" -q; done

echo "== Left for you to remove in the console:"
echo "   Cloud Build trigger deploy-web-app-b, Developer Connect connection github-conn, the Secret Manager secret it created,"
echo "   the Cloud Monitoring uptime check web-app-b-https, the GitHub app installation, and the Grafana Cloud stack."
echo "Then check Billing > Reports to see that nothing is still running."
