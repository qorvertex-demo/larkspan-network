# Egress inspection: the cluster and the agents may reach only the domains
# they need (package registries, GitHub, the payment provider).
resource "aws_networkfirewall_rule_group" "egress_domains" {
  name     = "larkspan-egress-domains"
  type     = "STATEFUL"
  capacity = 100
  rule_group {
    rules_source {
      rules_source_list {
        generated_rules_type = "ALLOWLIST"
        target_types         = ["TLS_SNI", "HTTP_HOST"]
        targets              = [".github.com", ".npmjs.org", ".maven.org", ".nuget.org", ".pypi.org", ".stripe.com", ".mongodb.net"]
      }
    }
  }
}

resource "aws_networkfirewall_firewall_policy" "egress" {
  name = "larkspan-egress"
  firewall_policy {
    stateless_default_actions          = ["aws:forward_to_sfe"]
    stateless_fragment_default_actions = ["aws:forward_to_sfe"]
    stateful_rule_group_reference {
      resource_arn = aws_networkfirewall_rule_group.egress_domains.arn
    }
  }
}

resource "aws_networkfirewall_firewall" "egress" {
  name                = "larkspan-egress"
  firewall_policy_arn = aws_networkfirewall_firewall_policy.egress.arn
  vpc_id              = module.vpc.vpc_id
  dynamic "subnet_mapping" {
    for_each = module.vpc.public_subnets
    content {
      subnet_id = subnet_mapping.value
    }
  }
}
