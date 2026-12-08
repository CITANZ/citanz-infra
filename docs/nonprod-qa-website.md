# NONPROD QA website

## QA parameter path migration (prepared, not yet applied)

QA parameter copies have been created at `/citanz/qa/website/citanz-qa`. The QA role still reads `/citanz/dev` until the prepared Terraform changes are applied; the currently deployed application has not been switched. The copies initially have the same values as DEV and do not provide credential isolation until separately rotated.

QA continues using the existing website module and its IAM role remains in the environment state. Bootstrap temporarily grants the GitHub apply role `iam:PutRolePolicy` for the QA role only. This permission can change any inline policy on that role, so remove it after the migration. The workflow checks the plan permits only the exact QA parameter-path change. DEV is unchanged.

After the role update is applied and verified, deploy QA with `DOMAIN=qa.dev.cita.org.nz`, `PARAMETER_PATH=/citanz/qa/website/citanz-qa`, `MAIL_FROM=noreply@dev.cita.org.nz` and `ENABLE_DAILY_TASKS=false`. Do not pass `--load-data`; that operation reloads the database and assets. Verify access as the QA instance role and confirm a subsequent Terraform plan is empty before removing the temporary permission.

The QA deployment is prepared under the existing NONPROD root and state. The intended instance `citanz-qa` uses the existing website subnet and security group, the existing DEV AMI and instance type, an independent instance role and instance profile, an EIP and `qa.dev.cita.org.nz` in the existing dev hosted zone. Initial user data installs Git and Docker and enables Docker. No application is deployed by this configuration.

The live QA role currently has access to `/citanz/dev` and SES senders at `dev.cita.org.nz`; the new path is not active until the policy update is applied. Never put secrets in user data. Existing instance user data remains ignored by Terraform; the module also ignores later QA user-data edits, so changes need an explicit replacement or configuration-management plan.

Before deployment, the read-only plan reported 9 additions and no updates or deletions. QA uses `Environment=qa`, `ManagedBy=terraform.citanz-infra`, `Project=CITA Website`, `Name=citanz-qa`.

Created by [GitHub Actions run 47984934886](https://github.com/CITANZ/citanz-infra/actions/runs/47984934886): instance `i-0e38a6ddd3fcb63cd`, private IP `10.20.0.128`, EIP `52.62.186.171`, and `qa.dev.cita.org.nz` A record pointing to the EIP. The instance is running in `subnet-0532e618a85238b9e` with the `citanz-qa-ec2` instance profile; SSM reported `Online`. SSM read-only checks reported cloud-init done, Git 2.50.1, Docker 25.0.14 and Docker service active. A subsequent local read-only Terraform plan reported `No changes`.

The one-time apply permission was removed after the workflow; QA IAM read permissions remain for subsequent Terraform runs. The temporary workflow guard was removed and the apply gate was disabled after the apply job started (which does not cancel that job). No website code, TLS certificate or application has been deployed or tested. The existing security group exposes TCP 80 and 443 to the internet.

Docker Compose v2.27.0 was installed on the existing QA instance using SSM command `c833af30-e402-4353-9b30-cbf03a6d4803`. The binary's SHA-256 was verified as `f3ba3bf1e4ab18e96c2d36526a075a02a78fb5f8e80d3e3ca9c5bf256d81d0a0`, matching DEV. The Terraform user-data configuration was updated to install the same verified binary for future launches. Because the instance resource ignores user-data changes, the existing EC2's stored user data has not been updated; the live installation was performed separately via SSM. The post-change plan reports no changes, but that does not verify user-data equality.
