terraform {
  backend "s3" {
    bucket       = "acip-tfstate-438281141719-ap-south-2"
    key          = "acip/dev/terraform.tfstate"
    region       = "ap-south-2"
    encrypt      = true
    use_lockfile = true
  }
}
