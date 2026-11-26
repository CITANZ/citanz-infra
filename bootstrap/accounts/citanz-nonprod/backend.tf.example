# After the initial local apply, copy this file to backend.tf and migrate state.
terraform {
  backend "s3" {
    bucket              = "citanz-nonprod-bootstrap-tfstate-320013858432"
    key                 = "bootstrap/terraform.tfstate"
    region              = "ap-southeast-2"
    allowed_account_ids = ["320013858432"]
    encrypt             = true
    use_lockfile        = true
  }
}
