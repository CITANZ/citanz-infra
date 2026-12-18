# Feature: harden GitOps and workload IAM permissions

Status: proposed. No policies or permissions boundaries are deployed by this document.

## Purpose

Let environment Terraform create workload identities and EC2 resources while limiting privilege escalation and avoiding per-instance bootstrap changes. This is a follow-up to [infrastructure GitOps permissions](infra-gitops-permissions.md).

## Current baseline

- On 2026-12-18 the PROD apply role had the `read-ec2-network`, `manage-shared-vpc`, and `terraform-apply-state` inline policies and no attached managed policies. The VPC policy includes `ec2:DeleteVpc` for a matching VPC name tag; Terraform `prevent_destroy` is not an IAM denial.
- An automatically generated, **undeployed** PROD website permission draft contains broad EC2 writes and `ec2:RunInstances` on `*`, and allows IAM actions across unrelated resource types. Its original ACM and WAF resource ARNs also used the wrong region. Do not treat the generated draft as deployed or approved.
- The existing NONPROD QA create policy permits inline policy writes on the named QA role without a permissions boundary. Review the effective permissions and escalation paths in both accounts as part of this feature.
- The planned `citanz-prod-assets-db-storage` bucket has Terraform `prevent_destroy` and `force_destroy = false`; these are not universal API-level deletion protection. Keep the environment apply role from deleting the bucket and review separate governance controls.

## Design tasks

1. Separate plan and apply permissions for infrastructure discovery, state, network, compute and workload IAM. Scope resources, regions, supported services, and tags wherever each API supports it. Preserve working infrastructure operations and record deliberately broad read actions.
2. Restrict `ec2:RunInstances` across its applicable resources, including AMI, subnet, security groups and instance type. Define how newly created subnets are authorized without relying on unknown IDs, and test tag conditions and untagged resource behavior. Constrain network and EC2 write actions to the intended VPC and platform resources where supported.
3. Create a bootstrap-managed workload permissions boundary and require it for workload roles created by environment Terraform. Protect the boundary policy and its versions against modification or removal by GitOps. Evaluate resource-based policies and other IAM evaluation exceptions.
4. Limit workload role and instance profile administration to an agreed path or naming convention. Restrict managed policy attachment and inline policy management; deny access to GitOps roles, Identity Center, OIDC providers and other bootstrap identities. Establish a safe migration path for existing DEV/QA roles.
5. Limit `iam:PassRole` to approved workload role ARNs and the services that need them; for website instances use `ec2.amazonaws.com`. Do not rely on role resource tags alone to restrict PassRole.
6. Review PROD bucket protection, workload S3 object prefixes and SES identity permissions, alongside other existing permissions and their actual application requirements.

## Acceptance and rollout

- Document the action/resource matrix and verify it against AWS service authorization references. Use IAM Access Analyzer and IAM policy simulation as supporting checks, not as proof of end-to-end safety.
- In NONPROD, demonstrate allowed plan, creation and modification flows and denied attempts to pass privileged roles, modify GitOps/bootstrap roles, remove the boundary or exceed it, and access unrelated workloads. Test actual resource-creation APIs because simulation has limits.
- Verify existing DEV and QA workloads and remote state access continue to work; capture plans and recovery procedures. Review broad `Resource: "*"` statements individually.
- Apply the validated design separately to PROD with a reviewed bootstrap plan and PROD workflow approval. Do not make production workload or state changes as part of this feature without a reviewed plan.
