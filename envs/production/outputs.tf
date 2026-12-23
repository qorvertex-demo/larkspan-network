# Read by platform and platform-infra through terraform_remote_state "network".
output "vpc_id" {
  description = "The production VPC."
  value       = module.vpc.vpc_id
}

output "private_subnets" {
  description = "Where the cluster's nodes, the agents and the caches run."
  value       = module.vpc.private_subnets
}

output "public_subnets" {
  description = "Where the edge tier's load balancer listens."
  value       = module.vpc.public_subnets
}

output "database_subnets" {
  description = "Where the managed databases run."
  value       = module.vpc.database_subnets
}

output "edge_security_group_id" {
  value = aws_security_group.edge.id
}

output "nodes_security_group_id" {
  value = aws_security_group.nodes.id
}

output "data_security_group_id" {
  value = aws_security_group.data.id
}

output "build_agents_security_group_id" {
  value = aws_security_group.build_agents.id
}

output "bastion_security_group_id" {
  value = aws_security_group.bastion.id
}

output "internal_zone_id" {
  value = aws_route53_zone.internal.zone_id
}

output "datacentre_cidr" {
  description = "The data centre's addresses, reached over the VPN."
  value       = local.datacentre_cidr
}
