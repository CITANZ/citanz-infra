# NONPROD QA website

The QA deployment is prepared under the existing NONPROD root and state. The intended instance `citanz-qa` uses the existing website subnet and security group, the existing DEV AMI and instance type, an independent instance role and instance profile, an EIP and `qa.dev.cita.org.nz` in the existing dev hosted zone. Initial user data installs Git and Docker and enables Docker. No application is deployed by this configuration.

The QA role intentionally has the same permissions as DEV, including access to `/citanz/dev` and SES senders at `dev.cita.org.nz`. This is shared access to DEV resources, not isolation; split the parameter path and permissions when QA-specific resources are ready. Never put secrets in user data. Existing instance user data remains ignored by Terraform; the module also ignores later QA user-data edits, so changes need an explicit replacement or configuration-management plan.

Before deployment, the read-only plan reported 9 additions and no updates or deletions. QA uses `Environment=qa`, `ManagedBy=terraform.citanz-infra`, `Project=CITA Website`, `Name=citanz-qa`.

Created by [GitHub Actions run 47984934886](https://github.com/CITANZ/citanz-infra/actions/runs/47984934886): instance `i-0e38a6ddd3fcb63cd`, private IP `10.20.0.128`, EIP `52.62.186.171`, and `qa.dev.cita.org.nz` A record pointing to the EIP. The instance is running in `subnet-0532e618a85238b9e` with the `citanz-qa-ec2` instance profile; SSM reported `Online`. SSM read-only checks reported cloud-init done, Git 2.50.1, Docker 25.0.14 and Docker service active. A subsequent local read-only Terraform plan reported `No changes`.

The one-time apply permission was removed after the workflow; QA IAM read permissions remain for subsequent Terraform runs. The temporary workflow guard was removed and the apply gate was disabled after the apply job started (which does not cancel that job). No website code, Docker Compose plugin, TLS certificate or application has been deployed or tested. The existing security group exposes TCP 80 and 443 to the internet.
