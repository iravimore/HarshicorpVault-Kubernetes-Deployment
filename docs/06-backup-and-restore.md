# 6. Raft snapshot backup and restore

A snapshot is a point-in-time backup of Vault's Integrated Storage data. A backup is useful only if you can restore it, so restoration testing is part of the process.

## 6.1 Create a local snapshot

Authenticate to Vault with an identity that has permission to create snapshots.

```bash
vault operator raft snapshot save vault-raft-snapshot.snap
```

Check the file:

```bash
ls -lh vault-raft-snapshot.snap
```

Treat the snapshot as highly sensitive. It contains Vault data and must be protected.

## 6.2 Inspect snapshot metadata

```bash
vault operator raft snapshot inspect vault-raft-snapshot.snap
```

This checks the snapshot structure and displays metadata. It is not a substitute for a full restore test.

## 6.3 Upload to S3 (optional)

The example script `scripts/snapshot-backup.sh` creates a snapshot and can upload it to an S3 bucket using the AWS CLI.

Set the required environment variables in your shell or a secure runtime environment:

```bash
export VAULT_ADDR="https://vault.example.internal:8200"
export VAULT_CACERT="/path/to/ca.crt"
export VAULT_SNAPSHOT_DIR="$HOME/vault-snapshots"
export S3_BUCKET="your-private-vault-backup-bucket"
```

Authenticate to Vault using your approved method, then run:

```bash
bash scripts/snapshot-backup.sh
```

The script does not configure the bucket, encryption, IAM, retention, or lifecycle rules. Configure those separately. Prefer a private bucket, server-side encryption, restrictive IAM, versioning, and tested retention controls.

## 6.4 Restore planning

A restore is a recovery operation, not a routine command. It can replace the current Vault data set. Perform it only with an approved recovery plan and a known-good snapshot.

High-level process:
1. Declare an incident and stop normal writes.
2. Identify the target cluster and snapshot.
3. Verify snapshot integrity and provenance.
4. Ensure the restore target is the intended cluster.
5. Follow the Vault version's official Raft snapshot restore procedure.
6. Reconcile seal/unseal or auto-unseal dependencies.
7. Verify Raft peers, policies, auth methods, and test secrets.
8. Record the recovery time and data recovery point.

Typical CLI restore form (verify version-specific flags and operational requirements first):

```bash
vault operator raft snapshot restore vault-raft-snapshot.snap
```

Do not run this against a live production cluster without an approved maintenance/recovery plan.

## 6.5 Backup checklist

- [ ] Snapshot creation succeeded.
- [ ] Snapshot is encrypted at rest.
- [ ] Upload identity has only required S3 permissions.
- [ ] Bucket is private and access is logged.
- [ ] Retention and versioning are configured.
- [ ] Restore has been tested in an isolated environment.
- [ ] Recovery instructions are accessible if Vault is unavailable.
