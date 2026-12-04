output "github_oidc_provider_arn" {
  description = "ARN of the account's GitHub Actions OIDC provider."
  value       = module.foundation.github_oidc_provider_arn
}

output "github_terraform_nonprod_role_arns" {
  description = "OIDC roles for the protected NONPROD Terraform reusable workflows."
  value       = { for name, role in aws_iam_role.github_terraform : name => role.arn }
}
