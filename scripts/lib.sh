# Shared settings. Source this file; do not run it.
# shellcheck shell=bash disable=SC2034
CLUSTER=service-lab
NAMESPACE=service-lab
IMAGE=greeter-api:lab
NODE_IMAGE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)

# Always name the context, so the lab can never touch another cluster.
k() { kubectl --context "kind-$CLUSTER" -n "$NAMESPACE" "$@"; }

need() {
  local tool
  for tool in "$@"; do
    command -v "$tool" >/dev/null || { echo "Missing required tool: $tool" >&2; exit 1; }
  done
}

# Prints the IP of each ready endpoint behind the Service, one per line.
ready_endpoints() {
  k get endpointslices -l kubernetes.io/service-name=greeter-api \
    -o go-template='{{range .items}}{{range .endpoints}}{{if .conditions.ready}}{{index .addresses 0}}{{"\n"}}{{end}}{{end}}{{end}}' |
    sort -u
}

# Calls the API through the Service from inside the cluster. Retries for a few
# seconds because Service changes take a moment to reach every node.
request() {
  k exec client -- curl -fsS --max-time 3 --retry 5 --retry-delay 1 --retry-all-errors \
    http://greeter-api/api/greeting
}

# Recreates the workload from a manifest folder: broken or solution.
deploy() {
  k delete deployment,service greeter-api --ignore-not-found --wait
  k apply -f "$ROOT/manifests/$1/"
  k rollout status deployment/greeter-api --timeout=120s
}
