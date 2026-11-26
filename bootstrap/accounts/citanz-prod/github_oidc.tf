output "github_oidc_provider_arn" {
  description = "ARN of the account's GitHub Actions OIDC provider."
  value       = module.foundation.github_oidc_provider_arn
}
