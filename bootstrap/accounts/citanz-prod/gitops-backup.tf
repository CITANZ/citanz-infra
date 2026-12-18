resource "aws_iam_role_policy" "website_backup_bucket" {
  name = "manage-prod-website-backup-bucket"
  role = aws_iam_role.github_terraform["apply"].name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "s3:CreateBucket", "s3:PutBucketTagging", "s3:PutBucketPublicAccessBlock",
        "s3:PutBucketVersioning", "s3:PutEncryptionConfiguration"
      ]
      Resource = "arn:aws:s3:::citanz-prod-backups-172346499757"
    }]
  })
}
