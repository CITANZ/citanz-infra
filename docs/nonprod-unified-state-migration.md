# NONPROD unified Terraform root migration

Status: completed on 2026-12-04. Bootstrap remains separate. The legacy website root has been retired; its S3 state versions remain available. GitHub Actions remains the authorized apply path for the unified NONPROD root. The execution steps below are retained as historical migration context.

## Target

`environments/nonprod` uses the existing network backend key `network/terraform.tfstate`. Existing network resource addresses remain unchanged. The four website resources use the same addresses as before and are imported from the existing AWS objects after their old state has released them. The temporary source root is `environments/nonprod/workloads/citanz-dev-existing` and uses `workloads/citanz-dev-existing/terraform.tfstate`.

Before preparing this change, the latest S3 state versions observed were:

| State key | S3 version ID | Last modified UTC |
| --- | --- | --- |
| `network/terraform.tfstate` | `8Ub2FUXlLn4ayunvnQ2zBYyeWJPJpCwA` | 2026-12-03 10:24:19 |
| `workloads/citanz-dev-existing/terraform.tfstate` | `mUPkzxX_aUQ9rTeg9zxg1FRukfmOgzTd` | 2026-12-03 10:15:40 |

These are historical references, not guaranteed to be the latest when the migration runs. Immediately before execution record the current version IDs and preserve both versions under the bucket's retention/access controls. State and plans can contain sensitive user data. Do not commit them or upload plaintext artifacts.

## Verified previews

- Source root: four `forget` actions (`destroy = false`), zero create/change/destroy. Actual AWS resources remain running but become unmanaged until the target import completes.
- Combined root: four existing website objects imported, zero create/change/destroy. This is a preview only while the source still owns them; do not apply it before source release.
- The two roots use distinct S3 keys, so Terraform locks do not provide an atomic cross-state transaction. Keep the handoff window short, prevent all other state operations, and prepare both runs and reviewers before starting. The workflow serializes runs for the NONPROD environment, but cannot stop manual AWS or Terraform changes outside that workflow.

## Execution order

1. Merge the migration change through the required code-owner review. Keep the apply toggle disabled during review. Prepare the Environment reviewers and verify the website and SSM baseline.
2. Refresh and record the current S3 version IDs for both state keys; verify state versioning and recovery access. Review a fresh source plan: exactly four specified `forget` actions and no AWS create/update/delete. Verify the destination plan: exactly four specified imports and no other changes. Confirm both plans refer to the same reviewed commit and live resources. The source `removed` blocks explicitly set `destroy = false`.
3. Using the GitHub workflow, run `citanz-dev-existing` apply. The workflow guard allows only the four known `forget` actions; it does not permit infrastructure modifications. Confirm success and that the source state has zero managed resources. Do not delete the source state object.
4. Immediately generate a fresh `nonprod` plan and apply through the workflow. The apply guard checks the old S3 state has zero managed resources before import and permits only the four exact website resource IDs. Check for four imports, no create/update/delete, and confirm success. A plan made before step 3 is only a preview and must not be reused without fresh review.
5. Verify the combined state includes eight network resources and four website resources; a fresh plan must report no changes. Check EC2 health, SSM, routes, EIP/DNS and website, and record outcomes and workflow links. Disable the temporary apply switch. Remove the legacy source configuration and migration-only workflow logic in a follow-up reviewed change; preserve old state versions for the agreed retention period.

## Failure handling

If the source release succeeds but destination import fails, the four website resources remain running but temporarily unmanaged. Stop further operations and do not rerun an old plan blindly. Determine which bindings actually exist in each state, retain the current state versions, and complete the missing imports or execute a reviewed restoration procedure without creating duplicate ownership. S3 versioning supports recovery but restoring a previous state is itself a state-changing operation and must be performed only after checking both states and the live resources. Do not delete or replace the existing EC2 to resolve a state issue.

## Execution outcome — 2026-12-04

- Source release: [run 47315893482](https://github.com/CITANZ/citanz-infra/actions/runs/47315893482), successful; four state bindings forgotten with `destroy = false`, no AWS resource deletion. The resulting source S3 version is `FxowlCepEfbT9LXPhr6Sm2sIENJYgEzN` and contains no managed resources.
- Destination import: [run 47316506383](https://github.com/CITANZ/citanz-infra/actions/runs/47316506383), successful; four existing objects imported. The resulting combined state version is `EuVaQ_g2t2qhDZXQVkNRf7rzCIs6OxZR`. Post-import state has 12 managed resource addresses; a fresh plan reported `No changes`.
- EC2 was `running` with instance and system checks `ok`; SSM was `Online`; public manifest returned HTTP 200. This is not a full business or data-integrity test.
- The first run's apply job executed even though the repository apply variable was set to `false` after dispatch. Do not assume changing a repository variable cancels or blocks already-started runs; inspect and, if necessary, cancel the specific run. The variable was set to `false` for subsequent runs.
- The old state object was retained, not deleted. After verification, temporary source configuration and workflow migration paths were removed in the cleanup change; IAM permissions to the retired source state were removed separately via bootstrap.
