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


# Read the QA instance identity during normal Terraform plan and apply runs.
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


# Read access remains after the initial deployment so both Terraform roles can
# refresh these test resources. CloudFront does not support scoping every Get
# operation to a named resource; no CloudFront writes are granted here.
resource "aws_iam_role_policy" "edge_test_read" {
  for_each = aws_iam_role.github_terraform
  name     = "read-nonprod-edge-test"
  role     = each.value.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Effect = "Allow", Action = "ec2:GetManagedPrefixListEntries", Resource = "arn:aws:ec2:ap-southeast-2:aws:prefix-list/pl-b8a742d1" },
      { Effect = "Allow", Action = ["acm:DescribeCertificate", "acm:ListTagsForCertificate"], Resource = "arn:aws:acm:us-east-1:320013858432:certificate/*" },
      { Effect = "Allow", Action = ["cloudfront:GetDistribution", "cloudfront:GetDistributionConfig", "cloudfront:GetOriginAccessControl", "cloudfront:GetOriginAccessControlConfig", "cloudfront:GetResponseHeadersPolicy", "cloudfront:GetResponseHeadersPolicyConfig", "cloudfront:GetVpcOrigin", "cloudfront:ListTagsForResource"], Resource = "*" },
      { Effect = "Allow", Action = ["wafv2:GetWebACL", "wafv2:ListTagsForResource"], Resource = ["arn:aws:wafv2:us-east-1:320013858432:global/webacl/citanz-nonprod-edge-test/*", "arn:aws:wafv2:us-east-1:320013858432:global/webacl/citanz-qa-website/*"] },
      { Effect = "Allow", Action = "route53:ListTagsForResource", Resource = "arn:aws:route53:::hostedzone/Z06411286AKZ7IJ3IEXY" },
      { Effect = "Allow", Action = ["s3:GetAccelerateConfiguration", "s3:GetBucketAcl", "s3:GetBucketCORS", "s3:GetBucketLogging", "s3:GetBucketObjectLockConfiguration", "s3:GetBucketOwnershipControls", "s3:GetBucketPolicy", "s3:GetBucketPublicAccessBlock", "s3:GetBucketRequestPayment", "s3:GetBucketTagging", "s3:GetBucketVersioning", "s3:GetBucketWebsite", "s3:GetEncryptionConfiguration", "s3:GetLifecycleConfiguration", "s3:GetReplicationConfiguration", "s3:ListBucket"], Resource = "arn:aws:s3:::citanz-nonprod-edge-test-320013858432" },
      { Effect = "Allow", Action = ["s3:GetObject", "s3:GetObjectTagging"], Resource = "arn:aws:s3:::citanz-nonprod-edge-test-320013858432/index.html" }
    ]
  })
}
