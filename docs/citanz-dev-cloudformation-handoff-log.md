# citanz-dev-ec2 CloudFormation handoff record

Account `320013858432`, region `ap-southeast-2`. This record tracks the existing website stack and the ownership transfer to Terraform. Timestamps below are NZDT unless specified. It contains no secrets or raw instance user data.

## Before changes — 2026-12-03 22:58 NZDT

- Stack: `citanz-dev-ec2`, ID `arn:aws:cloudformation:ap-southeast-2:320013858432:stack/citanz-dev-ec2/e9fdb510-dc87-11f1-96ea-0affe758fd1d`; status `UPDATE_COMPLETE`; termination protection disabled.
- Last stack update: `2026-11-18T10:48:24Z`. Outputs include instance ID, public IP, site URL and SSM command. No stack exports were found; the original deployed template contains no `ImportValue` or `GetStackOutput` references.
- The original deployed template was saved locally with restricted permissions at `/private/tmp/citanz-dev-ec2-deployed-template.yml` for preparation; SHA-256 `be44081739e3ead0e6e3487c30ab1a32e29d1f7f411c42ce74a343c9f461e25e`. This temporary file is not a durable backup and must not be committed without secret review.
- The template has no explicit `DeletionPolicy` or `UpdateReplacePolicy` attributes.
- EC2 `i-06b5c2c7c5f4a163c` was running; EC2 instance and system checks were `ok`; SSM status `Online`. `https://dev.cita.org.nz/site.webmanifest` returned HTTP 200. These checks do not validate database contents or the full application.
- EC2 root volume `vol-0ff7a4526e7768e0f`: no owner-account EBS snapshots were returned for this volume. The owner confirmed no verified backup. Database and uploads require a backup and a tested restore before ownership removal.
- CloudFormation drift detection `037c9210-ef00-11f1-a511-06ffde5bc76d` completed `DRIFTED`: `Vpc` Name changed from `citanz-dev` to `citanz-nonprod-shared-vpc`; `PublicSubnet` Name changed from `citanz-dev-public` to `citanz-nonprod-website-public-subnet-2a`. No other drifted resources were reported. Drift detection does not cover all properties or resource types.

| Logical ID | Type | Physical ID / relationship | Intended Terraform root |
| --- | --- | --- | --- |
| Vpc | AWS::EC2::VPC | `vpc-081525b425eeda552` | network |
| PublicSubnet | AWS::EC2::Subnet | `subnet-0532e618a85238b9e` | network |
| InternetGateway | AWS::EC2::InternetGateway | `igw-0768ed5fea519f9da` | network |
| GatewayAttachment | AWS::EC2::VPCGatewayAttachment | IGW attached to VPC | network gateway relationship |
| RouteTable | AWS::EC2::RouteTable | `rtb-07ad9900d844975d9` | network |
| DefaultRoute | AWS::EC2::Route | `0.0.0.0/0` via IGW | network |
| SubnetRouteTable | AWS::EC2::SubnetRouteTableAssociation | `rtbassoc-027fcc04745e3569a` | network |
| S3Endpoint | AWS::EC2::VPCEndpoint | `vpce-0fd942b4c10c71811` | network |
| SecurityGroup | AWS::EC2::SecurityGroup | `sg-08ae9e4b30fc41bca` | existing website |
| Instance | AWS::EC2::Instance | `i-06b5c2c7c5f4a163c` | existing website |
| ElasticIp | AWS::EC2::EIP | `eipalloc-0348ff8807dca7ad2` | existing website |
| DnsRecord | AWS::Route53::RecordSet | `dev.cita.org.nz` A | existing website |

The separate IAM role/instance-profile stack, hosted-zone stack and Control Tower stacks are outside scope.

## Change operations

- 2026-12-03: read-only inventory, website/SSM checks and CloudFormation drift detection. No ownership transfer and no infrastructure changes. Terraform import plans had previously shown 7 network imports and 4 website imports with no resource changes.
- Pending: verify an application-consistent database backup and uploaded files backup, and test restoration in an isolated location. Prepare and review a CloudFormation change set to retain resources and a dependency-safe ownership handoff. Do not execute stack removal or Terraform import until those checks pass. Capture change-set identifiers, exact operations and execution result here.

