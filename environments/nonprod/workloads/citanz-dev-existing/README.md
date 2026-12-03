# Existing citanz-dev website: proposed import

This root prepares imports for the existing CloudFormation-managed EC2 instance, security group, Elastic IP and Route 53 A record. It does not manage the separate IAM role, instance profile or hosted zone. The associated network is in the separate NONPROD network root.

**Do not apply:** the `citanz-dev-ec2` stack still owns these resources. Review the full migration plan in `docs/nonprod-website-migration.md`, including safe CloudFormation relinquishment, before any non-local import apply. The EC2 stores database and uploaded files on its root volume; confirm backups and a restoration plan before changes. User data changes are temporarily ignored to avoid an unintended modification during import; the current launch bootstrap must be reviewed and migrated before replacing this instance. Existing tags and security-group rules intentionally match the current resources.

The separate `citanz-website-dev` directory is an unapplied draft for a new instance; it is not the existing website and must not be used to import it.
