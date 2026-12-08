provider "aws" {
  region = var.aws_region
  default_tags {
    tags = {
      Project     = "ACIP"
      Environment = var.environment
      Owner       = "portfolio"
      CostCenter  = "learning"
      ManagedBy   = "Terraform"
    }
  }
}

data "aws_caller_identity" "current" {}

output "account_id" {
  value = data.aws_caller_identity.current.account_id
}

module "frontend" {
  source      = "../../modules/frontend"
  name_prefix = "acip"
  account_id  = data.aws_caller_identity.current.account_id
  region      = var.aws_region
}

output "frontend_url" {
  value = "https://${module.frontend.distribution_domain}"
}

output "frontend_bucket" {
  value = module.frontend.bucket_name
}

output "frontend_distribution_id" {
  value = module.frontend.distribution_id
}
