resource "aws_iam_role_policy" "website_distribution_update" {
  name = "update-prod-website-distribution"
  role = aws_iam_role.github_terraform["apply"].name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "cloudfront:UpdateDistribution"
      Resource = "arn:aws:cloudfront::172346499757:distribution/E1K7LSJ8MJN3KD"
    }]
  })
}
