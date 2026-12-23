# The Sacramento data centre, where the 2014 ERP still runs (erp-ops' Ansible
# inventories name its hosts). Reached over a site-to-site VPN on the transit
# gateway; reporting reads the ERP database across it.
locals {
  datacentre_cidr = "10.10.0.0/16"
}

resource "aws_customer_gateway" "sacramento" {
  bgp_asn    = 65010
  ip_address = "198.51.100.10"
  type       = "ipsec.1"
  tags = {
    Name = "larkspan-sacramento-dc"
  }
}

resource "aws_vpn_connection" "sacramento" {
  customer_gateway_id = aws_customer_gateway.sacramento.id
  transit_gateway_id  = aws_ec2_transit_gateway.hub.id
  type                = "ipsec.1"
  static_routes_only  = true
}

resource "aws_ec2_transit_gateway_route" "datacentre" {
  destination_cidr_block         = local.datacentre_cidr
  transit_gateway_attachment_id  = aws_vpn_connection.sacramento.transit_gateway_attachment_id
  transit_gateway_route_table_id = aws_ec2_transit_gateway.hub.association_default_route_table_id
}

resource "aws_route" "to_datacentre" {
  count                  = 3
  route_table_id         = module.vpc.private_route_table_ids[count.index]
  destination_cidr_block = local.datacentre_cidr
  transit_gateway_id     = aws_ec2_transit_gateway.hub.id
}
