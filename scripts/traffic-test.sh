#!/usr/bin/env bash
# Send requests through the global load balancer. Usage: scripts/traffic-test.sh [count]
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"
N="${1:-10}"
for i in $(seq 1 "$N"); do curl -s "https://$LB_HOST/b"; echo; done
