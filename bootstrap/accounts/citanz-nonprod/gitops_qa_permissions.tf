# Permissions for initial QA creation. These allow modifying the named QA role
# and launching an instance; review their retention after the one-time run.
resource "aws_iam_policy" "github_terraform_qa_create" {
  name = "citanz-infra-nonprod-create-qa-website"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "CreateQaRoleAndPolicies"
        Effect   = "Allow"
        Action   = ["iam:CreateRole", "iam:TagRole", "iam:PutRolePolicy"]
        Resource = "arn:aws:iam::320013858432:role/citanz-qa-ec2"
      },
      {
        Sid       = "AttachSsmPolicyToQaRole"
        Effect    = "Allow"
        Action    = "iam:AttachRolePolicy"
        Resource  = "arn:aws:iam::320013858432:role/citanz-qa-ec2"
        Condition = { ArnEquals = { "iam:PolicyARN" = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore" } }
      },
      {
        Sid      = "CreateQaInstanceProfile"
        Effect   = "Allow"
        Action   = ["iam:CreateInstanceProfile", "iam:AddRoleToInstanceProfile", "iam:TagInstanceProfile"]
        Resource = "arn:aws:iam::320013858432:instance-profile/citanz-qa-ec2"
      },
      {
        Sid       = "PassQaRoleToEc2"
        Effect    = "Allow"
        Action    = "iam:PassRole"
        Resource  = "arn:aws:iam::320013858432:role/citanz-qa-ec2"
        Condition = { StringEquals = { "iam:PassedToService" = "ec2.amazonaws.com" } }
      },
      {
        Sid    = "LaunchQaInstance"
        Effect = "Allow"
        Action = "ec2:RunInstances"
        Resource = [
          "arn:aws:ec2:ap-southeast-2::image/ami-062900c135ab91582",
          "arn:aws:ec2:ap-southeast-2:320013858432:subnet/subnet-0532e618a85238b9e",
          "arn:aws:ec2:ap-southeast-2:320013858432:security-group/*",
          "arn:aws:ec2:ap-southeast-2:320013858432:network-interface/*",
          "arn:aws:ec2:ap-southeast-2:320013858432:instance/*",
          "arn:aws:ec2:ap-southeast-2:320013858432:volume/*"
        ]
        Condition = { StringEqualsIfExists = { "ec2:InstanceType" = "t3.small" } }
      },
      {
        Sid      = "CreateQaSecurityGroups"
        Effect   = "Allow"
        Action   = "ec2:CreateSecurityGroup"
        Resource = "arn:aws:ec2:ap-southeast-2:320013858432:vpc/vpc-081525b425eeda552"
      },
      {
        Sid       = "CreateNamedQaSecurityGroups"
        Effect    = "Allow"
        Action    = "ec2:CreateSecurityGroup"
        Resource  = "arn:aws:ec2:ap-southeast-2:320013858432:security-group/*"
        Condition = { StringEquals = { "aws:RequestTag/Name" = ["citanz-qa-cloudfront-https", "citanz-qa-cloudfront-acme"] } }
      },
      {
        Sid       = "ManageQaSecurityGroupRules"
        Effect    = "Allow"
        Action    = ["ec2:AuthorizeSecurityGroupIngress", "ec2:AuthorizeSecurityGroupEgress", "ec2:RevokeSecurityGroupEgress"]
        Resource  = "arn:aws:ec2:ap-southeast-2:320013858432:security-group/*"
        Condition = { StringEquals = { "aws:ResourceTag/Name" = ["citanz-qa-cloudfront-https", "citanz-qa-cloudfront-acme"] } }
      },
      {
        Sid       = "TagNamedQaResources"
        Effect    = "Allow"
        Action    = "ec2:CreateTags"
        Resource  = ["arn:aws:ec2:ap-southeast-2:320013858432:instance/*", "arn:aws:ec2:ap-southeast-2:320013858432:volume/*", "arn:aws:ec2:ap-southeast-2:320013858432:security-group/*", "arn:aws:ec2:ap-southeast-2:320013858432:elastic-ip/*"]
        Condition = { StringEquals = { "aws:RequestTag/Name" = ["citanz-qa", "citanz-qa-cloudfront-https", "citanz-qa-cloudfront-acme"] } }
      },
      {
        Sid       = "AllocateQaEip"
        Effect    = "Allow"
        Action    = "ec2:AllocateAddress"
        Resource  = "*"
        Condition = { StringEquals = { "aws:RequestedRegion" = "ap-southeast-2", "aws:RequestTag/Name" = "citanz-qa" } }
      },
      {
        Sid       = "AssociateQaAddress"
        Effect    = "Allow"
        Action    = "ec2:AssociateAddress"
        Resource  = ["arn:aws:ec2:ap-southeast-2:320013858432:elastic-ip/*", "arn:aws:ec2:ap-southeast-2:320013858432:network-interface/*", "arn:aws:ec2:ap-southeast-2:320013858432:instance/*"]
        Condition = { StringEqualsIfExists = { "aws:ResourceTag/Name" = "citanz-qa" } }
      },
      { Sid = "RequestQaCertificate", Effect = "Allow", Action = "acm:RequestCertificate", Resource = "*", Condition = { "ForAllValues:StringEquals" = { "acm:DomainNames" = ["qa.nonprod.cita.org.nz"] }, Null = { "acm:DomainNames" = "false" } } },
      { Sid = "TagQaWebAcl", Effect = "Allow", Action = "wafv2:TagResource", Resource = "arn:aws:wafv2:us-east-1:320013858432:global/webacl/citanz-qa-website/*" },
      {
        Sid      = "CreateQaDnsRecords"
        Effect   = "Allow"
        Action   = "route53:ChangeResourceRecordSets"
        Resource = "arn:aws:route53:::hostedzone/Z06411286AKZ7IJ3IEXY"
        Condition = {
          "ForAllValues:StringLike" = { "route53:ChangeResourceRecordSetsNormalizedRecordNames" = ["qa.nonprod.cita.org.nz", "origin.qa.nonprod.cita.org.nz", "_*.qa.nonprod.cita.org.nz"] }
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

resource "aws_iam_role_policy_attachment" "github_terraform_qa_create" {
  role       = aws_iam_role.github_terraform["apply"].name
  policy_arn = aws_iam_policy.github_terraform_qa_create.arn
}
