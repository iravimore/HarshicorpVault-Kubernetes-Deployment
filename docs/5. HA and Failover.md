# 5. High Availability and failover lab

## 5.1 Check Vault health

```bash
vault status
vault operator raft list-peers
kubectl get pods -n vault -o wide
```

`vault status` reports whether the contacted node is sealed and whether it is active or standby. `raft list-peers` reports Raft membership and peer state.

## 5.2 Understand quorum

For a three-voter Raft cluster:
- 3 healthy voters: quorum is available.
- 2 healthy voters: quorum is still available.
- 1 healthy voter: quorum is lost; the cluster cannot safely commit new writes.

Do not intentionally take down multiple nodes in a real environment to experiment.

## 5.3 Controlled lab failover

Only perform this exercise in a disposable lab and after confirming the cluster has three healthy peers.

1. Record the current active node.
2. Confirm all three pods and Raft peers are healthy.
3. Stop or delete only the active pod using a controlled lab procedure.
4. Watch the remaining nodes and inspect Vault health.
5. Confirm a new active node is elected.
6. Restore the original pod and confirm it rejoins.
7. Check that the cluster has returned to three healthy peers.

Example observation commands:

```bash
kubectl get pods -n vault -w
vault operator raft list-peers
vault status
```

Do not assume the StatefulSet pod ordinal `vault-0` is always the active node. Leadership is dynamic.

## 5.4 What success looks like

- A healthy majority remains.
- A new leader is elected.
- Vault becomes able to serve operations again.
- The restarted node rejoins the same Raft cluster.
- No second independent cluster is accidentally initialized.

Record actual observations, timestamps, and any downtime. Do not claim zero downtime unless you measured and proved it.
