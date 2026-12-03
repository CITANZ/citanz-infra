# NONPROD network

This root proposes importing the existing VPC, public subnet, internet gateway, route table, default route, subnet association and S3 gateway endpoint into the NONPROD infrastructure state bucket under `network/terraform.tfstate`.

**Do not apply yet.** These resources are still managed by the `citanz-dev-ec2` CloudFormation stack, which also manages the internet gateway, route table, association, S3 endpoint, security group and running EC2 instance. Terraform import alone does not release CloudFormation ownership. A migration must first update the stack to retain and remove the VPC and subnet while preserving all remaining references and resources; review a CloudFormation change set and verify ownership before the import is applied. The Control Tower VPC is not included.

The proposed import covers the shared network resources only. The website security group, EC2, EIP and DNS record are prepared for import in the separate `citanz-dev-existing` workload root. The existing VPC uses its entire /24 for this subnet, so another IPv4 subnet requires extending or redesigning the VPC address space.

Authenticate to the NONPROD account and review the import without applying it:

```sh
export AWS_PROFILE=320013858432_AdministratorAccess
terraform init
terraform plan
```

Confirm the plan contains only the intended imports and no network changes. Do not apply locally. `prevent_destroy` is a Terraform safeguard and does not prevent CloudFormation or other tools from changing or deleting resources.
