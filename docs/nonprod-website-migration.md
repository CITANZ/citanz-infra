# NONPROD website migration planning

Status: the original stack resources were retained and imported on 2026-12-03. See [the handoff record](citanz-dev-cloudformation-handoff-log.md) for the before, change and after evidence. Local Terraform apply remains prohibited for workload roots.

## Scope and boundaries

The `citanz-dev-ec2` stack was last observed managing a VPC, public subnet, internet gateway and VPC attachment, route table, default route, subnet association, S3 gateway endpoint, security group, EC2 instance, Elastic IP and Route 53 A record. Verify current stack resources, template, physical IDs, exports/imports, drift, dependencies, parameters and protection settings before preparing the migration. The separate `citanz-dev-ec2-role` and hosted-zone stacks and Control Tower stacks are outside this migration unless explicitly included later.

Proposed destination: shared network resources in `environments/nonprod/network`; website security group, EC2, EIP and DNS record in a dedicated website workload root. Each physical resource must have one Terraform address in one state. The existing `citanz-website-dev` root is a separate, unapplied new-instance draft; do not use it to import the existing website without redesign.

The network root now manages seven shared-network resources: VPC, subnet, internet gateway (including its VPC attachment), route table, default route, subnet association and S3 gateway endpoint. The existing website workload root manages four resources (security group, EC2, EIP, and DNS A record). Both were imported via GitHub Actions after CloudFormation relinquished them; post-import plans showed no changes.

## Safe ownership transfer

1. Inventory the deployed stack and live resource attributes, including EC2 user data without exposing secrets, block devices, credit settings, DNS, routes, endpoint associations and security-group rules. Document Terraform import support and representation for every resource, including AWS::EC2::VPCGatewayAttachment, which may be represented as part of the Terraform internet gateway rather than as an independent resource. Verify that no physical relationship is managed twice.
2. Write matching Terraform resources and declarative import blocks in the appropriate roots. Run read-only plans and resolve all unexplained replacements, updates or deletions; protect stateful resources against accidental destruction. Do not publish unreviewed secrets into Terraform configuration, plans or state.
3. Independently design and review how CloudFormation relinquishes every resource without deleting it or altering the website. Retain policies, dependency ordering and references matter: a resource referenced by a retained stack resource cannot simply be removed from the template. Check resource-type support and dependency behavior for each relationship, especially gateway attachments and routes. Prepare change sets and a recovery plan before any execution. Do not remove Control Tower, IAM-role or hosted-zone stacks as part of this work.
4. After the reviewed CloudFormation transfer is complete, verify resources remain intact and no longer have an active CloudFormation owner. Re-run import plans against the final actual state. Execute Terraform imports through the approved non-local pipeline, not local apply. Confirm every root has a clean plan and the site, DNS, SSM and application data still work.

CloudFormation and Terraform ownership handoff is staged; do not execute a stale import plan after the stack changes. The handoff was completed via reviewed Retain and release change sets followed by GitHub Actions imports; see the handoff record.

## Address-space redesign

The last observed VPC primary CIDR is `10.20.0.0/24`, and the current public subnet uses the entire block. Existing subnet CIDRs cannot be reduced in place; overlapping subnets cannot coexist. The instance's primary network interface cannot be detached or moved to another subnet, so moving the existing EC2 to a new subnet requires a replacement/migration. Its database and uploads are on its root volume; plan tested application-consistent backups, restoration, downtime and EIP/DNS cutover first.

A possible phased approach is to add a non-overlapping secondary VPC CIDR after an organization-wide IPAM and route conflict review; create new public/private subnets within it; then migrate the workload and later remove the old subnet when empty. The VPC primary CIDR cannot be removed, and adding a secondary range does not itself shrink the existing subnet. Another option is a new VPC and controlled cutover. Neither option is selected or deployable until address sizes, future subnet reservations, connectivity and downtime requirements are agreed.

A private subnet requires an appropriate route table, and its workloads still need access to required services. Select NAT or VPC endpoints based on actual outbound needs and cost. Security groups, IP address allocation and subnet reservations should be designed around workload access requirements, not subnet names alone.

## Illustrative address layout

The owner clarified that reserved space means unallocated future address ranges. For example, a secondary `10.0.0.0/24` could contain `10.0.0.0/26` for a new public subnet and `10.0.0.64/26` for a new private subnet, leaving `10.0.0.128/25` unallocated. Each /26 has 64 total IPv4 addresses, of which AWS reserves five. This is an example only, not an approved CIDR; check all connected and future account networks, routes, IPAM and VPC CIDR association restrictions first. Do not reserve specific IPs or create any subnet based solely on this example. The current EC2 remains in its original subnet until a separately planned migration.

## Selected secondary CIDR

The owner selected `10.20.1.0/24`, which was associated with the VPC via GitHub Actions on 2026-12-03: proposed public `10.20.1.0/26`, private `10.20.1.64/26`, and unallocated `10.20.1.128/25`. The last is an allocation convention, not an enforced AWS reservation. The existing `10.20.0.0/24` subnet remains unchanged. In the NONPROD account in ap-southeast-2, current VPC CIDRs do not overlap and the target VPC had no peering, transit gateway VPC attachment, or attached VPN gateway when checked. Other accounts, regions, on-premises networks and planned connections have not been checked.

`environments/nonprod/network/secondary-cidr.tf` manages the associated CIDR. `secondary-cidr.tf.example` remains an excluded subnet draft; review address planning before enabling it. It creates an isolated private subnet with no NAT, internet egress or S3 endpoint route; private workloads cannot reach AWS public endpoints or package registries until connectivity is separately designed. The new public subnet is associated with the existing public route table but does not automatically assign public IP addresses. The draft does not migrate the existing instance or shrink its subnet.
