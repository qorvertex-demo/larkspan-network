# VPC flow logs, kept for the security team in a bucket of their own.
module "flow_log_bucket" {
  source      = "git::https://github.com/qorvertex-demo/larkspan-terraform-modules.git//modules/s3-bucket?ref=v2.0.0"
  name        = "larkspan-production-flow-logs"
  versioning  = false
  environment = "production"
  team        = "cloud"
}

resource "aws_flow_log" "production" {
  vpc_id               = module.vpc.vpc_id
  traffic_type         = "ALL"
  log_destination_type = "s3"
  log_destination      = module.flow_log_bucket.bucket_arn
}
