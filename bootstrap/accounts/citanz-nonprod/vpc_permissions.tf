module "shared_vpc_permissions" {
  source          = "../../../modules/bootstrap-vpc-permissions"
  apply_role_name = aws_iam_role.github_terraform["apply"].name
  account_id      = var.aws_account_id
  region          = "ap-southeast-2"
  vpc_name        = "citanz-nonprod-shared-vpc"
}
