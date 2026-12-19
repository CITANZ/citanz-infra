# Initial website deployment permissions. Review and tighten under
# docs/features/workload-iam-hardening.md after the first deployment.
resource "aws_iam_policy" "website_read" {
  name   = "citanz-infra-prod-website-read"
  policy = file("${path.module}/gitops-prod-read.json")
}

resource "aws_iam_role_policy_attachment" "website_read" {
  for_each   = aws_iam_role.github_terraform
  role       = each.value.name
  policy_arn = aws_iam_policy.website_read.arn
}

resource "aws_iam_policy" "website_apply" {
  for_each = toset(["1", "2"])
  name     = "citanz-infra-prod-website-apply-${each.key}"
  policy   = file("${path.module}/gitops-prod-apply-${each.key}.json")
}

resource "aws_iam_role_policy_attachment" "website_apply" {
  for_each   = aws_iam_policy.website_apply
  role       = aws_iam_role.github_terraform["apply"].name
  policy_arn = each.value.arn
}

resource "aws_iam_role_policy" "protect_website_bucket" {
  name = "protect-prod-website-bucket"
  role = aws_iam_role.github_terraform["apply"].name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Deny"
      Action = "s3:DeleteBucket"
      Resource = [
        "arn:aws:s3:::citanz-prod-assets-db-storage",
        "arn:aws:s3:::citanz-prod-website-storage"
      ]
    }]
  })
}

# One-time replacement of the current PROD instance. Remove after replacement.
resource "aws_iam_role_policy" "replace_website_instance" {
  name = "replace-prod-website-instance"
  role = aws_iam_role.github_terraform["apply"].name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "ec2:DisassociateAddress"
      Resource = "*"
      Condition = {
        StringEquals = { "aws:RequestedRegion" = "ap-southeast-2" }
      }
    }]
  })
}
