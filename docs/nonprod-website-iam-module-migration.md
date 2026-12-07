# NONPROD website IAM module migration

The existing EC2 role, instance profile, managed policy attachment and three inline policies are being moved from the NONPROD root into `module.website`. The remote state remains `network/terraform.tfstate` in the NONPROD infra bucket. This is an address refactor; preserve all physical IAM identities and policy documents.

Before the move, a local read-only plan showed six `moved` resource instances and **0 add, 0 change, 0 destroy**. A one-time workflow guard is intended to permit exactly those six state moves, with no imports or AWS changes. Local workload apply is prohibited. Post-migration state, workflow result, and fresh plan will be recorded after execution.