## After changes

Not yet performed. After each approved operation, record stack status and ownership, physical IDs, drift or changes, EIP/DNS, EC2/SSM and website health, backups, Terraform plan/apply results, any rollback and links to workflow runs.

### Retain change set prepared — 2026-12-03

- Created, but **did not execute**, change set `terraform-handoff-retain-preview-20261203` (`arn:aws:cloudformation:ap-southeast-2:320013858432:changeSet/terraform-handoff-retain-preview-20261203/3d9769f8-a03e-436d-8ae5-c4d9a33b671d`). Status `CREATE_COMPLETE`; execution status `AVAILABLE` at inspection.
- Proposed template adds `DeletionPolicy: Retain`, `UpdateReplacePolicy: Retain`, and handoff context metadata to all 12 stack resources. The change set reports 12 `Modify` actions, all `Replacement: False`, with scope limited to `DeletionPolicy`, `UpdateReplacePolicy` and `Metadata`; no resource property modifications are reported. These policies are not yet active, and a change-set preview is not proof that every later release or deletion will preserve every resource relationship.
- AWS `validate-template` and local YAML syntax parsing succeeded. The candidate resides at `/private/tmp/citanz-dev-ec2-retain-preview.yml` (restricted, temporary; do not commit without secret review). The change set is a preview only and will need to be revalidated against fresh stack status and drift before any future execution.

## Backup and recovery preparation

The owner requested a backup and recovery plan before transfer. No backup has yet been created or verified.

1. Confirm the approved encrypted backup destination, responsible operator, retention/access policy and maintenance window. Do not store plaintext database dumps or credentials in the repository, Terraform state, public GitHub artifacts or SSM command output.
2. Inventory the running MySQL container's database engines and data locations, Docker volume paths, `public/assets`, application configuration and current backup size. Confirm the version and procedure with the application owner. Treat secrets and SSM parameters as separately managed; do not copy them into a shared image.
3. Create an application-consistent MySQL backup. For transactional InnoDB tables a consistent logical dump may be appropriate; nontransactional tables and writes need a coordinated freeze or a database-specific backup method. Record backup time, tools, storage location, integrity check and encryption. Ensure no passwords appear in command arguments or logs.
4. Back up uploaded assets and record their checksums and the relationship to the database backup time. Coordinate writes or maintenance mode so file/database changes are consistent. If creating an EBS snapshot, treat it as an additional recovery layer, not proof of database consistency; confirm all relevant data is on the volume and retain the KMS access needed to restore.
5. Restore the database and assets to an isolated NONPROD environment with no production email or payment integrations, using separately controlled temporary credentials. Verify database import, representative records and asset checksums, and exercise the application. Record restore date, operator, result, recovery duration and any gaps. Clean up the isolated restore resources only after evidence is captured.
6. Recheck stack drift, EBS/SSM/site baseline, candidate change set, backup freshness and rollback procedure before any execution. Retaining CloudFormation resources does not by itself provide a rollback or a verified application backup.

### Owner clarification — 2026-12-03

The owner reports that a backup exists, the database contains desensitized development data, and uploaded files are in the repository. The assistant has not independently verified the backup location, freshness or restore procedure. The owner indicated that a maintenance window can be arranged if needed. A successful ownership transfer does not require restoring a backup; recovery remains a contingency.

### Retain policies applied — 2026-12-03 23:07 NZDT

Executed change set `terraform-handoff-retain-preview-20261203`. The stack reached `UPDATE_COMPLETE` at `2026-12-03T10:07:59Z`. All 12 resource logical IDs and physical IDs matched the pre-change inventory and each reported `UPDATE_COMPLETE`. VPC and subnet Name tags remained `citanz-nonprod-shared-vpc` and `citanz-nonprod-website-public-subnet-2a`. This update added resource Retain and metadata policies only; CloudFormation still owns all 12 resources at this point.

### Ownership-release change set — prepared 2026-12-03

