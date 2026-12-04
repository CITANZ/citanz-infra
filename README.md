# CITANZ infrastructure

Terraform infrastructure for the CITANZ AWS accounts. Directory names are lowercase; use `NONPROD` and `PROD` for account environment labels. An account may contain more specific environments such as `DEV` or `TEST`.

## Structure

```text
docs/              Architecture and operational documentation
bootstrap/
  accounts/
    citanz-nonprod/  State storage and deployment identity for NONPROD
    citanz-prod/     State storage and deployment identity for PROD
environments/
  nonprod/       Unified NONPROD Terraform root (network and website)
    iam/         Reserved for NONPROD IAM
    workloads/   Temporary source root during state migration
  prod/
    iam/         Shared workload IAM for PROD
    network/     PROD networking
    workloads/   PROD applications and their dedicated IAM roles
identity-center/ Optional centralized permission sets and assignments
modules/         Reusable modules when a clear need exists
```

Each Terraform root must have its own state. NONPROD is being consolidated into one root; follow the state migration runbook before applying it. A resource must be managed by exactly one root. `bootstrap/accounts/citanz-nonprod` manages the deployed bootstrap resources; the PROD configuration is prepared but not deployed.

## Getting started

Install Terraform (>= 1.10) and AWS CLI, then sign in through an authorized NONPROD IAM Identity Center profile. Verify the account before working with bootstrap:

```sh
export AWS_PROFILE=320013858432_AdministratorAccess
aws sso login --profile "$AWS_PROFILE"
aws sts get-caller-identity --profile "$AWS_PROFILE"
cd bootstrap/accounts/citanz-nonprod
terraform init
terraform plan
```

Confirm the account ID is `320013858432` and review every plan before applying. See the bootstrap guide before initializing a new account or migrating state. Terraform state and saved plans can contain sensitive data and must not be committed.

The manually triggered **Terraform** GitHub Actions workflow runs the approved NONPROD plan and apply flows through separate OIDC roles. See the GitHub Actions guide for current permissions and deployment safeguards.

## Documentation

- [Architecture and account boundaries](docs/architecture.md)
- [Bootstrap and Terraform state](docs/bootstrap.md)
- [GitHub Actions and AWS OIDC](docs/github-actions.md)
