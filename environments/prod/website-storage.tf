locals {
  website_assets_bucket_name = "citanz-prod-assets-db-storage"
}

resource "aws_s3_bucket" "website_assets" {
  bucket        = local.website_assets_bucket_name
  force_destroy = false
  tags          = local.website_prod_tags
  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket_public_access_block" "website_assets" {
  bucket                  = aws_s3_bucket.website_assets.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "website_assets" {
  bucket = aws_s3_bucket.website_assets.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "website_assets" {
  bucket = aws_s3_bucket.website_assets.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
