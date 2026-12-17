resource "aws_iam_role" "github_terraform" {
  for_each = local.terraform_workflows

  name = "citanz-infra-nonprod-${each.key}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Federated = module.foundation.github_oidc_provider_arn }
      Action    = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud"              = "sts.amazonaws.com"
          "token.actions.githubusercontent.com:sub"              = local.terraform_role_subject
          "token.actions.githubusercontent.com:ref"              = "refs/heads/main"
          "token.actions.githubusercontent.com:job_workflow_ref" = each.value
        }
      }
    }]
  })
  tags = { Purpose = "Terraform${title(each.key)}" }
}
