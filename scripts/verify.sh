#!/usr/bin/env bash
# Checks the student's fix. Says which layer fails, not how to fix it.
set -euo pipefail
source "$(dirname "$0")/lib.sh"
need kubectl

fail() { echo "FAIL  $1"; echo; echo "Not fixed yet. $2"; exit 1; }

k rollout status deployment/greeter-api --timeout=60s >/dev/null 2>&1 ||
  fail "Pods are ready" "Look at the pods first."
echo "PASS  Pods are ready"

[[ -n "$(ready_endpoints)" ]] ||
  fail "Service has endpoints" "How does a Service choose its pods?"
echo "PASS  Service has endpoints"

response=$(request 2>/dev/null) ||
  fail "API answers from inside the cluster" "Follow the request from the Service to the process in the pod."
echo "PASS  API answers from inside the cluster"
echo
echo "Fixed. Response: $response"
