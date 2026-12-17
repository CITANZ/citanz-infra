# The first approved infrastructure mutation is limited to associating a CIDR
# with the existing NONPROD shared VPC. It does not grant disassociation.
resource "aws_iam_role_policy" "github_terraform_apply_vpc_cidr" {
  name = "associate-shared-vpc-cidr"
  role = aws_iam_role.github_terraform["apply"].id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "AssociateSharedVpcCidr"
      Effect   = "Allow"
      Action   = "ec2:AssociateVpcCidrBlock"
      Resource = "arn:aws:ec2:ap-southeast-2:320013858432:vpc/vpc-081525b425eeda552"
    }]
  })
}


# Narrow one-time QA teardown permissions, retained for owner review.
resource "aws_iam_role_policy" "github_terraform_qa_teardown" {
  name = "teardown-qa-website"
  role = aws_iam_role.github_terraform["apply"].id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Effect = "Allow", Action = "ec2:TerminateInstances", Resource = "arn:aws:ec2:ap-southeast-2:320013858432:instance/i-0e38a6ddd3fcb63cd" },
      { Effect = "Allow", Action = ["ec2:DisassociateAddress", "ec2:ReleaseAddress"], Resource = ["arn:aws:ec2:ap-southeast-2:320013858432:elastic-ip/eipalloc-0f83286ef1eded2c2", "arn:aws:ec2:ap-southeast-2:320013858432:network-interface/eni-0dbb94b7c9b23147d"] },
      { Effect = "Allow", Action = ["iam:DeleteRole", "iam:DeleteRolePolicy", "iam:DetachRolePolicy"], Resource = "arn:aws:iam::320013858432:role/citanz-qa-ec2" },
      { Effect = "Allow", Action = ["iam:RemoveRoleFromInstanceProfile", "iam:DeleteInstanceProfile"], Resource = "arn:aws:iam::320013858432:instance-profile/citanz-qa-ec2" },
      {
        Effect   = "Allow"
        Action   = "route53:ChangeResourceRecordSets"
        Resource = "arn:aws:route53:::hostedzone/Z08755273IMSLT13G5UZ"
        Condition = { "ForAllValues:StringEquals" = {
          "route53:ChangeResourceRecordSetsNormalizedRecordNames" = ["qa.dev.cita.org.nz"]
          "route53:ChangeResourceRecordSetsRecordTypes"           = ["A"]
          "route53:ChangeResourceRecordSetsActions"               = ["DELETE"]
        } }
      }
    ]
  })
}

module "shared_vpc_permissions" {
  source          = "../../../modules/bootstrap-vpc-permissions"
  apply_role_name = aws_iam_role.github_terraform["apply"].name
  account_id      = var.aws_account_id
  region          = "ap-southeast-2"
  vpc_name        = "citanz-nonprod-shared-vpc"
}

# Create-only permissions for the reviewed NONPROD edge deployment. Retained
# at the owner's request; changes/deletion require separate authorization.
resource "aws_iam_role_policy" "edge_test_create" {
  name = "create-nonprod-edge-test"
  role = aws_iam_role.github_terraform["apply"].name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Effect = "Allow", Action = "acm:RequestCertificate", Resource = "*", Condition = { "ForAllValues:StringEquals" = { "acm:DomainNames" = ["edge.nonprod.cita.org.nz"] }, Null = { "acm:DomainNames" = "false" } } },
      { Effect = "Allow", Action = "acm:AddTagsToCertificate", Resource = "arn:aws:acm:us-east-1:320013858432:certificate/*" },
      { Effect = "Allow", Action = ["cloudfront:CreateDistribution", "cloudfront:CreateOriginAccessControl", "cloudfront:CreateResponseHeadersPolicy", "cloudfront:TagResource"], Resource = "*" },
      { Effect = "Allow", Action = "wafv2:CreateWebACL", Resource = "*" },
      { Effect = "Allow", Action = "wafv2:TagResource", Resource = "arn:aws:wafv2:us-east-1:320013858432:global/webacl/citanz-nonprod-edge-test/*" },
      { Effect = "Allow", Action = ["s3:CreateBucket", "s3:PutBucketPublicAccessBlock", "s3:PutBucketPolicy", "s3:PutBucketTagging"], Resource = "arn:aws:s3:::citanz-nonprod-edge-test-320013858432" },
      { Effect = "Allow", Action = "s3:PutObject", Resource = "arn:aws:s3:::citanz-nonprod-edge-test-320013858432/index.html" },
      {
        Effect   = "Allow"
        Action   = "route53:ChangeResourceRecordSets"
        Resource = "arn:aws:route53:::hostedzone/Z06411286AKZ7IJ3IEXY"
        Condition = {
          "ForAllValues:StringLike" = { "route53:ChangeResourceRecordSetsNormalizedRecordNames" = ["edge.nonprod.cita.org.nz", "_*.edge.nonprod.cita.org.nz"] }
          "ForAllValues:StringEquals" = {
            "route53:ChangeResourceRecordSetsRecordTypes" = ["A", "AAAA", "CNAME"]
            "route53:ChangeResourceRecordSetsActions"     = ["CREATE"]
          }
          Null = {
            "route53:ChangeResourceRecordSetsNormalizedRecordNames" = "false"
            "route53:ChangeResourceRecordSetsRecordTypes"           = "false"
            "route53:ChangeResourceRecordSetsActions"               = "false"
          }
        }
      }
    ]
  })
}
