# 7. Advanced operations and integrations

## 7.1 Nginx reverse proxy / load balancer

`config/nginx.conf.example` is a starting example for forwarding HTTPS client requests to Vault nodes. It is not a complete production load-balancer configuration.

Before using it:
- Decide whether Nginx terminates TLS or passes TLS through.
- Configure certificate validation between Nginx and Vault.
- Confirm how standby nodes handle requests in your Vault version and topology.
- Configure health checks that distinguish active and standby behavior.
- Avoid sending write traffic to an endpoint that cannot correctly forward or serve it.
- Restrict access to the listener and administrative endpoints.

For Kubernetes deployments, compare this pattern with a Kubernetes Service, Ingress controller, or external load balancer. Avoid deploying two competing load-balancing layers without a clear design.

## 7.2 GitHub Actions OIDC

OIDC allows a GitHub Actions workflow to request a short-lived identity token and exchange it for a Vault token. This avoids storing a long-lived Vault token as a GitHub secret.

Conceptual steps:
1. Enable the JWT auth method in Vault.
2. Configure the GitHub Actions OIDC issuer.
3. Create a Vault role with strict bound claims (repository, owner, branch or environment).
4. Give the role only the policy required by the workflow.
5. Configure the workflow with `id-token: write`.
6. Exchange the GitHub-issued OIDC token for a short-lived Vault token.
7. Read only the required secret.

Issuer:

```text
https://token.actions.githubusercontent.com
```

Do not copy a role from a tutorial without checking the actual claims your workflow receives. Restrict `bound_subject`, repository owner, repository, branch, environment, and audience as appropriate. Use a short token TTL.

**Project status:** GitHub OIDC is a documented integration design, not a claimed end-to-end tested workflow. Repository owner, audience, subject claims, and policy paths must be validated in the target repository.

## 7.3 Jenkins

Jenkins is not configured by this project. A Jenkins integration would need a supported identity/authentication design, a narrowly scoped Vault role or auth method, credential handling, and a tested pipeline. Do not assume Jenkins is installed or working.

## 7.4 Audit logging

Vault audit devices record API requests and responses for security monitoring. Enable an audit device according to your operational policy and protect the audit destination. Audit logs may contain sensitive metadata; control access and retention.

Example command (choose an approved file path and permissions first):

```bash
vault audit enable file file_path=/vault/audit/audit.log
vault audit list
```

Ensure the directory exists and is writable by the Vault process. In Kubernetes, use a durable log shipping approach rather than assuming a container filesystem is permanent.

## 7.5 Production hardening topics

Before production use, design and test:
- Separate failure domains for Vault nodes.
- Trusted TLS certificates and certificate rotation.
- Auto-unseal using a supported KMS/HSM where appropriate.
- Least-privilege policies and auth roles.
- Audit logging and alerting.
- Snapshot encryption, off-site storage, retention, and restore drills.
- Network policies and firewall rules.
- Resource sizing and storage performance.
- Upgrade and rollback procedures.
- Incident response and key custody.
