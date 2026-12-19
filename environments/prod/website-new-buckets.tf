# New empty buckets; the existing storage and backup buckets remain managed.
resource "aws_s3_bucket" "website_storage" {
  bucket        = "citanz-prod-website-storage"
  force_destroy = false
  tags          = local.website_prod_tags

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket" "website_backup" {
  bucket        = "citanz-prod-website-backup"
  force_destroy = false
  tags          = local.website_prod_tags

  lifecycle {
    prevent_destroy = true
  }
}

locals {
  new_website_buckets = {
    storage = aws_s3_bucket.website_storage.id
    backup  = aws_s3_bucket.website_backup.id
  }
}

resource "aws_s3_bucket_public_access_block" "website_new" {
  for_each                = local.new_website_buckets
  bucket                  = each.value
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "website_new" {
  for_each = local.new_website_buckets
  bucket   = each.value
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "website_new" {
  for_each = local.new_website_buckets
  bucket   = each.value
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
