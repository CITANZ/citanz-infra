locals {
  state_buckets = {
    bootstrap = "citanz-prod-bootstrap-tfstate-${var.aws_account_id}"
    infra     = "citanz-prod-infra-tfstate-${var.aws_account_id}"
  }

  # The PROD environment root will use this single state key; workspaces are
  # not included in these initial permissions.
  terraform_state_key    = "prod/terraform.tfstate"
  terraform_role_subject = "repo:CITANZ@38709317/citanz-infra@1471583259:environment:prod"
  terraform_workflows = {
    plan  = "CITANZ/citanz-infra/.github/workflows/terraform-plan.yml@refs/heads/main"
    apply = "CITANZ/citanz-infra/.github/workflows/terraform-apply.yml@refs/heads/main"
  }
}
