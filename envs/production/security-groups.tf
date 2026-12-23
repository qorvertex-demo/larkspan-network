# One security group per tier. The platform and platform-infra attach these;
# none of them declares a group of its own.

# nginx on the edge tier: HTTPS from the internet through the NLB.
resource "aws_security_group" "edge" {
  name   = "larkspan-edge"
  vpc_id = module.vpc.vpc_id
  ingress {
    description = "HTTPS from the internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# The EKS nodes: HTTP from nginx only.
resource "aws_security_group" "nodes" {
  name   = "larkspan-cluster-nodes"
  vpc_id = module.vpc.vpc_id
  ingress {
    description     = "The ingress controller, from nginx"
    from_port       = 30080
    to_port         = 30443
    protocol        = "tcp"
    security_groups = [aws_security_group.edge.id]
  }
}

# The managed data stores: PostgreSQL and Redis from the cluster's nodes.
resource "aws_security_group" "data" {
  name   = "larkspan-data"
  vpc_id = module.vpc.vpc_id
  ingress {
    description     = "PostgreSQL and Redis from the cluster's nodes"
    from_port       = 5432
    to_port         = 6379
    protocol        = "tcp"
    security_groups = [aws_security_group.nodes.id]
  }
}

# The build agents: no inbound at all (they poll Azure DevOps and Jenkins).
resource "aws_security_group" "build_agents" {
  name   = "larkspan-build-agents"
  vpc_id = module.vpc.vpc_id
  egress {
    description = "WinRM and SSH to the data centre servers, for the deployments Ansible runs"
    from_port   = 22
    to_port     = 5986
    protocol    = "tcp"
    cidr_blocks = [local.datacentre_cidr]
  }
}

# The bastion: SSH from the office.
resource "aws_security_group" "bastion" {
  name   = "larkspan-bastion"
  vpc_id = module.vpc.vpc_id
  ingress {
    description = "SSH from the Sacramento office"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["203.0.113.0/24"]
  }
}