Change set `terraform-handoff-release-preview-20261203` is `CREATE_COMPLETE` / `AVAILABLE`, ARN `arn:aws:cloudformation:ap-southeast-2:320013858432:changeSet/terraform-handoff-release-preview-20261203/d025827c-ed8a-4813-a3f6-a65ed3820829`. Preview reports all 12 existing logical resources as `Remove` with `PolicyAction: Retain`, plus one `AWS::CloudFormation::WaitConditionHandle` marker. The marker keeps the stack valid while retained resources and their relationships are verified. The stack's non-exported outputs are removed in this preview. Validation passed. Change set execution has not yet been recorded.

### CloudFormation ownership released — 2026-12-03 23:09 NZDT

Executed `terraform-handoff-release-preview-20261203`; stack reached `UPDATE_COMPLETE` at `2026-12-03T10:09:46Z`. `list-stack-resources` now lists only the temporary `HandoffMarker`; all 12 original resources were removed from stack ownership with Retain. The temporary marker remains in CloudFormation pending verified Terraform imports and cleanup.

Post-release read-only checks: instance `i-06b5c2c7c5f4a163c` running in the original subnet with root volume `vol-0ff7a4526e7768e0f`, original instance profile and security group; EIP `13.238.95.111` still associated; IGW attachment available; route table, default route, subnet association and S3 endpoint route active; S3 endpoint available; Route 53 A record unchanged; SSM `Online`; public manifest HTTP 200. This is not a full application or database verification.

At this point the original resources are retained but not yet in Terraform state. Minimize changes during this handoff. Run new plans, then import using the approved workflow; keep the stack marker until the resource checks and Terraform states have been verified.

### Terraform imports and final checks — 2026-12-03

- Re-ran plans after CloudFormation release: network **7 to import, 0 to add/change/destroy**; existing website **4 to import, 0 to add/change/destroy**.
- Generated a new GitHub Actions `TF_PLAN_ENCRYPTION_KEY` secret (no previous repository secret of that name existed). Temporarily set repository variable `TERRAFORM_APPLY_ENABLED=true`; GitHub Actions used the separate plan/apply OIDC roles, encrypted the plan artifact, enforced the import-only plan guard and wrote the two independent remote state files.
- Network import: [run 47083820809](https://github.com/CITANZ/citanz-infra/actions/runs/47083820809), completed successfully. Remote state contains seven Terraform resource addresses, including the IGW relationship and explicit default route.
- Website import: [run 47084059158](https://github.com/CITANZ/citanz-infra/actions/runs/47084059158), completed successfully. Remote state contains EC2, security group, EIP and DNS A record.
- Set `TERRAFORM_APPLY_ENABLED=false` immediately after the imports. Post-import read-only Terraform plans for both roots report **No changes**.
- Final EC2 state `running`; instance and system checks `ok`; public manifest HTTP 200. Prior post-release checks confirmed SSM `Online`, unchanged EIP/DNS, IGW attachment, routes and S3 endpoint. This does not verify all application functionality or prove backup restorability.
- The CloudFormation stack remains `UPDATE_COMPLETE` with only the temporary `HandoffMarker`; it no longer owns the website resources. It is deliberately retained pending a separately reviewed cleanup. Reserved CloudFormation tags and `ManagedBy=cloudformation` on the instance may still exist; the latter is intentionally preserved for the zero-change import and should be corrected separately.
- Existing website EC2 user-data changes are ignored temporarily; recreate/move work needs a separately reviewed bootstrap and data migration plan. The proposed secondary CIDR and new subnets have not been applied.
- Apply-role infrastructure mutation permissions, `main` branch protection, deployment approvals and removal of the legacy role's broader state access are still pending; do not enable routine apply until addressed.

### Subsequent network extension — 2026-12-03

After the CloudFormation handoff, the owner authorized a controlled workflow test: add secondary VPC CIDR `10.20.1.0/24`. Bootstrap gained a separate apply-role policy allowing only `ec2:AssociateVpcCidrBlock` on `vpc-081525b425eeda552`; no CIDR disassociation or subnet/instance/DNS mutation permissions were added. GitHub Actions [run 47085462918](https://github.com/CITANZ/citanz-infra/actions/runs/47085462918) applied the one-resource plan; the CIDR is `associated` and AWS added the local routes to both existing route tables. The network Terraform plan subsequently reported `No changes`, and the existing website manifest returned HTTP 200. The temporary workflow apply switch was reset to `false`. No subnet or EC2 was created or moved.
