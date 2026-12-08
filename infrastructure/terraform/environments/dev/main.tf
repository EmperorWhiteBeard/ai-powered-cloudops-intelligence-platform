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
