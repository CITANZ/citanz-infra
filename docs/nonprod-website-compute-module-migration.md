# NONPROD website EC2 and EIP module migration

The existing EC2 instance and Elastic IP are moving into `module.website` in the same NONPROD root and remote state. The subnet and security group remain in the root and are passed into the module. DNS stays in the root and uses the module's EIP output. Existing EC2, EIP, root volume and profile identities must remain unchanged.

The local read-only plan showed exactly two address moves, with 0 additions, changes or deletions. An import-free, state-only GitHub workflow with an exact move guard is prepared. Execution and verification are pending.
