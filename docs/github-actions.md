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

A successful workflow run is needed to confirm the GitHub-to-AWS trust end to end. The workflow has not yet been verified by a GitHub Actions run. It uses temporary credentials and requires no long-lived AWS access key in GitHub. Workflow logs show bucket names; consider who can read repository Actions logs.
