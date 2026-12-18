# Feature: infrastructure GitOps permissions

Status: first-stage code organization; the permission model and workflow changes below remain proposals.

## Goal

Let the NONPROD and PROD Terraform workflows manage the resources declared in their respective environment roots without adding a bootstrap exception for each instance or test. Keep bootstrap, account controls, and GitOps role administration separate from routine environment changes.

## First stage: organize existing permissions

In NONPROD, keep the existing plan and apply roles, trust policies, Terraform resource addresses, and IAM policy documents. Group their definitions by purpose: `github_terraform_roles.tf` contains OIDC roles, `gitops_read.tf` contains the shared discovery and state permissions as well as existing read policies, `gitops_infra.tf` contains existing infrastructure and legacy teardown policies, and `gitops_qa_permissions.tf` contains the existing mixed QA creation policy. The latter stays intact because splitting its IAM and infrastructure statements into separate policies would change deployed IAM resources. Names such as `edge_test` and old resource IDs remain temporarily to avoid state or permission changes.

This stage does not expand privileges, create a permissions boundary, modify either workflow or remove the old edge test. The bootstrap plan must show no changes before this reorganization is considered verified.

## Target design

Detailed EC2 and workload IAM guardrails are tracked separately in [workload IAM hardening](workload-iam-hardening.md).

- Retain distinct plan and apply roles per account and restrict their OIDC trust to the appropriate GitHub environment and reusable workflow. Keep PROD environment approval.
- Organize managed policies around state access, infrastructure discovery, infrastructure lifecycle, and workload IAM. Allow the infrastructure lifecycle actions needed for supported services, scoped to the account, region, hosted zones, or resources where the service permits it; global services need explicit treatment.
- Create a workload permissions boundary in bootstrap. Allow environment Terraform to create workload roles and policies only with the prescribed boundary and controlled naming/path, constrain `iam:PassRole` to approved roles and services, and protect the boundary, GitOps roles, bootstrap state and OIDC configuration from modification by the environment apply role. Evaluate resource-based policy and service-specific edge cases as well as policy escalation paths.
- Replace the existing hard-coded resource-address allowlist in the apply workflow with general checks appropriate to reviewed plans. Review the plan/apply artifact, branch and environment controls, destructive changes, and policy checks before changing that guard.
- Remove obsolete one-off grants only after their replacements have been tested and any resources still depending on them have been migrated or removed.

## Rollout and acceptance

1. Reorganize NONPROD configuration without any remote change and verify a no-change bootstrap plan.
2. Design and review the policies and boundary; verify IAM policy evaluation, role escalation paths and least-privilege tradeoffs. Prepare a concrete bootstrap plan before applying.
3. Test NONPROD plan, infrastructure create/update/delete, and workload role creation with both permitted and denied cases. Confirm bootstrap and GitOps roles remain protected and that state locking works.
4. Test the revised workflow and cleanup of the old edge test independently, with reviewed plans. Confirm existing DEV and QA resources are unaffected.
5. Adapt the verified design to PROD, with a separate account-specific plan and PROD environment approval.

Terraform files are not an AWS authorization boundary: any principal using a role can call APIs within its permissions, regardless of which local file or tool initiated the call. This workflow uses manually triggered GitHub Actions; continuous reconciliation is not yet implemented.
