# 1. Beginner foundations: understand Vault before using it

This chapter assumes you are completely new to Vault.

## 1.1 What problem does Vault solve?

Applications often need passwords, API keys, database credentials, certificates, and other sensitive values. If these values are placed directly in source code, container images, or Git repositories, anyone with access to those locations may be able to read them.

HashiCorp Vault is a system for securely storing, controlling access to, and distributing sensitive information called **secrets**.

Example:
- An application needs a database password.
- The password is stored in Vault, not in the application's Git repository.
- The application authenticates to Vault.
- Vault checks the application's identity and policy.
- If allowed, Vault returns only the secret paths the application is permitted to read.

## 1.2 Important words

| Word | Simple meaning |
|---|---|
| Secret | Sensitive information such as a password or API key |
| Secret engine | A Vault feature that stores or generates secrets |
| KV | Key/value secret engine |
| Policy | Rules that say what a user or application can do |
| Authentication method | How Vault verifies who is connecting |
| Token | A temporary credential issued by Vault |
| Seal | Vault's locked state; it cannot serve normal secret requests |
| Unseal | The process that makes Vault able to access its protected data |
| Raft | A consensus protocol used by Vault Integrated Storage to keep cluster data consistent |
| Leader | The Raft node currently coordinating writes |
| Active node | The Vault node currently serving active requests |
| Standby node | A Vault node ready to take over or forward requests, depending on configuration |
| Snapshot | A point-in-time backup of Raft data |

## 1.3 What does High Availability mean?

High Availability (HA) means designing a service so it can continue operating when one component fails.

In this lab, three Vault servers form one cluster:
- One node is Active.
- Two nodes are Standby.
- If the active node becomes unavailable, the remaining healthy nodes can elect a new leader, provided a Raft quorum remains.

**Quorum:** A majority of the voting Raft nodes must be available. With three voting nodes, at least two must be healthy for the cluster to make progress.

## 1.4 What is Integrated Raft storage?

Vault needs a place to persist its data. Integrated Storage uses the Raft consensus protocol and stores data on disk managed by Vault itself.

Why it is useful:
- No separate Consul cluster is required for this lab.
- Vault nodes replicate data.
- A node can join the cluster and receive replicated data.
- Raft snapshots can be used for backup and recovery.

Each Vault node needs its own persistent storage. Do not point multiple Vault nodes at the same writable data directory.

## 1.5 Understand the lab architecture

```text
                 Applications / Operators
                           |
                    HTTPS (TLS)
                           |
                  Nginx / Load Balancer
                           |
              Kubernetes Vault API Service
                 /          |          \
             vault-0      vault-1      vault-2
             Active       Standby      Standby
                 \          |          /
                  Integrated Raft
                 replicated cluster data
```

The Active/Standby labels are examples. The actual active node can change after an election.

## 1.6 What this lab does not prove

If Minikube runs on one EC2 virtual machine, all Kubernetes nodes still depend on that EC2 host. If the host fails, all Vault pods may become unavailable. This lab demonstrates Vault cluster behavior, not protection against an EC2 host or availability-zone outage.

For infrastructure-level HA, place failure domains on separate hosts or zones, use resilient storage, and design networking and load balancing across those zones.

## 1.7 Beginner checkpoint

Before moving on, make sure you can explain:
1. Why secrets should not be committed to Git.
2. What a Vault policy does.
3. Why three Raft nodes are used.
4. Why two out of three voting nodes form a quorum.
5. Why three pods on one host are not infrastructure-level HA.
