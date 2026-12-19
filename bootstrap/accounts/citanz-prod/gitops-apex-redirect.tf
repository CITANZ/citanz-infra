locals {
  website_redirect_function_arn = "arn:aws:cloudfront::172346499757:function/citanz-prod-apex-to-www"
}

resource "aws_iam_role_policy" "website_redirect_read" {
  for_each = aws_iam_role.github_terraform
  name     = "read-prod-website-redirect"
  role     = each.value.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["cloudfront:DescribeFunction", "cloudfront:GetFunction"]
      Resource = local.website_redirect_function_arn
    }]
  })
}

resource "aws_iam_role_policy" "website_redirect_apply" {
  name = "manage-prod-website-redirect"
  role = aws_iam_role.github_terraform["apply"].name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "cloudfront:CreateFunction"
        Resource = "*"
      },
      {
        Effect   = "Allow"
        Action   = ["cloudfront:UpdateFunction", "cloudfront:PublishFunction"]
        Resource = local.website_redirect_function_arn
      }
    ]
  })
}
