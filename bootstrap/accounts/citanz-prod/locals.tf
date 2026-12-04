locals {
  state_buckets = {
    bootstrap = "citanz-prod-bootstrap-tfstate-${var.aws_account_id}"
    infra     = "citanz-prod-infra-tfstate-${var.aws_account_id}"
  }
}
