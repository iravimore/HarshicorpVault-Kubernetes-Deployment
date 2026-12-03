# 4. Kubernetes authentication and a read-only application

This chapter teaches Vault to trust a Kubernetes workload identity.

## 4.1 Enable KV v2

Within a Vault CLI session authenticated as an administrator:

```bash
vault secrets enable -path=secret kv-v2
```

If it is already enabled, there is no need to enable it again.

Check the mounted engines:

```bash
vault secrets list
```

## 4.2 Add a demo secret

```bash
vault kv put secret/demo username="demo-user" password="change-this-demo-value"
```

This is sample data only. Never use a real password in a training example or commit real secrets to Git.

Read it:

```bash
vault kv get secret/demo
```

## 4.3 Define a demo read-only policy

The policy is stored in `policies/demo-readonly.hcl`.

```bash
vault policy write demo-readonly policies/demo-readonly.hcl
```

This policy permits reading the KV v2 data path `secret/data/demo` and listing metadata under `secret/metadata/demo`. KV v2 uses different API paths for data and metadata.

## 4.4 Enable Kubernetes authentication

```bash
vault auth enable kubernetes
```

If it is already enabled, do not enable it again.

## 4.5 Configure Kubernetes authentication

Vault needs the Kubernetes API address and a CA certificate so it can validate the Kubernetes API. In a Vault pod running inside the same Kubernetes cluster, the service-account mount often provides the CA certificate and token.

Example lab command:

```bash
vault write auth/kubernetes/config \
  kubernetes_host="https://10.96.0.1:443" \
  kubernetes_ca_cert=@/var/run/secrets/kubernetes.io/serviceaccount/ca.crt
```

The IP `10.96.0.1` is an example only. Discover your Kubernetes API service address:

```bash
kubectl get service kubernetes -o wide
```

The Vault server's service account needs permission to perform TokenReview. Review the service account and RBAC resources in your cluster and follow Vault's official Kubernetes auth setup instructions. Do not grant broad cluster-admin permissions as a shortcut.

## 4.6 Create the application role

```bash
vault write auth/kubernetes/role/demo-app \
  bound_service_account_names=demo-app \
  bound_service_account_namespaces=demo \
  policies=demo-readonly \
  ttl=1h
```

This binds the Vault role to a Kubernetes service account named `demo-app` in the `demo` namespace. Some Vault versions and configurations support an `audience` setting; use it only when the projected service-account token's audience is configured to match.

## 4.7 Create the namespace and service account

```bash
kubectl create namespace demo
kubectl create serviceaccount demo-app -n demo
```

Or apply the supplied manifest:

```bash
kubectl apply -f k8s/vault-client.yaml
kubectl get serviceaccount -n demo
```

The supplied workload manifest is an example. Check the token projection audience and Vault address before using it.

## 4.8 Test the workload

```bash
kubectl get pods -n demo
kubectl logs -n demo deploy/vault-client
```

The test workload should authenticate using its Kubernetes service-account token and receive a Vault token with the `demo-readonly` policy. Confirm that it can read the permitted secret and cannot read a path outside the policy.

## 4.9 Test policy boundaries

Allowed example:

```bash
vault kv get secret/demo
```

A read-only policy should not permit writes. Test with a disposable lab token and a non-production path. A denied request is an expected result when the policy is working correctly.
