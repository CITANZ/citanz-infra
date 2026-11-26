output "infra_bucket_arn" {
  value = aws_s3_bucket.state["infra"].arn
}

output "github_oidc_provider_arn" {
  value = aws_iam_openid_connect_provider.github.arn
}
