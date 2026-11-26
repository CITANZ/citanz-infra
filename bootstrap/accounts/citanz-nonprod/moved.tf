moved {
  from = aws_s3_bucket.state
  to   = module.foundation.aws_s3_bucket.state
}

moved {
  from = aws_s3_bucket_versioning.state
  to   = module.foundation.aws_s3_bucket_versioning.state
}

moved {
  from = aws_s3_bucket_public_access_block.state
  to   = module.foundation.aws_s3_bucket_public_access_block.state
}

moved {
  from = aws_s3_bucket_server_side_encryption_configuration.state
  to   = module.foundation.aws_s3_bucket_server_side_encryption_configuration.state
}

moved {
  from = aws_iam_openid_connect_provider.github
  to   = module.foundation.aws_iam_openid_connect_provider.github
}
