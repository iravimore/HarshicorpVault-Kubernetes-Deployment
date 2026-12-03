# 3. Install and configure the Vault cluster

This chapter builds the cluster. Read each step before running it.

## 3.1 Create a TLS certificate

Vault should use TLS so API traffic is encrypted. For a lab, you can create a private test CA and server certificate. Do not use a self-signed lab CA as a substitute for your organization's production certificate process.

Create a private working directory:

```bash
mkdir -p ~/vault-lab/tls
cd ~/vault-lab/tls
```

Create a lab CA:

```bash
openssl genrsa -out ca.key 4096
openssl req -x509 -new -nodes -key ca.key -sha256 -days 365 \
  -out ca.crt -subj "/CN=Vault Lab CA"
```

Create a server key and certificate request:

```bash
openssl genrsa -out vault.key 2048
openssl req -new -key vault.key -out vault.csr -subj "/CN=vault"
```

Create a file named `vault.ext` with DNS names that match the addresses your clients and Vault peers will use. Example:

```text
subjectAltName = DNS:vault,DNS:vault.vault.svc,DNS:vault-internal,DNS:vault-0.vault-internal,DNS:vault-1.vault-internal,DNS:vault-2.vault-internal,DNS:localhost,IP:127.0.0.1
extendedKeyUsage = serverAuth
```

Sign the certificate:

```bash
openssl x509 -req -in vault.csr -CA ca.crt -CAkey ca.key \
  -CAcreateserial -out vault.crt -days 365 -sha256 -extfile vault.ext
```

Check the certificate:

```bash
openssl verify -CAfile ca.crt vault.crt
openssl x509 -in vault.crt -noout -subject -issuer -ext subjectAltName
```

**Important:** The SAN list is only an example. Add every DNS name actually used by your Vault API and cluster connections. Protect `ca.key` and `vault.key`; never commit them to Git.

## 3.2 Create Kubernetes TLS secret

From the directory containing `ca.crt`, `vault.crt`, and `vault.key`:

```bash
kubectl create secret generic vault-tls \
  --namespace vault \
  --from-file=ca.crt=ca.crt \
  --from-file=tls.crt=vault.crt \
  --from-file=tls.key=vault.key
```

Check that it exists:

```bash
kubectl get secret vault-tls -n vault
```

## 3.3 Understand the Vault configuration

Open `config/vault.hcl.example`.

Important settings:
- `storage "raft"` enables Integrated Raft storage.
- `path` points to persistent storage.
- `node_id` must be unique for each node.
- `listener "tcp"` configures the API listener.
- `tls_cert_file` and `tls_key_file` enable TLS.
- `cluster_addr` is used for Vault node-to-node communication.
- `api_addr` is the address clients use to reach a node.

The example file is a starting template. A StatefulSet commonly uses a per-pod hostname to set a unique `node_id`, `api_addr`, and `cluster_addr`. Do not copy one static node ID to every replica.

## 3.4 Apply the Kubernetes services

```bash
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/vault-service.yaml
kubectl get services -n vault
```

The headless service provides stable DNS identities for StatefulSet pods. The regular service provides a Kubernetes API endpoint for clients. Confirm whether your chosen service/load-balancer design correctly handles active-node routing and standby forwarding.

## 3.5 Deploy the StatefulSet

Review `k8s/vault-statefulset.yaml` before applying:
- Confirm the Vault image version is pinned to a version you intend to test.
- Confirm the StorageClass and PVC size.
- Confirm TLS secret mount paths match the Vault configuration.
- Confirm each pod receives a unique node ID and correct advertised addresses.
- Confirm probes use the correct TLS and health-check behavior.
- Confirm resource requests/limits suit your cluster.

Apply:

```bash
kubectl apply -f k8s/vault-statefulset.yaml
kubectl get pods -n vault -w
```

Do not continue until you understand and have validated the manifest for your Kubernetes environment.

## 3.6 Initialize the first Vault node

Set the address to a reachable Vault endpoint. For an in-cluster shell, the DNS name may be `https://vault-0.vault-internal.vault.svc:8200`. Verify the actual service and DNS names first.

```bash
kubectl exec -it -n vault vault-0 -- sh
```

Inside the pod, set the API address if required by the image and shell:

```bash
export VAULT_ADDR="https://127.0.0.1:8200"
export VAULT_CACERT="/vault/userconfig/vault-tls/ca.crt"
vault status
```

Initialize only once:

```bash
vault operator init
```

This prints unseal key shares and an initial root token. Store them securely outside the cluster. Do not paste them into chat, tickets, source control, or shell history. If the cluster has already been initialized, do not initialize it again.

## 3.7 Unseal the first node

Use the number of key shares and threshold returned by initialization. Submit the required number of distinct unseal key shares:

```bash
vault operator unseal
```

Repeat the command with additional key shares until Vault reports `Sealed: false`. Never place real unseal keys in scripts or Kubernetes manifests.

## 3.8 Join the other nodes

The other Vault servers must join the existing Raft cluster before they are initialized independently. Do not run `vault operator init` on every pod.

From each additional node, use the documented `vault operator raft join` command with the reachable API address of the initialized node. Example pattern:

```bash
vault operator raft join https://vault-0.vault-internal.vault.svc:8200
```

The exact command must be run against the joining node's local Vault API endpoint, with TLS trust configured. After joining, unseal each joining node using the required unseal process.

Consult the official Vault Integrated Storage and Kubernetes deployment documentation for version-specific join and auto-join options. Validate the resulting membership before continuing.

## 3.9 Verify the cluster

```bash
vault status
vault operator raft list-peers
```

From Kubernetes:

```bash
kubectl get pods -n vault -o wide
kubectl get pvc -n vault
```

You should see three healthy Vault pods and three Raft peers after all nodes have joined successfully. Do not assume that three running pods means three healthy Raft members.
