terraform {
  backend "s3" {
    bucket              = "citanz-nonprod-infra-tfstate-320013858432"
    key                 = "network/terraform.tfstate"
    region              = "ap-southeast-2"
    encrypt             = true
    use_lockfile        = true
    allowed_account_ids = ["320013858432"]
  }
}
