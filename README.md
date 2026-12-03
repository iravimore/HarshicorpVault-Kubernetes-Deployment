Vault High Availability (Lab)

Learn and create a 3 node HashiCorp Vault cluster. Features include: Integrated Raft backend, TLS and Kubernetes authentication plus an overview of Nginx for ingress/load-balancing. Backups and restoration are also covered.

> Note: This is both an educational and test lab. Although 3 Minikube nodes (on a single EC2 host) can form a Vault cluster and offer service-level high availability, host, zone and region infrastructure HA is not achieved.

What will be created:

Three Vault servers (vault-0, vault-1 and vault-2).
Integrated Raft and cluster formation.
Primary and secondary nodes (primary may vary).
TLS for Vault and cluster communications.
Kubernetes services and StatefulSet volumes.
Example KV v2 secret, policy, Kubernetes auth role and sample work-load.
Backup and restore procedures.
[Optional] Example Nginx reverse proxy/load balancer.
[Optional] Design information for GitHub Actions and OIDC.

Learning sequence:

Refer to docs/01-beginner-foundations.md.
Use docs/02-prerequisites-and-lab.md to set up your lab.
Implement docs/03-install-and-configure.md.
Perform Kubernetes authentication (docs/04-kubernetes-authentication.md).
Test high availability/fail-over (docs/05-ha-and-failover-lab.md).
Study backup and restore (docs/06-backup-and-restore.md).
[Optional] Investigate further integration and operations information (docs/07-advanced-operations.md).
Repository structure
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
Important security:

Never commit unseal, root or Kubernetes tokens, cloud access details, TLS private keys and .env files.
Avoid using the sample secret and certificate examples for live environments.
Only Keep Vault unsealed according to your defined operations procedure.
Turn on and test Vault auditing prior to working with genuine secrets.
Limit access to Vault cluster and API ports.
Ensure Raft backups are encrypted and control access to them.

Automated or manual?

Whilst this repo contains sample Kubernetes definitions, scripts, and configuration together with in-depth procedures, it does not offer complete auto-implementation. You will need to modify image, storage class, TLS, service account and address details together with cloud information to match your environment. Always run and validate commands within a temporary lab.
Although information is given about integrating GitHub Actions (OIDC) and S3 for backup, these are shown as design approaches rather than as thoroughly tested solutions within this project.
Getting started
```bash
# 1. Check local tools and cluster access
bash scripts/preflight.sh
# 2. Create the namespace and services
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/vault-service.yaml
# 3. Review and customize the StatefulSet before applying
#    Follow docs/03-install-and-configure.md first.
```

Bear in mind that you should not directly deploy the StatefulSet. An initial section of the beginner’s documentation highlights the necessary TLS and configuration information.
