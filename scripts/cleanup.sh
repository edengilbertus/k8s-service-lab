#!/usr/bin/env bash
# Deletes the lab's kind cluster and nothing else.
set -euo pipefail
source "$(dirname "$0")/lib.sh"
need kind
kind delete cluster --name "$CLUSTER"
