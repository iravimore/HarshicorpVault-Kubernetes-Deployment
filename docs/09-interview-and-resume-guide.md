# 9. Interview and resume guide

## 9.1 Explain the project in simple language

"I built a learning lab for HashiCorp Vault High Availability using Kubernetes and Integrated Raft storage. The design uses three Vault server instances, TLS, persistent storage, Kubernetes authentication, a read-only application policy, and Raft snapshot backup procedures. I also documented Nginx and GitHub Actions OIDC integration patterns, along with failover, troubleshooting, and recovery exercises."

Be accurate about what you personally deployed and tested. Do not describe a documented integration as a completed production integration.

## 9.2 Questions you should be able to answer

1. What problem does Vault solve?
2. What is the difference between authentication and authorization?
3. What is a Vault policy?
4. Why does KV v2 use `data` and `metadata` API paths?
5. What is Integrated Raft storage?
6. What is a Raft quorum?
7. Why can a three-node cluster tolerate one voting node failure?
8. What happens if two of three voting nodes fail?
9. What is the difference between a Vault standby and a Kubernetes pod replica?
10. Why does every Vault node need persistent storage?
11. Why is TLS required?
12. What is Kubernetes TokenReview?
13. Why should GitHub Actions use OIDC instead of a long-lived static token?
14. What is a Raft snapshot?
15. Why must restore procedures be tested?

## 9.3 Resume project entry

**Vault High Availability on Kubernetes | HashiCorp Vault, Integrated Raft, Kubernetes, TLS, Nginx, AWS S3**

Designed and documented a three-node Vault HA learning environment using Integrated Raft storage, persistent volumes, TLS, Kubernetes authentication, least-privilege policies, and snapshot backup/recovery procedures. Added operational runbooks for cluster health, failover, troubleshooting, and optional GitHub Actions OIDC integration.

Edit this description to match the work you actually completed and validated.
