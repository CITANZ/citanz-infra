# NONPROD infrastructure

This Terraform root combines the existing shared network and website configuration. It retains the original network backend key `network/terraform.tfstate`; the bootstrap state is separate.

The website resources are still managed by `workloads/citanz-dev-existing` until the two-stage migration in [the migration runbook](../../docs/nonprod-unified-state-migration.md) is completed. The destination import plan is for review only until the source state has been safely released. Never apply the destination while another state still manages those resources. The legacy source directory is temporary and will be removed in a follow-up change after successful migration.

Run `terraform init` and `terraform plan` locally for review. Apply only via the protected GitHub workflow. Plans and state may contain sensitive information.
