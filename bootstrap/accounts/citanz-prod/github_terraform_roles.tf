# PROD identities trust only the production GitHub Environment, main branch,
# and the specific reusable workflow corresponding to each role.
resource "aws_iam_role" "github_terraform" {
  for_each = local.terraform_workflows

  name = "citanz-infra-prod-${each.key}"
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

# State-only initial permissions. Infrastructure read and mutation permissions
# must be added for the resources approved for PROD before workflows can run.
resource "aws_iam_role_policy" "github_terraform_state" {
  for_each = aws_iam_role.github_terraform

  name = "terraform-${each.key}-state"
  role = each.value.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat([
      {
        Sid       = "ListProductionStatePrefix"
        Effect    = "Allow"
        Action    = "s3:ListBucket"
        Resource  = module.foundation.infra_bucket_arn
        Condition = { StringLike = { "s3:prefix" = ["prod/*"] } }
      },
      {
        Sid      = "ReadProductionState"
        Effect   = "Allow"
        Action   = "s3:GetObject"
        Resource = "${module.foundation.infra_bucket_arn}/${local.terraform_state_key}"
      },
      {
        Sid      = "ManageProductionStateLock"
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
        Resource = "${module.foundation.infra_bucket_arn}/${local.terraform_state_key}.tflock"
      }
      ], each.key == "apply" ? [{
        Sid      = "WriteProductionState"
        Effect   = "Allow"
        Action   = "s3:PutObject"
        Resource = "${module.foundation.infra_bucket_arn}/${local.terraform_state_key}"
    }] : [])
  })
}
