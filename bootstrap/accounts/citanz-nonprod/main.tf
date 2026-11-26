locals {
  state_buckets = {
    bootstrap = "citanz-nonprod-bootstrap-tfstate-${var.aws_account_id}"
    infra     = "citanz-nonprod-infra-tfstate-${var.aws_account_id}"
  }
}

module "foundation" {
  source        = "../../../modules/bootstrap-foundation"
  state_buckets = local.state_buckets
}
