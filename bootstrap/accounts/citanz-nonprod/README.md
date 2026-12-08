# NONPROD bootstrap

This Terraform root manages bootstrap resources in AWS account `320013858432`. Bootstrap is deployed and its state is stored in S3.

It also manages the public `nonprod.cita.org.nz` hosted zone as an account-level DNS foundation. Once the zone is created, use the `nonprod_hosted_zone_name_servers` output to add an NS delegation for `nonprod.cita.org.nz` in the authoritative `cita.org.nz` parent zone. Creating the hosted zone alone does not establish delegation. Workload DNS records can be managed independently in the environment root using the hosted zone ID.

See [bootstrap operations](../../../docs/bootstrap.md) and [GitHub Actions and OIDC](../../../docs/github-actions.md) before making changes.
