module "shared_vpc_permissions" {
  source          = "../../../modules/bootstrap-vpc-permissions"
  apply_role_name = aws_iam_role.github_terraform["apply"].name
  account_id      = var.aws_account_id
  region          = "ap-southeast-2"
  vpc_name        = "citanz-prod-shared-vpc"
}

# Both roles need read access for Terraform's AWS provider refresh.
resource "aws_iam_role_policy" "github_terraform_vpc_read" {
  for_each = aws_iam_role.github_terraform
  name     = "read-ec2-network"
  role     = each.value.name
  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = "ec2:Describe*", Resource = "*" }]
  })
}
