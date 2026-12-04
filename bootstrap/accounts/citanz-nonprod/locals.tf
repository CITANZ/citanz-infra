locals {
  state_buckets = {
    bootstrap = "citanz-nonprod-bootstrap-tfstate-${var.aws_account_id}"
    infra     = "citanz-nonprod-infra-tfstate-${var.aws_account_id}"
  }
}

locals {
  terraform_role_subject = "repo:CITANZ@38709317/citanz-infra@1471583259:environment:nonprod"
  terraform_state_keys   = ["network/terraform.tfstate"]
  terraform_workflows = {
    plan  = "CITANZ/citanz-infra/.github/workflows/terraform-plan.yml@refs/heads/main"
    apply = "CITANZ/citanz-infra/.github/workflows/terraform-apply.yml@refs/heads/main"
  }
}
