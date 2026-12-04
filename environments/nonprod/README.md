# NONPROD infrastructure

This is the unified NONPROD Terraform root for the existing shared network and website. State is stored in the NONPROD infrastructure bucket at `network/terraform.tfstate`; the bootstrap root and state remain separate.

Network and website resources were consolidated on 2026-12-04 without recreating AWS resources. The retired website state object and its prior versions remain in S3 for recovery; it is no longer a deployment root. See [the migration record](../../docs/nonprod-unified-state-migration.md).

Use `terraform init` and `terraform plan` locally for review. Apply is only through the GitHub workflow, which currently permits only the specifically approved secondary CIDR operation and no-op/read plans. The EC2 user data is temporarily ignored; review bootstrap and application data before replacing the instance. State and plan files can contain sensitive information.
