terraform {
  backend "s3" {
    bucket              = "citanz-prod-infra-tfstate-172346499757"
    key                 = "prod/terraform.tfstate"
    region              = "ap-southeast-2"
    encrypt             = true
    use_lockfile        = true
    allowed_account_ids = ["172346499757"]
  }
}
