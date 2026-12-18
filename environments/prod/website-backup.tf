resource "aws_s3_bucket" "website_backups" {
  bucket        = "citanz-prod-backups-172346499757"
  force_destroy = false
  tags          = merge(local.website_prod_tags, { Name = "citanz-prod-website-backups" })
  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket_public_access_block" "website_backups" {
  bucket                  = aws_s3_bucket.website_backups.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "website_backups" {
  bucket = aws_s3_bucket.website_backups.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "website_backups" {
  bucket = aws_s3_bucket.website_backups.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# The website writes backups but does not need to read or delete them.
resource "aws_iam_role_policy" "website_backup" {
  name = "write-prod-website-backups"
  role = "citanz-prod-ec2"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "WriteBackupObjects"
        Effect   = "Allow"
        Action   = ["s3:PutObject", "s3:AbortMultipartUpload"]
        Resource = ["${aws_s3_bucket.website_backups.arn}/db/*", "${aws_s3_bucket.website_backups.arn}/assets/*"]
      },
      {
        Sid       = "PublishBackupMetric"
        Effect    = "Allow"
        Action    = "cloudwatch:PutMetricData"
        Resource  = "*"
        Condition = { StringEquals = { "cloudwatch:namespace" = "CITANZ" } }
      }
    ]
  })
  depends_on = [module.website_prod]
}

output "website_backup_bucket_name" {
  value = aws_s3_bucket.website_backups.id
}
