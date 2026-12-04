# GitHub Actions and AWS OIDC

The repository is `CITANZ/citanz-infra`. Its GitHub OIDC subject currently uses immutable owner and repository IDs. Each AWS account has its own OIDC provider and infra deployment role; each role must trust only the corresponding GitHub Environment and required audience.

| GitHub Environment | AWS account | Status |
| --- | --- | --- |
| `nonprod` | `320013858432` | OIDC provider and infra role deployed |
| `prod` | `172346499757` | Terraform configuration prepared, not deployed |

Both GitHub Environments were configured to allow deployments from `main`. Production deployment remains disabled and its environment approval requirements must be configured before use.

The former S3-list test role and workflow have been removed. The GitHub OIDC provider remains shared by the dedicated plan and apply roles. PROD bootstrap is not deployed and its deployment roles will be designed before first use.

## Shared Terraform workflow

The NONPROD Terraform configuration defines two additional roles in bootstrap: `citanz-infra-nonprod-plan` and `citanz-infra-nonprod-apply`. Both require the existing immutable repository/environment OIDC subject, the `main` ref, and their respective reusable workflow's `job_workflow_ref`. The former S3-list test role has been removed. The NONPROD roles are deployed by the bootstrap root using its S3 backend. Future bootstrap changes follow the approved deployment process.

`.github/workflows/terraform.yml` is shared by environments, currently permits only `nonprod`, is manually dispatched on `main` and selects one of two explicitly allowed roots: `nonprod` or the temporary migration source `citanz-dev-existing`. The plan reusable workflow logs only resource addresses and actions, because this public repository's logs must not contain raw Terraform plans or instance user data. An optional `TF_PLAN_ENCRYPTION_KEY` Actions secret enables encryption of the saved plan before uploading it as a one-day artifact. Artifacts and logs in a public repository are not private; keep the key secret, limit access, and never upload plaintext plans. Plan summaries intentionally omit attribute values; a reviewer must inspect the actual plan through an authorized private channel when needed.

Apply is disabled unless the repository variable `TERRAFORM_APPLY_ENABLED` is explicitly set to `true`. Do not enable it until main and the workflow files are protected, required deployment review is configured and verified, the OIDC claims are tested, the plan has been reviewed, and the corresponding resources have an unambiguous owner. The selected `nonprod` environment is used by both jobs, so its approval rules apply to both. Apply uses the encrypted plan from the same run, verifies that the CloudFormation stack has no remaining active resources except the temporary handoff marker, and accepts only no-op/read, the four specified source forget actions, the four specified website imports and the previously approved NONPROD secondary CIDR creation. The existing stack and its resources must not be removed without a reviewed retention and recovery plan. Terraform state contains sensitive information; apply has state-write access and plan can create/delete locks, so neither role is harmless.

**Scope:** the IAM policies currently allow EC2/Route 53 discovery, CloudFormation stack inventory and S3 state/lock access only for the two roots. The apply role also has `ec2:AssociateVpcCidrBlock` on the existing NONPROD shared VPC for the first CIDR test; it has no disassociation, subnet, EC2 instance or Route 53 mutation permissions. Design and review separate AWS permissions before enabling further changes. The new role trust policies assume a same-repository reusable workflow invoked from `main` emits `job_workflow_ref` ending in `@refs/heads/main`; the plan and apply role OIDC claims have been exercised successfully without logging tokens. Existing `nonprod` environment branch rules and main-branch protection must be checked before any enablement.

This is a main-only initial workflow, not a PR-to-main plan flow. The original website stack resources were retained and imported into two Terraform roots on 2026-12-03; their planned consolidation is described in the unified state migration runbook. Both NONPROD role paths were tested through GitHub Actions; the controlled secondary CIDR association was applied in run 47085462918. Apply remains disabled until the listed safeguards and ownership transfer are complete.


## Code review

`.github/CODEOWNERS` assigns `@hsqlu` to `.github/`, `bootstrap/` and `modules/bootstrap-foundation/`. Main branch protection requires a pull request and code owner approval for these paths, with stale approvals dismissed and administrators included. Changes outside those paths also require a pull request with at least one approval. The owner cannot approve their own pull request; a different eligible owner or a separately reviewed protection change is needed for changes authored by `@hsqlu`. Verify the live GitHub protection settings if access or organization policies change.
