# Vault High Availability on Kubernetes — Learning Project

A step-by-step learning and lab project for building a three-node HashiCorp Vault cluster with Integrated Raft storage, TLS, Kubernetes authentication, Nginx ingress/load balancing concepts, and snapshot backup/recovery.

> **Lab scope:** This project is designed for learning and controlled testing. Three Vault pods on Minikube nodes that share one EC2 host demonstrate Vault service-level HA, but they do **not** provide host-, zone-, or region-level infrastructure HA.

## What you will build

- Three Vault server instances (`vault-0`, `vault-1`, `vault-2`)
- Integrated Raft storage and cluster joining
- One active node and two standby nodes (the active node can change)
- TLS for Vault API and cluster communication
- Kubernetes service discovery and StatefulSet persistent volumes
- A demo KV v2 secret, policy, Kubernetes auth role, and test workload
- Snapshot backup and restore runbooks
- Optional Nginx reverse-proxy/load-balancer example
- Optional GitHub Actions OIDC design notes

## Learning path

1. Read `docs/01-beginner-foundations.md`.
2. Prepare your lab using `docs/02-prerequisites-and-lab.md`.
3. Follow `docs/03-install-and-configure.md`.
4. Complete `docs/04-kubernetes-authentication.md`.
5. Test failover using `docs/05-ha-and-failover-lab.md`.
6. Learn backups and recovery in `docs/06-backup-and-restore.md`.
7. Review optional integrations and operations in `docs/07-advanced-operations.md`.

## Repository map

```text
vault-ha-kubernetes-learning-project/
├── README.md
├── LICENSE
├── .gitignore
├── config/
│   ├── vault.hcl.example
│   └── nginx.conf.example
├── k8s/
│   ├── namespace.yaml
│   ├── vault-service.yaml
│   ├── vault-statefulset.yaml
│   ├── vault-client.yaml
│   └── demo-secret.yaml
├── policies/
│   └── demo-readonly.hcl
├── scripts/
│   ├── preflight.sh
│   ├── raft-status.sh
│   └── snapshot-backup.sh
├── systemd/
│   ├── vault-snapshot.service.example
│   └── vault-snapshot.timer.example
└── docs/
    ├── 01-beginner-foundations.md
    ├── 02-prerequisites-and-lab.md
    ├── 03-install-and-configure.md
    ├── 04-kubernetes-authentication.md
    ├── 05-ha-and-failover-lab.md
    ├── 06-backup-and-restore.md
    ├── 07-advanced-operations.md
    ├── 08-troubleshooting.md
    └── 09-interview-and-resume-guide.md
```

## Important security rules

- Never commit unseal keys, root tokens, Kubernetes tokens, cloud credentials, TLS private keys, or real `.env` files.
- Do not use the demo secret or example certificates for production.
- Keep Vault unsealed only through your approved operational process.
- Enable and test audit logging before handling real secrets.
- Restrict network access to Vault API and cluster ports.
- Store Raft snapshots encrypted and restrict access to them.

## What is and is not automated

This repository provides example Kubernetes manifests, scripts, configuration templates, and detailed runbooks. It is **not** a fully automated production installer. You must adapt image versions, storage classes, TLS material, service-account permissions, addresses, and cloud settings to your environment. Test every command in a disposable lab first.

GitHub Actions OIDC and S3 backup are documented as integration patterns. They are not represented as end-to-end tested integrations in this project.

## Quick start

```bash
# 1. Check local tools and cluster access
bash scripts/preflight.sh

# 2. Create the namespace and services
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/vault-service.yaml

# 3. Review and customize the StatefulSet before applying
#    Follow docs/03-install-and-configure.md first.
```

Do not apply the StatefulSet blindly. The beginner guide explains the required TLS and configuration setup first.
