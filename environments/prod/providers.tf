provider "aws" {
  region              = "ap-southeast-2"
  allowed_account_ids = ["172346499757"]
}

provider "aws" {
  alias               = "edge"
  region              = "us-east-1"
  allowed_account_ids = ["172346499757"]
}
