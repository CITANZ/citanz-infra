# Existing citanz-dev website

This root manages the existing EC2 instance, security group, Elastic IP and `dev.cita.org.nz` A record. They were retained from the `citanz-dev-ec2` CloudFormation stack and imported through GitHub Actions on 2026-12-03. The associated network is in the separate NONPROD network root. The IAM role, instance profile and hosted zone remain managed by their separate CloudFormation stacks.

The EC2 stores database and uploaded files on its root volume. User-data changes are temporarily ignored to avoid modifying the running instance; review and migrate its launch bootstrap before replacing it. The existing `ManagedBy=cloudformation` tag has intentionally been preserved for a zero-change import and should be corrected in a separately reviewed change. See [the handoff record](../../../../docs/citanz-dev-cloudformation-handoff-log.md).

The `citanz-website-dev` directory is a separate unapplied draft for a new instance. Review all plans; do not apply locally. The GitHub apply workflow and mutation permissions are not yet configured for routine infrastructure changes.
