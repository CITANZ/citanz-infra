# The GitHub repository uses immutable owner and repository IDs in its subject.
resource "aws_iam_role" "github_infra_nonprod" {
  name = "citanz-github-terraform-infra-nonprod"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Federated = module.foundation.github_oidc_provider_arn }
      Action    = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          "token.actions.githubusercontent.com:sub" = "repo:CITANZ@38709317/citanz-infra@1471583259:environment:nonprod"
        }
      }
    }]
  })
  tags = { Purpose = "GitHubActionsInfra" }
}

# Add specific infrastructure permissions when workloads are defined.
resource "aws_iam_role_policy" "github_infra_state" {
  name = "terraform-infra-state"
  role = aws_iam_role.github_infra_nonprod.id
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

# Listing buckets is account-wide and does not grant access to bucket contents.
resource "aws_iam_role_policy" "github_list_buckets" {
  name = "list-s3-buckets"
  role = aws_iam_role.github_infra_nonprod.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "s3:ListAllMyBuckets"
      Resource = "*"
    }]
  })
}

output "github_infra_nonprod_role_arn" {
  description = "GitHub Actions role for NONPROD infrastructure."
  value       = aws_iam_role.github_infra_nonprod.arn
}
