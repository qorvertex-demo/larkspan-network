# Names inside the estate. The data centre's own zone is forwarded to its DNS
# servers, so erp-app-01.dc.larkspan.internal resolves from the cluster.
resource "aws_route53_zone" "internal" {
  name = "larkspan.internal"
  vpc {
    vpc_id = module.vpc.vpc_id
  }
}

resource "aws_route53_resolver_endpoint" "outbound" {
  name               = "larkspan-to-datacentre"
  direction          = "OUTBOUND"
  security_group_ids = [aws_security_group.bastion.id]
  dynamic "ip_address" {
    for_each = module.vpc.private_subnets
    content {
      subnet_id = ip_address.value
    }
  }
}

resource "aws_route53_resolver_rule" "datacentre" {
  name                 = "dc-larkspan-internal"
  domain_name          = "dc.larkspan.internal"
  rule_type            = "FORWARD"
  resolver_endpoint_id = aws_route53_resolver_endpoint.outbound.id
  target_ip {
    ip = "10.10.0.2"
  }
  target_ip {
    ip = "10.10.0.3"
  }
}
