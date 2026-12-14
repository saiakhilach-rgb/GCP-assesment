#!/usr/bin/env bash
# Cloud Shell forgets its login after idling. Run this first when a command says "no credentialed accounts".
# Usage: . scripts/login.sh    (source it, so the exports stay in your shell)
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"
if ! gcloud auth list --filter=status:ACTIVE --format="value(account)" | grep -q .; then
  gcloud auth login --no-launch-browser
fi
gcloud config set project "$P"
# Terraform sometimes cannot read Cloud Shell's metadata token, so hand it one explicitly.
export GOOGLE_OAUTH_ACCESS_TOKEN="$(gcloud auth print-access-token)"
gcloud container clusters get-credentials gke-primary   --region us-central1 >/dev/null
gcloud container clusters get-credentials gke-secondary --region us-east1   >/dev/null
kubectl config rename-context "gke_${P}_us-central1_gke-primary"  primary   2>/dev/null || true
kubectl config rename-context "gke_${P}_us-east1_gke-secondary"   secondary 2>/dev/null || true
echo "Ready: project=$P, contexts: primary, secondary"
