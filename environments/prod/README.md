# PROD infrastructure

The PROD shared VPC `vpc-0cad437212dc7005b` (`10.200.1.0/24`, `ap-southeast-2`) was created by [GitHub Actions run 49771140806](https://github.com/CITANZ/citanz-infra/actions/runs/49771140806). Terraform state is in the PROD infra bucket at `prod/terraform.tfstate`. Terraform's `prevent_destroy` protects the VPC while its configuration remains present.

No subnet, internet gateway or workloads were created by this change. The VPC's AWS-managed default network components are created by AWS automatically. Further network changes require their own reviewed configuration, permissions and workflow guard.
