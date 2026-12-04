# Infrastructure architecture

## Accounts and repository layout

| Account | AWS account ID | Status |
| --- | --- | --- |
| NONPROD | `320013858432` | Bootstrap deployed |
| PROD | `172346499757` | Bootstrap configuration prepared, not deployed |

Both account configurations currently use `ap-southeast-2`. Account names describe the account being managed: NONPROD bootstrap is still shared platform infrastructure and requires careful change control.

- `bootstrap/accounts/citanz-nonprod/` and `bootstrap/accounts/citanz-prod/` are independent Terraform roots.
- `modules/bootstrap-foundation/` contains common state bucket and GitHub OIDC provider definitions. A module has no independent state.
- `environments/nonprod/` is being consolidated into one infrastructure root for shared networking and the website; its legacy website root remains temporarily during state migration. `environments/prod/` remains reserved. Workload IAM remains separately planned under `iam/`.
- `identity-center/` is reserved for centrally administered permission sets and assignments. Do not manage Identity Center-generated `AWSReservedSSO_*` roles directly.

Each root has its own state and each resource must be managed by exactly one state. Bootstrap and infra state use separate buckets in each account. A separate key is required for each infra root. State may contain sensitive data: restrict access, never commit it to Git, and use locking and bucket versioning.

The NONPROD root includes `moved` blocks recording the move of existing resources into the shared module. Keep these blocks so other working copies can safely recognize the address changes. PROD has no deployed state yet.

Use independent deployment identities and permissions per account. Protect bootstrap administration separately from routine infra deployment; a workload role must not be able to modify its own trust or permissions. The bootstrap covers state storage and deployment identity, not a complete AWS landing zone.
