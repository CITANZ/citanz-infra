# NONPROD website EC2 and EIP module migration

The existing EC2 instance and Elastic IP are moving into `module.website` in the same NONPROD root and remote state. The subnet and security group remain in the root and are passed into the module. DNS stays in the root and uses the module's EIP output. Existing EC2, EIP, root volume and profile identities must remain unchanged.

The local read-only plan showed exactly two address moves, with 0 additions, changes or deletions. [GitHub Actions run 47811034578](https://github.com/CITANZ/citanz-infra/actions/runs/47811034578) successfully applied an import-free, state-only plan guarded to permit exactly those moves. The apply switch was turned off after the apply job started; this does not stop an already-running job. The temporary workflow guard and completed `moved` blocks were removed after execution.

The remote state contains `module.website.aws_instance.website` and `module.website.aws_eip.website`. A fresh plan after removing `moved` reported **No changes**; the public site manifest returned HTTP 200. A separate direct EC2 status query could not be completed because the SSO session expired; the HTTP check is not a full application or data test. If restoring a state version from before this migration, recover the relevant `moved` declarations from Git history before planning.
