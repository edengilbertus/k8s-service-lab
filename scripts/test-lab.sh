#!/usr/bin/env bash
# Maintainer test: walks through the faults in order and confirms that each one
# exists, and that each fix exposes the next. Contains spoilers.
set -euo pipefail
source "$(dirname "$0")/lib.sh"
need kubectl curl

step() { echo; echo "== $1"; }
die() { echo "ERROR: $1" >&2; exit 1; }
expect_unsolved() {
  if "$ROOT/scripts/verify.sh"; then die "verify passed while the lab is still broken"; fi
}
expect_no_answer() {
  if request; then die "the API answered, but this fault should block it"; fi
}
wait_for_endpoints() {
  for _ in {1..20}; do
    [[ -z "$(ready_endpoints)" ]] || return 0
    sleep 1
  done
  die "no ready endpoints appeared"
}

step "Broken lab: pods are ready, Service has no endpoints"
"$ROOT/scripts/reset.sh" broken
sleep 5
[[ -z "$(ready_endpoints)" ]] || die "expected no endpoints"
expect_no_answer
expect_unsolved

step "Selector fixed: endpoints exist, targetPort still wrong"
k patch service greeter-api --type=merge -p '{"spec":{"selector":{"app":"greeter-api"}}}'
wait_for_endpoints
expect_no_answer
expect_unsolved

step "targetPort fixed: app still listens on loopback only"
k patch service greeter-api --type=json \
  -p '[{"op":"replace","path":"/spec/ports/0/targetPort","value":8080}]'
expect_no_answer
expect_unsolved

step "port-forward works even though the Service does not"
# Calls kubectl directly so that $! is the port-forward itself, not a subshell.
kubectl --context "kind-$CLUSTER" -n "$NAMESPACE" \
  port-forward deployment/greeter-api 18080:8080 >/dev/null &
forward=$!
trap 'kill "$forward" 2>/dev/null || true' EXIT
curl -fsS --max-time 3 --retry 10 --retry-delay 1 --retry-all-errors http://127.0.0.1:18080/api/greeting
kill "$forward"

step "Listening address fixed: lab solved"
k set env deployment/greeter-api LISTEN_ADDR=0.0.0.0:8080
k rollout status deployment/greeter-api --timeout=120s
"$ROOT/scripts/verify.sh"

step "Reset restores the faults"
"$ROOT/scripts/reset.sh" broken
expect_unsolved

step "Solution manifests pass"
"$ROOT/scripts/reset.sh" solution
"$ROOT/scripts/verify.sh"

echo
echo "All lab stages behave as designed."
