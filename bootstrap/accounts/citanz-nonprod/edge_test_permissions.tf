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
