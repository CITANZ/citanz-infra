# After the initial local apply, copy this file to backend.tf and migrate state.
terraform {
  backend "s3" {
    bucket              = "citanz-prod-bootstrap-tfstate-172346499757"
    key                 = "bootstrap/terraform.tfstate"
    region              = "ap-southeast-2"
    allowed_account_ids = ["172346499757"]
    encrypt             = true
    use_lockfile        = true
  }
}
