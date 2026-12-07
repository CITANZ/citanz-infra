# NONPROD website IAM module migration

The existing EC2 role, instance profile, managed policy attachment and three inline policies are being moved from the NONPROD root into `module.website`. The remote state remains `network/terraform.tfstate` in the NONPROD infra bucket. This is an address refactor; preserve all physical IAM identities and policy documents.

Before the move, a local read-only plan showed six `moved` resource instances and **0 add, 0 change, 0 destroy**. [GitHub Actions run 47807450440](https://github.com/CITANZ/citanz-infra/actions/runs/47807450440) successfully applied the state-only move, guarded to permit exactly those six state moves and no imports or AWS changes. The apply gate was turned off after the apply job started; this does not cancel an already running job. The temporary guard was subsequently removed. Local workload apply was not run.

After the run the remote state lists all six resources under `module.website`; a fresh local plan reports **No changes** and the existing instance's SSM status is `Online`. Role and instance profile names and policy contents remain unchanged. EC2 and other website resources remain in the root pending separate design and migration.

The website role description was subsequently updated in [GitHub Actions run 47809383993](https://github.com/CITANZ/citanz-infra/actions/runs/47809383993). The workflow accepted only that in-place description update. Temporary permission for `iam:UpdateRoleDescription` on the website role was removed afterward and the apply gate was disabled. The root `moved` declarations were removed after verifying the current state uses the new addresses. If restoring a state version from before the module migration, recover those declarations from Git history before planning.
