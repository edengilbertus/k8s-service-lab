#!/usr/bin/env bash
# Puts the workload back to a known state: broken (default) or solution.
set -euo pipefail
source "$(dirname "$0")/lib.sh"
need kubectl

state=${1:-broken}
case "$state" in
  broken|solution) deploy "$state" ;;
  *) echo "Usage: $0 [broken|solution]" >&2; exit 2 ;;
esac
echo "Deployed: $state"
