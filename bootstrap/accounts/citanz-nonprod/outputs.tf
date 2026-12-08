output "github_oidc_provider_arn" {
  description = "ARN of the account's GitHub Actions OIDC provider."
  value       = module.foundation.github_oidc_provider_arn
}

output "github_terraform_nonprod_role_arns" {
  description = "OIDC roles for the protected NONPROD Terraform reusable workflows."
  value       = { for name, role in aws_iam_role.github_terraform : name => role.arn }
}

output "nonprod_hosted_zone_id" {
  description = "Route 53 hosted zone ID for NONPROD DNS records."
  value       = aws_route53_zone.nonprod.zone_id
}

output "nonprod_hosted_zone_name_servers" {
  description = "Name servers to delegate from the parent cita.org.nz DNS zone."
  value       = aws_route53_zone.nonprod.name_servers
}
