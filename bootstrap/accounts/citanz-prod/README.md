# PROD bootstrap

This Terraform root is deployed in AWS account `172346499757`; bootstrap state is stored in `citanz-prod-bootstrap-tfstate-172346499757` at `bootstrap/terraform.tfstate`.

On 2026-12-16, a read-only check of account `172346499757` found no `citanz-prod-` buckets, no IAM OIDC providers and no roles named `citanz-infra-prod-plan` or `citanz-infra-prod-apply`. A local plan proposed 13 additions, no changes and no deletions. This account check does not prove globally unique S3 bucket names are available; repeat checks and plan immediately before deployment.

It prepares two state buckets, the account's GitHub OIDC provider, and separate `citanz-infra-prod-plan` / `citanz-infra-prod-apply` roles. Trust is restricted to the `prod` GitHub Environment, `main`, and each role's reusable workflow. The roles initially grant only access to the PROD infra state key `prod/terraform.tfstate` and its S3 lockfile; apply can write state but neither role can modify workload infrastructure. Terraform workspaces and additional state keys are not covered.

The shared GitHub Terraform workflow supports PROD with the `prod` environment. The PROD root starts empty, and the workflow rejects PROD resource changes until separately enabled. The PROD plan role was verified by GitHub Actions run 49768549681; the apply role still needs a workflow test before relying on it.

See [bootstrap operations](../../../docs/bootstrap.md) and [GitHub Actions and OIDC](../../../docs/github-actions.md) before first deployment.
