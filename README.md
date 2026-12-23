> **Part of the [QorVertex live demo](https://qorvertex.com).** A small sample application that shows one part of Larkspan Outfitters, a fictional retailer whose repositories span two generations of technology, coupled through shared databases, message queues and API contracts. It is intentionally minimal and not production code.

# network

> **Larkspan Outfitters is a fictional company.** This repository is sample code
> written for the QorVertex demo; the business, its people and its data are invented.

Larkspan's network, owned by the network engineers and applied in the network
account (from `landing-zone`'s state). Nothing here knows about any application.

| file | what |
|---|---|
| `vpc.tf` | the production VPC (three AZs: private, public, database subnets) and the transit gateway |
| `datacentre.tf` | the site-to-site VPN to the Sacramento data centre (`10.10.0.0/16`), where the ERP still runs |
| `firewall.tf` | Network Firewall: what the cluster and the agents may reach on the internet |
| `security-groups.tf` | one group per tier: edge (nginx), cluster nodes, data stores, build agents, bastion |
| `dns.tf` | the `larkspan.internal` zone, and forwarding of `dc.larkspan.internal` to the data centre |

Its state is `network/production.tfstate`; `platform` and `platform-infra` read
its outputs through `terraform_remote_state "network"`.

## Not applied

`terraform validate` passes (`scripts/validate.sh`); nothing has ever been
applied. Addresses are from the documentation ranges, and 111111111111 is a
placeholder account id.

## License

MIT
