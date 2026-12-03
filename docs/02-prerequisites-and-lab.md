# 2. Prerequisites and lab preparation

This chapter prepares an Ubuntu-based learning environment. Commands may need small changes for your distribution and Kubernetes version.

## 2.1 Tools you need

- Ubuntu or another supported Linux distribution
- `kubectl`
- Minikube or a Kubernetes cluster
- Helm (optional; manifests in this repository do not require Helm)
- Vault CLI
- Docker or another container runtime
- `curl`, `jq`, and OpenSSL

Check whether the commands are available:

```bash
kubectl version --client
minikube version
vault version
docker --version
curl --version
jq --version
openssl version
```

If a command is missing, install it using the official documentation for that tool. Avoid copying installation commands from unknown websites.

## 2.2 Check your Kubernetes cluster

```bash
kubectl cluster-info
kubectl get nodes -o wide
kubectl get storageclass
```

What these commands do:
- `cluster-info` shows the Kubernetes API endpoint.
- `get nodes` lists the cluster nodes.
- `get storageclass` shows available persistent-volume provisioning options.

If `kubectl get nodes` fails, fix cluster access before deploying Vault.

## 2.3 Create a namespace

A namespace keeps the lab's Kubernetes resources grouped together.

```bash
kubectl apply -f k8s/namespace.yaml
kubectl get namespaces
```

Expected result: a namespace named `vault`.

## 2.4 Check persistent storage

Vault must keep its data when a pod restarts. Kubernetes PersistentVolumeClaims (PVCs) request persistent storage.

```bash
kubectl get storageclass
kubectl get pvc -n vault
```

The example StatefulSet requests a 5 GiB PVC per Vault pod. Change this to match your storage capacity and StorageClass.

## 2.5 Plan your addresses

Before configuring the cluster, write down:
- Kubernetes namespace: `vault`
- StatefulSet name: `vault`
- Pod DNS names: `vault-0.vault-internal`, `vault-1.vault-internal`, `vault-2.vault-internal`
- Vault API port: `8200`
- Vault cluster port: `8201`
- TLS certificate names/SANs that match the DNS names used by clients and peers

Do not assume the example DNS names match every cluster. Confirm them in your environment.

## 2.6 Preflight script

Run:

```bash
bash scripts/preflight.sh
```

The script checks that key commands exist and that `kubectl` can reach a cluster. It does not install software or prove that Vault is correctly configured.
