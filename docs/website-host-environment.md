# Website instance host configuration

The website module accepts an optional `host_environment` map for **non-secret** host configuration. On first boot it writes `/etc/citanz/website.env` (shell and systemd `EnvironmentFile` compatible) and an `/etc/profile.d/citanz-website.sh` script that exports the variables for login shells. The files are readable by local users; do not put passwords, keys, or tokens in them. The module restricts identifiers and values to simple shell-safe characters.

The PROD website sets:

| Variable | Source / value |
| --- | --- |
| `S3_WEBSITE_STORAGE_BUCKET` | Terraform `aws_s3_bucket.website_assets.id` |
| `S3_WEBSITE_BACKUP_BUCKET` | Terraform `aws_s3_bucket.website_backups.id` |
| `PARAM_STORE_BASE_PATH` | `/citanz/prod` |
| `PARAM_PATH` | `/citanz/prod/website/citanz-prod`, shared with the IAM parameter path |

`PARAM_PATH` is retained for the existing `deploy-prod.sh`. Non-interactive commands do not necessarily load `/etc/profile.d`. For SSM Run Command or a shell script, use `set -a; . /etc/citanz/website.env; set +a` before running the command; for systemd units configure `EnvironmentFile=/etc/citanz/website.env`. Applications in Docker only receive values explicitly passed to the container.

User data runs on the first boot of a new EC2 instance; changing it does not update an already running instance. The module deliberately ignores subsequent `user_data` changes to protect existing instances, so a no-change Terraform plan does not mean an existing host has received the file. Use a reviewed SSM operation or a configuration-management system to update existing hosts. When a value changes, update both infrastructure configuration and the existing host through that process. On rebuild, check the rendered user data and cloud-init result; do not assume the new instance has received it if package initialization failed.
