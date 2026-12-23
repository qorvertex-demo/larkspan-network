terraform {
  required_version = ">= 1.9"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.70"
    }
  }
  backend "s3" {
    bucket = "larkspan-terraform-state"
    key    = "network/production.tfstate"
    region = "us-west-2"
  }
}

# The organization's accounts come from the landing zone.
data "terraform_remote_state" "landing_zone" {
  backend = "s3"
  config = {
    bucket = "larkspan-terraform-state"
    key    = "landing-zone/organization.tfstate"
    region = "us-west-2"
  }
}

provider "aws" {
  region = "us-west-2"
  assume_role {
    role_arn = "arn:aws:iam::${data.terraform_remote_state.landing_zone.outputs.network_account_id}:role/OrganizationAccountAccessRole"
  }
}
