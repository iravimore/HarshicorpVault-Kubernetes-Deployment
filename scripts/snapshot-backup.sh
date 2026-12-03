#!/usr/bin/env bash
set -euo pipefail

: "${VAULT_ADDR:?Set VAULT_ADDR}"
: "${VAULT_CACERT:?Set VAULT_CACERT}"
: "${VAULT_SNAPSHOT_DIR:?Set VAULT_SNAPSHOT_DIR}"
: "${S3_BUCKET:?Set S3_BUCKET}"

command -v vault >/dev/null 2>&1 || { echo "vault CLI is required"; exit 1; }
command -v aws >/dev/null 2>&1 || { echo "AWS CLI is required for S3 upload"; exit 1; }

mkdir -p "$VAULT_SNAPSHOT_DIR"
timestamp="$(date -u +%Y%m%dT%H%M%SZ)"
snapshot="${VAULT_SNAPSHOT_DIR}/vault-raft-${timestamp}.snap"

echo "Creating Raft snapshot: $snapshot"
vault operator raft snapshot save "$snapshot"

echo "Inspecting snapshot metadata..."
vault operator raft snapshot inspect "$snapshot"

echo "Uploading snapshot to s3://${S3_BUCKET}/vault-raft/"
aws s3 cp "$snapshot" "s3://${S3_BUCKET}/vault-raft/"

echo "Backup upload completed. Verify encryption, access controls, retention, and restore separately."
