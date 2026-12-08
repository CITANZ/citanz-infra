resource "aws_iam_role" "github_terraform" {
  for_each = local.terraform_workflows

  name = "citanz-infra-nonprod-${each.key}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Federated = module.foundation.github_oidc_provider_arn }
      Action    = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud"              = "sts.amazonaws.com"
          "token.actions.githubusercontent.com:sub"              = local.terraform_role_subject
          "token.actions.githubusercontent.com:ref"              = "refs/heads/main"
          "token.actions.githubusercontent.com:job_workflow_ref" = each.value
        }
      }
    }]
  })
  tags = { Purpose = "Terraform${title(each.key)}" }
}

# These roles initially support read-only discovery and state-only imports.
# AWS infrastructure write permissions must be separately designed and reviewed.
resource "aws_iam_role_policy" "github_terraform" {
  for_each = aws_iam_role.github_terraform

  name = "terraform-${each.key}"
  role = each.value.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat([
      {
        Sid      = "DiscoverExistingInfrastructure"
        Effect   = "Allow"
        Action   = ["ec2:Describe*", "route53:GetHostedZone", "route53:ListResourceRecordSets", "route53:ListHostedZones", "route53:ListHostedZonesByName", "route53:GetChange", "cloudformation:ListStackResources"]
        Resource = "*"
      },
      {
        Sid      = "ReadWebsiteRole"
        Effect   = "Allow"
        Action   = ["iam:GetRole", "iam:ListRolePolicies", "iam:GetRolePolicy", "iam:ListAttachedRolePolicies", "iam:ListInstanceProfilesForRole", "iam:ListRoleTags"]
        Resource = "arn:aws:iam::320013858432:role/citanz-dev-ec2"
      },
      {
        Sid      = "ReadWebsiteInstanceProfile"
        Effect   = "Allow"
        Action   = ["iam:GetInstanceProfile", "iam:ListInstanceProfileTags"]
        Resource = "arn:aws:iam::320013858432:instance-profile/citanz-dev-ec2"
      },
      {
        Sid      = "ReadWebsiteZoneTags"
        Effect   = "Allow"
        Action   = ["route53:ListTagsForResource"]
        Resource = "arn:aws:route53:::hostedzone/Z08755273IMSLT13G5UZ"
      },
      {
        Sid       = "ListStatePrefixes"
        Effect    = "Allow"
        Action    = ["s3:ListBucket"]
        Resource  = module.foundation.infra_bucket_arn
        Condition = { StringLike = { "s3:prefix" = ["network/*"] } }
      },
      {
        Sid      = "ReadState"
        Effect   = "Allow"
        Action   = ["s3:GetObject"]
        Resource = [for key in local.terraform_state_keys : "${module.foundation.infra_bucket_arn}/${key}"]
      },
      {
        Sid      = "ManageStateLocks"
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
        Resource = [for key in local.terraform_state_keys : "${module.foundation.infra_bucket_arn}/${key}.tflock"]
      }
      ], each.key == "apply" ? [{
        Sid      = "WriteState"
        Effect   = "Allow"
        Action   = ["s3:PutObject"]
        Resource = [for key in local.terraform_state_keys : "${module.foundation.infra_bucket_arn}/${key}"]
    }] : [])
  })
}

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

# Temporary permissions for the reviewed NONPROD QA instance deployment.
resource "aws_iam_role_policy" "github_terraform_qa_read" {
  for_each = aws_iam_role.github_terraform
  name     = "read-qa-website-identity"
  role     = each.value.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["iam:GetRole", "iam:ListRolePolicies", "iam:GetRolePolicy", "iam:ListAttachedRolePolicies", "iam:ListInstanceProfilesForRole", "iam:ListRoleTags"]
        Resource = "arn:aws:iam::320013858432:role/citanz-qa-ec2"
      },
      {
        Effect   = "Allow"
        Action   = ["iam:GetInstanceProfile", "iam:ListInstanceProfileTags"]
        Resource = "arn:aws:iam::320013858432:instance-profile/citanz-qa-ec2"
      }
    ]
  })
}

resource "aws_iam_role_policy" "github_terraform_qa_apply" {
  name = "create-qa-website"
  role = aws_iam_role.github_terraform["apply"].id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "CreateQaRole"
        Effect   = "Allow"
        Action   = ["iam:CreateRole", "iam:TagRole", "iam:PutRolePolicy"]
        Resource = "arn:aws:iam::320013858432:role/citanz-qa-ec2"
      },
      {
        Sid       = "AttachSsmPolicy"
        Effect    = "Allow"
        Action    = "iam:AttachRolePolicy"
        Resource  = "arn:aws:iam::320013858432:role/citanz-qa-ec2"
        Condition = { ArnEquals = { "iam:PolicyARN" = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore" } }
      },
      {
        Sid      = "CreateQaProfile"
        Effect   = "Allow"
        Action   = ["iam:CreateInstanceProfile", "iam:AddRoleToInstanceProfile"]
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
          "arn:aws:ec2:ap-southeast-2:320013858432:security-group/sg-08ae9e4b30fc41bca",
          "arn:aws:ec2:ap-southeast-2:320013858432:instance/*",
          "arn:aws:ec2:ap-southeast-2:320013858432:volume/*",
          "arn:aws:ec2:ap-southeast-2:320013858432:network-interface/*"
        ]
      },
      {
        Sid       = "TagQaComputeOnCreation"
        Effect    = "Allow"
        Action    = "ec2:CreateTags"
        Resource  = "*"
        Condition = { StringEquals = { "ec2:CreateAction" = ["RunInstances", "AllocateAddress"] } }
      },
      {
        Sid      = "ConfigureQaInstance"
        Effect   = "Allow"
        Action   = ["ec2:ModifyInstanceCreditSpecification", "ec2:AssociateAddress"]
        Resource = ["arn:aws:ec2:ap-southeast-2:320013858432:instance/*", "arn:aws:ec2:ap-southeast-2:320013858432:network-interface/*", "arn:aws:ec2:ap-southeast-2:320013858432:elastic-ip/*"]
      },
      {
        Sid      = "AllocateQaAddress"
        Effect   = "Allow"
        Action   = "ec2:AllocateAddress"
        Resource = "*"
      },
      {
        Sid      = "CreateQaDnsRecord"
        Effect   = "Allow"
        Action   = "route53:ChangeResourceRecordSets"
        Resource = "arn:aws:route53:::hostedzone/Z08755273IMSLT13G5UZ"
        Condition = {
          "ForAllValues:StringEquals" = {
            "route53:ChangeResourceRecordSetsNormalizedRecordNames" = ["qa.dev.cita.org.nz"]
            "route53:ChangeResourceRecordSetsRecordTypes"           = ["A"]
            "route53:ChangeResourceRecordSetsActions"               = ["CREATE"]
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
