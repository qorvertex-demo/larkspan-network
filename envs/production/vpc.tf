# The production VPC. Every account's workloads attach to it through the
# transit gateway; nothing is reachable from the internet except the edge tier.
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "5.13.0"

  name = "larkspan-production"
  cidr = "10.40.0.0/16"

  azs              = ["us-west-2a", "us-west-2b", "us-west-2c"]
  private_subnets  = ["10.40.0.0/19", "10.40.32.0/19", "10.40.64.0/19"]
  public_subnets   = ["10.40.96.0/22", "10.40.100.0/22", "10.40.104.0/22"]
  database_subnets = ["10.40.112.0/24", "10.40.113.0/24", "10.40.114.0/24"]

  enable_nat_gateway = true
  single_nat_gateway = false
}

resource "aws_ec2_transit_gateway" "hub" {
  description                     = "larkspan hub: the VPC and the data centre VPN"
  default_route_table_association = "enable"
  default_route_table_propagation = "enable"
  tags = {
    Name = "larkspan-hub"
  }
}

resource "aws_ec2_transit_gateway_vpc_attachment" "production" {
  transit_gateway_id = aws_ec2_transit_gateway.hub.id
  vpc_id             = module.vpc.vpc_id
  subnet_ids         = module.vpc.private_subnets
}
