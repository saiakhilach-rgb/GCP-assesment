#!/usr/bin/env bash
# Deploys what Terraform does not: Web App A and its autoscaler on both clusters, the internal load balancer
# Service, and (optionally) starts the Web App B pipeline. Replaces the manual kubectl steps.
# Usage: scripts/deploy-apps.sh [--run-pipeline]
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"
K8S="$(dirname "${BASH_SOURCE[0]}")/../k8s"

for ctx in primary secondary; do
  echo "== Web App A on $ctx"
  kubectl --context="$ctx" apply -f "$K8S/web-app-a.yaml"
  kubectl --context="$ctx" apply -f "$K8S/hpa-app-a.yaml"
  kubectl --context="$ctx" rollout status deployment/web-app-a -n app-a --timeout=300s
done

echo "== Internal load balancer Service (primary only)"
kubectl --context=primary create namespace app-b --dry-run=client -o yaml | kubectl --context=primary apply -f -
kubectl --context=primary apply -f "$K8S/web-b-internal.yaml"
echo "Waiting for the internal address (can take a few minutes)..."
for i in $(seq 1 30); do
  IP="$(kubectl --context=primary get svc web-app-b-internal -n app-b -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null || true)"
  [ -n "$IP" ] && break; sleep 10
done
echo "Internal address: ${IP:-not assigned yet}"
echo "Set it as var internal_lb_ip in terraform/01-platform and apply, so the DNS record points at it."

if [ "${1:-}" = "--run-pipeline" ]; then
  echo "== Starting the Web App B pipeline"
  gcloud builds triggers run deploy-web-app-b --branch=main --region=us-central1
else
  echo "Web App B is deployed by pipeline: push to main, or re-run with --run-pipeline."
fi
echo "Next: scripts/verify.sh"
