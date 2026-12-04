# NONPROD IAM and DNS CloudFormation handoff

Status: preparation only. Neither stack has been modified or released and no Terraform imports have been applied. Do not execute the draft import while CloudFormation still owns these resources.

## Before migration — 2026-12-04 UTC

Account `320013858432`, region `ap-southeast-2`. Read-only inventory found:

| Stack | Logical resource | Physical resource | Last observed status |
| --- | --- | --- | --- |
| `citanz-dev-ec2-role` | `Role` | IAM role `citanz-dev-ec2` | `UPDATE_COMPLETE` |
| `citanz-dev-ec2-role` | `InstanceProfile` | Instance profile `citanz-dev-ec2` | `CREATE_COMPLETE` |
| `citanz-dns-dev-cita-org-nz` | `HostedZone` | `Z08755273IMSLT13G5UZ` (`dev.cita.org.nz`) | `CREATE_COMPLETE` |

The role trusts EC2 and has managed policy `AmazonSSMManagedInstanceCore` and inline policies `s3-db-storage`, `ses-send`, and `ssm-parameters`. The latter has an explicit deny outside the dev parameter path. The instance profile was associated with `i-06b5c2c7c5f4a163c`; no other profile associations were returned in this region. The profile contains the named role. No parameter values were read.

The public hosted zone contained six records, including the existing Terraform-managed website A record. The zone's name servers were `ns-905.awsdns-49.net`, `ns-1785.awsdns-31.co.uk`, `ns-413.awsdns-51.com`, and `ns-1530.awsdns-63.org`. Parent-zone delegation is outside this change. The DNS stack template already has `DeletionPolicy: Retain` and `UpdateReplacePolicy: Retain` for the zone; the IAM stack template did not have retention policies. Neither stack appeared among the account's CloudFormation exports. Both templates have ordinary stack outputs, so non-CloudFormation consumers must still be considered.

The initial local read-only plan against the existing state reported **7 to import, 0 to add, 0 to change, 0 to destroy**. This is preparation evidence only: both stacks still own their resources, and the plan must be regenerated after release. The import includes the role, profile, managed-policy attachment, three inline policies and hosted zone. No apply was run.

## Planned change and checkpoints

1. Capture current stack descriptions, templates, parameters, outputs, resources and dependencies again immediately before changes. Confirm existing DNS records, parent delegation, EC2 association, and role policy documents. Preserve evidence without storing secrets.
2. Produce and inspect a change set adding retention to both IAM resources, with no resource replacement. Only after successful application, prepare a separate release change set. Account for the role/profile dependency and keep required marker resources if needed. Independently release the retained DNS zone. Record change set IDs, exact changes, results and post-release inventories here.
3. Verify existing physical IDs, policies, attachment, profile association, DNS records and delegation remain intact. Re-run the Terraform import plan from the final state. Require only the seven expected imports and no infrastructure create, update, replacement, deletion, or forget. Each remote object must have exactly one Terraform address.
4. Execute the reviewed import through GitHub Actions after enabling narrowly scoped IAM read permissions and a migration-specific workflow guard; the existing workflow currently rejects all imports. Re-disable any temporary apply capability, record run IDs and results, and verify a subsequent no-change plan, DNS, site and SSM connectivity. Maintain the current local no-apply constraint.

## During migration

On 2026-12-05 NZDT, bootstrap's existing remote backend applied two in-place updates to the GitHub plan/apply role policies, adding only scoped IAM and hosted-zone tag read access. No website IAM or DNS write access was granted.

IAM change set `terraform-iam-retain-20261205` was created for review. It lists only the existing Role and InstanceProfile as `Modify`, replacement `False`, limited to `DeletionPolicy`, `UpdateReplacePolicy`, and `Metadata`. The DNS stack already has Retain policies and termination protection remains enabled. AWS `validate-template` accepted the candidate templates. Local cfn-lint and cfn-guard were not installed, so their validation and compliance checks were not run. Retain change set execution and ownership release have not yet occurred.

## After migration

Pending. Record stack status, remaining resources, Terraform addresses and plan, preserved role/profile/zone identities, application checks, and any limitations here after execution. Do not describe pending checks as completed.
