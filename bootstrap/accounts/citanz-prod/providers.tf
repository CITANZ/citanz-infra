provider "aws" {
  region              = "ap-southeast-2"
  allowed_account_ids = ["172346499757"]

  default_tags {
    tags = {
      AccountEnvironment = "PROD"
      ManagedBy          = "Terraform"
      Purpose            = "TerraformState"
    }
  }
}
