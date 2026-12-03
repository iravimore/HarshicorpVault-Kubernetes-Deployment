# Permit reading one KV v2 secret and listing its metadata.
path "secret/data/demo" {
  capabilities = ["read"]
}

path "secret/metadata/demo" {
  capabilities = ["list"]
}
