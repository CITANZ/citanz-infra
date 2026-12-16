provider "aws" {
  region              = "ap-southeast-2"
  allowed_account_ids = ["320013858432"]
}

# CloudFront viewer certificates and global-scope WAF resources use us-east-1.
provider "aws" {
  alias               = "edge"
  region              = "us-east-1"
  allowed_account_ids = ["320013858432"]
}
