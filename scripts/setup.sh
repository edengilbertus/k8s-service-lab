#!/usr/bin/env bash
# Creates the kind cluster, builds the API image and deploys the broken lab.
set -euo pipefail
source "$(dirname "$0")/lib.sh"
need docker kind kubectl

if ! kind get clusters 2>/dev/null | grep -qx "$CLUSTER"; then
  kind create cluster --name "$CLUSTER" --image "$NODE_IMAGE" --wait 120s
fi

docker build -t "$IMAGE" "$ROOT/app"
kind load docker-image "$IMAGE" --name "$CLUSTER"

k apply -f "$ROOT/manifests/namespace.yaml"
k apply -f "$ROOT/manifests/client.yaml"
k wait --for=condition=Ready pod/client --timeout=120s
deploy broken

# Lets students type plain kubectl commands without -n.
kubectl config set-context "kind-$CLUSTER" --namespace="$NAMESPACE" >/dev/null

echo
echo "The lab is ready. The pods are healthy, but http://greeter-api does not answer."
echo "Start with: kubectl --context kind-$CLUSTER get pods"
echo "Check your work with: make verify"
