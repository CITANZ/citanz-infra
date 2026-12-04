# NONPROD IAM and DNS CloudFormation handoff

Status: CloudFormation released the retained resources and Terraform imported them on 2026-12-05 NZDT. Both stacks remain with temporary marker resources.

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

IAM change set `terraform-iam-retain-20261205` listed only Role and InstanceProfile as `Modify`, replacement `False`, limited to `DeletionPolicy`, `UpdateReplacePolicy`, and `Metadata`. It was executed successfully; the stack reached `UPDATE_COMPLETE` at 2026-12-04 21:32 UTC. The DNS stack already had Retain policies and termination protection remains enabled. AWS `validate-template` accepted the candidate templates. Local cfn-lint and cfn-guard were not installed, so their validation and compliance checks were not run.

Change sets `terraform-iam-release-20261205` and `terraform-dns-release-20261205` each added a `HandoffMarker` and removed the original resources with `PolicyAction: Retain`. Both were executed and reached `UPDATE_COMPLETE`; each stack now lists only its marker. After release, instance profile ID `AIPAUVASP62AMS63CYY3X`, its role, all three inline policies and the SSM managed-policy attachment were present. Hosted zone `Z08755273IMSLT13G5UZ` still had six records and the same four name servers. SSM reported the website instance online. Parent DNS and complete application functionality were not tested at this point.

The pre-release GitHub read-only plan [run 47429508558](https://github.com/CITANZ/citanz-infra/actions/runs/47429508558) succeeded. Post-release [run 47430024385](https://github.com/CITANZ/citanz-infra/actions/runs/47430024385) successfully applied the import-only plan. The temporary import guard required all seven specific addresses and IDs, no other actions, and confirmation that both CloudFormation stacks had relinquished their resources. The apply gate was reset to `false` after the apply job started; this prevents new runs and does not cancel an already running job. The temporary import guard is removed after the successful handoff.

## After migration

- Both stacks are `UPDATE_COMPLETE` and each contains only a `HandoffMarker`; they do not own the retained role, profile or hosted zone. DNS stack termination protection remains enabled. The stacks and markers were not deleted.
- The unified remote state now contains 19 addresses, including `aws_iam_role.website`, `aws_iam_instance_profile.website`, the three `aws_iam_role_policy.website` instances, `aws_iam_role_policy_attachment.website_ssm`, and `aws_route53_zone.dev`. S3 state version after import: `6y4tWbJqgG1je.4DSV37MmECBcir9m23`.
- Local read-only plan after import: **No changes**. GitHub [post-import plan 47430299847](https://github.com/CITANZ/citanz-infra/actions/runs/47430299847) completed successfully. Local workload apply was not run.
- Role ID `AROAUVASP62AEALMJ6PZQ`, profile ID `AIPAUVASP62AMS63CYY3X`, hosted-zone ID, six-record count and nameservers were preserved. The profile still contains the original role; its managed-policy attachment and three named inline policies were present after release. The zero-change Terraform plan compared the configured inline policy documents to AWS.
- EC2 remained `running`, instance and system checks `ok`, and SSM was `Online` after release. `https://dev.cita.org.nz/site.webmanifest` returned HTTP 200 after import; the root path returned HTTP 401. This is not a full application, database, SES, S3, or authenticated-user test, nor does it prove backup restorability.
- Parent-zone delegation was not modified or independently verified during this handoff. `ManagedBy=cloudformation` tags remain intentionally unchanged for zero-drift import and should be revised separately.

## Migration declaration cleanup

After verifying the current NONPROD remote state contains the imported resources and the bootstrap remote state uses the `module.foundation` addresses, the completed `import` and bootstrap `moved` blocks were removed. This does not change the state or relinquish resource ownership. If an older bootstrap state version is restored, inspect its addresses and recover the relevant `moved` declarations from Git history before planning; otherwise Terraform could propose resource replacement. Similarly, restoring a NONPROD state from before the imports requires recovering the appropriate import declarations and reviewing a fresh plan.
