provider "aws" {
  region              = "ap-southeast-2"
  allowed_account_ids = ["320013858432"]

  default_tags {
    tags = {
      AccountEnvironment = "NONPROD"
      ManagedBy          = "Terraform"
      Purpose            = "TerraformState"
    }
  }
}
