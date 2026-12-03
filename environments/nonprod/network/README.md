# NONPROD network

The shared VPC, existing public subnet, internet gateway and attachment, route table, default route, subnet association and S3 gateway endpoint are managed by this Terraform root. State is stored in the NONPROD infrastructure S3 bucket at `network/terraform.tfstate`. They were retained from the `citanz-dev-ec2` CloudFormation stack and imported through GitHub Actions on 2026-12-03; see [the handoff record](../../../docs/citanz-dev-cloudformation-handoff-log.md).

The existing VPC uses its entire `10.20.0.0/24` range for the original public subnet. `secondary-cidr.tf` manages the associated `10.20.1.0/24` secondary CIDR; `secondary-cidr.tf.example` illustrates future subnets and is not loaded by Terraform. Existing instances are not moved.

To review changes, authenticate to NONPROD and run `terraform init` followed by `terraform plan`. Do not apply locally. The GitHub workflow remains disabled for apply until the platform's approval and IAM safeguards are ready; its apply role supports only the separately approved CIDR association and state-only imports. `prevent_destroy` is a Terraform safeguard and does not prevent other tools from changing or deleting resources.
