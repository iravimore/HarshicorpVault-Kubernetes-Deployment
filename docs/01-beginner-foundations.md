# 1. Beginner foundations: understand Vault before using it

This chapter considers you to be a beginner and makes no prior assumptions about your knowledge of Vault.

1.1 Problem addressed

Many applications require confidential details such as passwords, API keys and database login details. Should these be included in source code, image files or even Git then potentially any party with access to these could view them.

HashiCorp Vault is used to securely hold, manage and share confidential information – termed secrets.

For example:
An application may need to connect to a database and so requires a password.
Rather than holding this password in the application’s Git, it is held in Vault.
The application then logs into Vault.
Vault confirms who the application is and examines the relevant policy.
Should the application be authorised, it is then supplied with just those secret locations it is permitted to view.

1.2 Key terms

Word Definition
Secret Confidential information including, for example, a password or API key
Secret engine Used within Vault to either store or create secrets
KV Key/value secret engine
Policy Defines permissions for users or applications
Authentication technique The method by which Vault confirms someone’s identity
Token Transient authentication token that can be provided by Vault
Seal Vault is sealed and therefore unable to respond to typical requests for secrets
Unseal The process allowing Vault to gain access to its secured data
Raft A consensus protocol, used by Vault Integrated Storage, to ensure that information is consistently held across a cluster
Leader The current Raft node leading write operations
Active node The present Vault node responding to live requests
Standby node A Vault node which can either step in as, or relay, an active node depending upon configuration
Snapshot A static copy of Raft information

1.3 High Availability

High Availability describes how a service can continue to function in the event of an element within it ceasing to work.
Within this lab, there are three Vault servers which constitute a cluster. One acts as Active and the other two are Standby. Should the active server become non-operational, the remaining well-functioning nodes are able to vote and thereby select a fresh leader, assuming there is still a Raft quorum.


Quorum: A simple majority of the Raft voting nodes must be operational. As there are three Raft voting nodes, a minimum of two well-functioning nodes is required for the cluster to advance.

1.4 Integrated Raft storage

Storage is necessary for Vault. Integrated Storage employs the Raft consensus protocol and holds information on disk. Importantly, this disk is managed by Vault.
Advantages of this include:

There is no need for a dedicated Consul cluster for this lab.
Data is backed up between Vault nodes.
Nodes can enter a cluster and also access the backed-up data.
Raft snapshots can be taken and are suitable for both backup and disaster recovery purposes.

Each Vault node requires individual storage. Never direct more than one Vault node to the same data-write folder.

1.5 Comprehending the lab setup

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

Note that the Active/Standby designations are illustrative only. The true active node may alter following re-election.

1.6 Limitations of this lab

Should Minikube be hosted on a single EC2 virtual machine then all Kubernetes nodes remain reliant upon that EC2 machine. Were this to malfunction then potentially all Vault pods could also become inaccessible. Although this lab illustrates how a Vault cluster operates, it does not show how to safeguard against issues relating to an EC2 machine or even an availability zone malfunction.

For High Availability at an infrastructure level, ensure that failure domains reside on distinct hosts and/or zones. Furthermore, utilise robust storage and construct a fail-safe network and load balancer solution spanning these zones.

1.7 Self-assessment (beginner)
Confirm that you are able to:

State why information should not be added to Git.
Define the purpose of a Vault policy.
Explain why there are three Raft nodes.
Justify why a two thirds majority of Raft voting nodes is needed.
Describe why having three pods on one host does not amount to High Availability at an infrastructure level.
