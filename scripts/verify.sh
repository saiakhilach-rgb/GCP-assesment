#!/usr/bin/env bash
# Read-only health check of the whole setup.
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"
echo "== Hierarchy";            gcloud projects get-ancestors "$P"
echo "== Clusters";             gcloud container clusters list
echo "== Subnets";              gcloud compute networks subnets list --network=gke-vpc
echo "== NAT gateways";         gcloud compute routers nats list --router=router-central --region=us-central1; gcloud compute routers nats list --router=router-east --region=us-east1
echo "== Firewall rules";       gcloud compute firewall-rules list --filter="network:gke-vpc" --format="table(name,direction,sourceRanges.list(),logConfig.enable)"
echo "== NEGs";                 gcloud compute network-endpoint-groups list
echo "== Backend health (A)";   gcloud compute backend-services get-health app-a-backend --global | grep -E "healthState|backend:"
echo "== Backend health (B)";   gcloud compute backend-services get-health app-b-backend --global | grep -E "healthState|backend:"
echo "== Certificate";          gcloud compute ssl-certificates describe web-cert --global --format="value(managed.status)"
echo "== Pods";                 for c in primary secondary; do for ns in app-a app-b; do echo "-- $c/$ns"; kubectl --context=$c get pods -n $ns; done; done
echo "== HPA";                  kubectl --context=primary get hpa -n app-a
echo "== Endpoints";            curl -s "http://$LB_IP/a" | head -3; curl -s "http://$LB_IP/b"; echo
echo "== BigQuery tables";      bq ls gke_logs 2>/dev/null
