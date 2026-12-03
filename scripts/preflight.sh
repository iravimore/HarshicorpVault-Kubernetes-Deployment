#!/usr/bin/env bash
set -euo pipefail

echo "Checking required command-line tools..."
missing=0
for cmd in kubectl vault curl openssl; do
  if command -v "$cmd" >/dev/null 2>&1; then
    printf '  [OK] %s\n' "$cmd"
  else
    printf '  [MISSING] %s\n' "$cmd"
    missing=1
  fi
done

if command -v kubectl >/dev/null 2>&1; then
  echo
  echo "Checking Kubernetes API access..."
  kubectl cluster-info || {
    echo "Kubernetes API is not reachable. Check your cluster and kubeconfig."
    missing=1
  }
fi

if [[ "$missing" -ne 0 ]]; then
  echo
  echo "One or more checks failed. Install missing tools or fix cluster access."
  exit 1
fi

echo
echo "Preflight checks passed. This does not validate Vault configuration."
