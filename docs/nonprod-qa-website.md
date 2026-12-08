# NONPROD QA website

The QA deployment is prepared under the existing NONPROD root and state. The intended instance `citanz-qa` uses the existing website subnet and security group, the existing DEV AMI and instance type, an independent instance role and instance profile, an EIP and `qa.dev.cita.org.nz` in the existing dev hosted zone. Initial user data installs Git and Docker and enables Docker. No application is deployed by this configuration.

The QA role intentionally has the same permissions as DEV, including access to `/citanz/dev` and SES senders at `dev.cita.org.nz`. This is shared access to DEV resources, not isolation; split the parameter path and permissions when QA-specific resources are ready. Never put secrets in user data. Existing instance user data remains ignored by Terraform; the module also ignores later QA user-data edits, so changes need an explicit replacement or configuration-management plan.

Before deployment, the read-only plan reported 9 additions and no updates or deletions. QA uses `Environment=qa`, `ManagedBy=terraform.citanz-infra`, `Project=CITA Website`, `Name=citanz-qa`. The actual DNS record, resource IDs, validation and workflow run are pending execution.
