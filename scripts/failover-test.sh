#!/usr/bin/env bash
# Failover test: remove Web App B from the primary cluster, check the secondary answers, restore.
# A few requests can fail while the health check (10 s interval, 3 failures) removes the endpoint.
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"
echo "== Baseline";  for i in $(seq 1 6);  do curl -s "http://$LB_IP/b"; echo; done
kubectl --context=primary scale deployment/web-app-b -n app-b --replicas=0
echo "Waiting 60 s for the health check..."; sleep 60
echo "== During failover"; for i in $(seq 1 10); do curl -s "http://$LB_IP/b"; echo; done
kubectl --context=primary scale deployment/web-app-b -n app-b --replicas=3
kubectl --context=primary rollout status deployment/web-app-b -n app-b --timeout=300s
echo "Waiting 60 s for the endpoints to return..."; sleep 60
echo "== After restore"; for i in $(seq 1 6); do curl -s "http://$LB_IP/b"; echo; done
