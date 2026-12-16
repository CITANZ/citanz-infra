# Scope mutations to the named shared VPC; subnets and other network resource
# types are intentionally excluded. The workflow still reviews each plan.
resource "aws_iam_role_policy" "vpc" {
  name = "manage-shared-vpc"
  role = var.apply_role_name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "CreateNamedVpc"
        Effect    = "Allow"
        Action    = "ec2:CreateVpc"
        Resource  = "arn:aws:ec2:${var.region}:${var.account_id}:vpc/*"
        Condition = { StringEquals = { "aws:RequestTag/Name" = var.vpc_name } }
      },
      {
        Sid       = "TagVpcOnCreate"
        Effect    = "Allow"
        Action    = "ec2:CreateTags"
        Resource  = "arn:aws:ec2:${var.region}:${var.account_id}:vpc/*"
        Condition = { StringEquals = { "ec2:CreateAction" = "CreateVpc", "aws:RequestTag/Name" = var.vpc_name } }
      },
      {
        Sid       = "ManageNamedVpc"
        Effect    = "Allow"
        Action    = ["ec2:ModifyVpcAttribute", "ec2:AssociateVpcCidrBlock", "ec2:DisassociateVpcCidrBlock", "ec2:CreateTags", "ec2:DeleteTags", "ec2:DeleteVpc"]
        Resource  = "arn:aws:ec2:${var.region}:${var.account_id}:vpc/*"
        Condition = { StringEquals = { "aws:ResourceTag/Name" = var.vpc_name } }
      }
    ]
  })
}
