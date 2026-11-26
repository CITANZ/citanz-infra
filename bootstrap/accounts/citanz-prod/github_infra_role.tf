# The GitHub repository uses immutable owner and repository IDs in its subject.
resource "aws_iam_role" "github_infra_prod" {
  name = "citanz-github-terraform-infra-prod"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Federated = module.foundation.github_oidc_provider_arn }
      Action    = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          "token.actions.githubusercontent.com:sub" = "repo:CITANZ@38709317/citanz-infra@1471583259:environment:prod"
        }
      }
    }]
  })
  tags = { Purpose = "GitHubActionsInfra" }
}

# Initially only backend access is granted. Add specific infrastructure
# permissions when the first workload and its Terraform plan are defined.
resource "aws_iam_role_policy" "github_infra_state" {
  name = "terraform-infra-state"
  role = aws_iam_role.github_infra_prod.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:ListBucket"]
        Resource = module.foundation.infra_bucket_arn
      },
      {
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject"]
        Resource = "${module.foundation.infra_bucket_arn}/*.tfstate"
      },
      {
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
        Resource = "${module.foundation.infra_bucket_arn}/*.tfstate.tflock"
      }
    ]
  })
}

output "github_infra_prod_role_arn" {
  description = "GitHub Actions role for PROD infrastructure."
  value       = aws_iam_role.github_infra_prod.arn
}
