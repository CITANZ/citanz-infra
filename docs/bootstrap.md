# Bootstrap and Terraform state

## Current state

| Account | Bootstrap bucket | Infra bucket | Status |
| --- | --- | --- | --- |
| NONPROD `320013858432` | `citanz-nonprod-bootstrap-tfstate-320013858432` | `citanz-nonprod-infra-tfstate-320013858432` | Created; bootstrap state migrated to S3 |
| PROD `172346499757` | `citanz-prod-bootstrap-tfstate-172346499757` | `citanz-prod-infra-tfstate-172346499757` | Configuration prepared; account state must be checked before deployment |

Each account root supplies `aws_account_id` through its checked-in `terraform.tfvars`; Terraform loads this file automatically. The provider and backend keep explicit account restrictions as independent safeguards. Backend configuration cannot use Terraform input variables, so update it separately if account details change. Account IDs are identifiers, not credentials.

The bootstrap state key is `bootstrap/terraform.tfstate`. Buckets are configured with versioning, public access blocks, SSE-S3 encryption and `prevent_destroy`. The lifecycle rule protects against ordinary Terraform destruction while present in configuration; use IAM controls and backups as well. Bucket names are globally unique.

## Working with existing NONPROD bootstrap

Use Terraform >= 1.10, AWS CLI, and an authorized IAM Identity Center profile. From the repository root:

```sh
export AWS_PROFILE=320013858432_AdministratorAccess
aws sso login --profile "$AWS_PROFILE"
aws sts get-caller-identity --profile "$AWS_PROFILE"
cd bootstrap/accounts/citanz-nonprod
terraform init
terraform plan
```

Confirm the caller account is `320013858432`. The provider and backend also check the account ID. Review a saved plan before applying; do not run concurrent applies. The backend configuration is already present: **do not repeat the first-run bootstrap**.

## First-time bootstrap for an account

These steps are relevant to PROD only once its deployment is authorized and reviewed. Configure and log in using a PROD SSO profile; verify account `172346499757`. Inspect existing buckets, IAM OIDC providers, and role names before creation; coordinate ownership or import rather than creating duplicates. Review the plan, including IAM trust and permissions, before applying. Creation may incur charges. The current user preference is local plan only; deployment requires a separately authorized execution method.

From `bootstrap/accounts/citanz-prod/`, initially there is no `backend.tf`, so Terraform uses local state:

```sh
terraform init
terraform plan -out=bootstrap.tfplan
terraform show bootstrap.tfplan
```

The first authorized apply creates both buckets and the configured OIDC identity resources. Keep local state and plan files protected and out of Git. Once successful, securely back up `terraform.tfstate` outside the repository and keep the existing `.terraform` directory for migration:

```sh
cp backend.tf.example backend.tf
terraform init -migrate-state
terraform state list
terraform plan
```

Confirm the migration prompt. Verify the state list, a no-change plan, and the `bootstrap/terraform.tfstate` object in the bootstrap bucket before disposing of unnecessary local state, plans and backups under the applicable retention policy. Commit `backend.tf` after migration. Do not use `-reconfigure` for migration; it does not copy state.

For each infra root, configure the account's infra bucket with its own key, enable `use_lockfile = true`, and check the account ID in both the S3 backend and AWS provider. Grant the deployment identity only required access to the state and lock files. Backend and provider use separate credential configuration; verify both target the intended account.
