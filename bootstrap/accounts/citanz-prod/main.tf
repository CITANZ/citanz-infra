locals {
  state_buckets = {
    bootstrap = "citanz-prod-bootstrap-tfstate-${var.aws_account_id}"
    infra     = "citanz-prod-infra-tfstate-${var.aws_account_id}"
  }
}

module "foundation" {
  source        = "../../../modules/bootstrap-foundation"
  state_buckets = local.state_buckets
}
