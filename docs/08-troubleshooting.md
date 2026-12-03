# 8. Troubleshooting guide

## 8.1 `kubectl` cannot connect to the API server

Check:

```bash
kubectl config current-context
kubectl cluster-info
kubectl get nodes
minikube status
```

Possible causes:
- Minikube is stopped.
- The current kubeconfig context is wrong.
- The cluster API server is not healthy.
- A VM, container runtime, or network issue is preventing access.

Fix Kubernetes connectivity before troubleshooting Vault.

## 8.2 Vault pod is pending

```bash
kubectl describe pod vault-0 -n vault
kubectl get pvc -n vault
kubectl get events -n vault --sort-by=.lastTimestamp
```

Look for:
- PVC not bound.
- Insufficient CPU or memory.
- Missing Secret.
- Image pull errors.
- Node scheduling constraints.

## 8.3 Vault is sealed

```bash
vault status
```

A sealed Vault cannot serve normal secret requests. Use the approved unseal or auto-unseal recovery process. Do not put unseal keys in a script to make the error disappear.

## 8.4 TLS certificate errors

Check:
- Is the CA trusted by the client?
- Does the certificate SAN include the exact hostname used?
- Is the certificate expired?
- Are the certificate and key mounted at the configured paths?
- Does the Vault process have permission to read them?

Useful command:

```bash
openssl s_client -connect vault.example.internal:8200 \
  -servername vault.example.internal -CAfile ca.crt
```

## 8.5 Raft node does not join

Check:
- The joining node can reach the existing node's API address.
- TLS validation succeeds.
- The existing node is initialized and unsealed.
- The joining node has not been initialized as a separate cluster.
- `api_addr` and `cluster_addr` are correct.
- The node has a unique node ID and its own persistent volume.

Commands:

```bash
vault status
vault operator raft list-peers
kubectl logs vault-1 -n vault
```

## 8.6 Kubernetes authentication fails

Check:
- The Kubernetes auth method is enabled.
- The Kubernetes API address is correct.
- The CA certificate matches the Kubernetes API.
- Vault's service account can perform TokenReview.
- The workload uses the expected service-account name and namespace.
- The role's bound values match the workload.
- The token audience matches the role configuration, if audience binding is used.

## 8.7 Policy denies a read

KV v2 data and metadata paths differ. For a secret at `secret/demo`, the data API path is `secret/data/demo`; metadata listing uses `secret/metadata/demo`.

Check the policy:

```bash
vault policy read demo-readonly
```

Check the secret engine mount:

```bash
vault secrets list
```

## 8.8 Snapshot upload fails

Check:
- AWS CLI is installed and configured.
- The bucket name and region are correct.
- The execution identity has the required upload permission.
- Network access to S3 is available.
- The snapshot file exists and is readable.

Never paste AWS secret keys into scripts or Git.
