# GitHub Actions and AWS OIDC

The repository is `CITANZ/citanz-infra`. Its GitHub OIDC subject currently uses immutable owner and repository IDs. Each AWS account has its own OIDC provider and infra deployment role; each role must trust only the corresponding GitHub Environment and required audience.

| GitHub Environment | AWS account | Status |
| --- | --- | --- |
| `nonprod` | `320013858432` | OIDC provider and infra role deployed |
| `prod` | `172346499757` | Terraform configuration prepared, not deployed |

Both GitHub Environments were configured to allow deployments from `main`. At the last check, `main` was not protected and `prod` had no required reviewers. Protect the branch and configure appropriate production review before enabling deployment workflows. Recheck these settings before relying on them.

The NONPROD role `citanz-github-terraform-infra-nonprod` can access infra state and lock files and list S3 bucket names account-wide. Listing bucket names does not grant access to their contents. The role does not yet have workload management permissions; add narrowly scoped permissions as actual workloads are introduced. Bootstrap administration remains separate.

## Test NONPROD OIDC

The manually triggered workflow is [nonprod-list-s3.yml](../.github/workflows/nonprod-list-s3.yml). It requests an OIDC token, assumes the NONPROD role, checks the AWS identity and lists bucket names. Once the workflow has been committed and pushed to `main`, run **Actions → List NONPROD S3 buckets → Run workflow**. Select `main`, as required by the Environment branch policy.

The workflow successfully ran on `main` on 26 November 2026, confirming the GitHub-to-AWS trust and bucket-listing access end to end. It uses temporary credentials and requires no long-lived AWS access key in GitHub. Workflow logs show bucket names; consider who can read repository Actions logs.

## Shared Terraform workflow draft

The NONPROD Terraform configuration defines two additional roles in bootstrap: `citanz-infra-nonprod-plan` and `citanz-infra-nonprod-apply`. Both require the existing immutable repository/environment OIDC subject, the `main` ref, and their respective reusable workflow's `job_workflow_ref`. The original S3-list test role remains unchanged. The NONPROD roles are deployed by the bootstrap root using its S3 backend. Future bootstrap changes follow the approved deployment process.

`.github/workflows/terraform.yml` is shared by environments, currently permits only `nonprod`, is manually dispatched on `main` and selects one of two explicitly allowed roots: `network` or `citanz-dev-existing`. The plan reusable workflow logs only resource addresses and actions, because this public repository's logs must not contain raw Terraform plans or instance user data. An optional `TF_PLAN_ENCRYPTION_KEY` Actions secret enables encryption of the saved plan before uploading it as a one-day artifact. Artifacts and logs in a public repository are not private; keep the key secret, limit access, and never upload plaintext plans. Plan summaries intentionally omit attribute values; a reviewer must inspect the actual plan through an authorized private channel when needed.

Apply is disabled unless the repository variable `TERRAFORM_APPLY_ENABLED` is explicitly set to `true`. Do not enable it until main and the workflow files are protected, required deployment review is configured and verified, the OIDC claims are tested, the plan has been reviewed, and the corresponding resources have an unambiguous owner. The selected `nonprod` environment is used by both jobs, so its approval rules apply to both. Apply uses the encrypted plan from the same run, verifies that the CloudFormation stack has no remaining active resources except the temporary handoff marker, and accepts only import/no-op/read resource changes plus creation of the explicitly approved NONPROD secondary CIDR. The existing stack and its resources must not be removed without a reviewed retention and recovery plan. Terraform state contains sensitive information; apply has state-write access and plan can create/delete locks, so neither role is harmless.

**Scope:** the IAM policies currently allow EC2/Route 53 discovery, CloudFormation stack inventory and S3 state/lock access only for the two roots. The apply role also has `ec2:AssociateVpcCidrBlock` on the existing NONPROD shared VPC for the first CIDR test; it has no disassociation, subnet, EC2 instance or Route 53 mutation permissions. Design and review separate AWS permissions before enabling further changes. The new role trust policies assume a same-repository reusable workflow invoked from `main` emits `job_workflow_ref` ending in `@refs/heads/main`; the plan and apply role OIDC claims have been exercised successfully without logging tokens. Existing `nonprod` environment branch rules and main-branch protection must be checked before any enablement.

This is a main-only initial workflow, not a PR-to-main plan flow. The original website stack resources were retained and imported into the two Terraform roots on 2026-12-03; see the handoff record. Both NONPROD role paths were tested through GitHub Actions; the controlled secondary CIDR association was applied in run 47085462918. Apply remains disabled until the listed safeguards and ownership transfer are complete.

The legacy `citanz-github-terraform-infra-nonprod` role still trusts the same `nonprod` subject without the reusable-workflow condition and can write infrastructure state files. A job that can assume it can therefore bypass the intended plan/apply state separation even though it has no infrastructure API mutation permissions. After the new roles have been provisioned and tested, migrate the S3-list test to a separate restricted identity or remove the legacy state access, using a reviewed bootstrap change. Until then, the role separation is incomplete.
