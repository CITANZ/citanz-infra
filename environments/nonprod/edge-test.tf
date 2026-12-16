locals {
  edge_test_domain      = "edge.nonprod.cita.org.nz"
  edge_test_bucket_name = "citanz-nonprod-edge-test-320013858432"
  edge_test_managed_rules = {
    ip-reputation = { priority = 10, name = "AWSManagedRulesAmazonIpReputationList" }
    common        = { priority = 20, name = "AWSManagedRulesCommonRuleSet" }
    bad-inputs    = { priority = 30, name = "AWSManagedRulesKnownBadInputsRuleSet" }
    php           = { priority = 40, name = "AWSManagedRulesPHPRuleSet" }
  }
}

# The public zone itself belongs to the bootstrap state.
data "aws_route53_zone" "nonprod_edge" {
  zone_id = "Z06411286AKZ7IJ3IEXY"
}

resource "aws_acm_certificate" "edge_test" {
  provider          = aws.edge
  domain_name       = local.edge_test_domain
  validation_method = "DNS"
  tags              = { Name = local.edge_test_domain, Environment = "nonprod", ManagedBy = "terraform.citanz-infra" }
  lifecycle { create_before_destroy = true }
}

resource "aws_route53_record" "edge_test_validation" {
  zone_id = data.aws_route53_zone.nonprod_edge.zone_id
  name    = tolist(aws_acm_certificate.edge_test.domain_validation_options)[0].resource_record_name
  type    = tolist(aws_acm_certificate.edge_test.domain_validation_options)[0].resource_record_type
  records = [tolist(aws_acm_certificate.edge_test.domain_validation_options)[0].resource_record_value]
  ttl     = 300
}

resource "aws_acm_certificate_validation" "edge_test" {
  provider                = aws.edge
  certificate_arn         = aws_acm_certificate.edge_test.arn
  validation_record_fqdns = [aws_route53_record.edge_test_validation.fqdn]
}

resource "aws_s3_bucket" "edge_test" {
  bucket        = local.edge_test_bucket_name
  force_destroy = false
  tags          = { Name = local.edge_test_bucket_name, Environment = "nonprod", ManagedBy = "terraform.citanz-infra" }
}

resource "aws_s3_bucket_public_access_block" "edge_test" {
  bucket                  = aws_s3_bucket.edge_test.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_object" "edge_test" {
  bucket       = aws_s3_bucket.edge_test.id
  key          = "index.html"
  source       = "${path.module}/edge-test/index.html"
  etag         = filemd5("${path.module}/edge-test/index.html")
  content_type = "text/html; charset=utf-8"
}

resource "aws_cloudfront_origin_access_control" "edge_test" {
  name                              = "citanz-nonprod-edge-test"
  description                       = "Private test bucket origin"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_wafv2_web_acl" "edge_test" {
  provider = aws.edge
  name     = "citanz-nonprod-edge-test"
  scope    = "CLOUDFRONT"
  default_action {
    allow {}
  }

  # Deterministic test: requests containing this exact header are blocked.
  rule {
    name     = "block-explicit-test-header"
    priority = 0
    action {
      block {}
    }
    statement {
      byte_match_statement {
        search_string         = "block-me"
        positional_constraint = "EXACTLY"
        field_to_match {
          single_header { name = "x-citanz-waf-test" }
        }
        text_transformation {
          priority = 0
          type     = "NONE"
        }
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "block-explicit-test-header"
      sampled_requests_enabled   = false
    }
  }

  rule {
    name     = "rate-limit-observe"
    priority = 1
    action {
      count {}
    }
    statement {
      rate_based_statement {
        aggregate_key_type    = "IP"
        limit                 = 1000
        evaluation_window_sec = 300
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "rate-limit-observe"
      sampled_requests_enabled   = false
    }
  }

  dynamic "rule" {
    for_each = local.edge_test_managed_rules
    content {
      name     = "aws-${rule.key}"
      priority = rule.value.priority
      # Group-result Count does not change individual rule evaluation: it
      # observes group outcomes, not every possible rule match.
      override_action {
        count {}
      }
      statement {
        managed_rule_group_statement {
          vendor_name = "AWS"
          name        = rule.value.name
        }
      }
      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "aws-${rule.key}"
        sampled_requests_enabled   = false
      }
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "citanz-nonprod-edge-test"
    sampled_requests_enabled   = false
  }
  tags = { Environment = "nonprod", ManagedBy = "terraform.citanz-infra" }
}

resource "aws_cloudfront_response_headers_policy" "edge_test" {
  name = "citanz-nonprod-edge-test-security"
  security_headers_config {
    strict_transport_security {
      access_control_max_age_sec = 31536000
      include_subdomains         = false
      preload                    = false
      override                   = true
    }
    content_type_options { override = true }
    frame_options {
      frame_option = "SAMEORIGIN"
      override     = true
    }
    referrer_policy {
      referrer_policy = "strict-origin-when-cross-origin"
      override        = true
    }
  }
}

resource "aws_cloudfront_distribution" "edge_test" {
  enabled             = true
  comment             = "CITANZ NONPROD isolated edge test"
  default_root_object = "index.html"
  aliases             = [local.edge_test_domain]
  is_ipv6_enabled     = true
  http_version        = "http2and3"
  price_class         = "PriceClass_All"
  web_acl_id          = aws_wafv2_web_acl.edge_test.arn

  origin {
    domain_name              = aws_s3_bucket.edge_test.bucket_regional_domain_name
    origin_id                = "private-s3-test"
    origin_access_control_id = aws_cloudfront_origin_access_control.edge_test.id
  }
  default_cache_behavior {
    target_origin_id           = "private-s3-test"
    viewer_protocol_policy     = "redirect-to-https"
    allowed_methods            = ["GET", "HEAD"]
    cached_methods             = ["GET", "HEAD"]
    cache_policy_id            = "4135ea2d-6df8-44a3-9df3-4b5a84be39ad" # CachingDisabled
    response_headers_policy_id = aws_cloudfront_response_headers_policy.edge_test.id
  }
  restrictions {
    geo_restriction { restriction_type = "none" }
  }
  viewer_certificate {
    acm_certificate_arn      = aws_acm_certificate_validation.edge_test.certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }
  tags = { Environment = "nonprod", ManagedBy = "terraform.citanz-infra" }
}

resource "aws_s3_bucket_policy" "edge_test" {
  bucket = aws_s3_bucket.edge_test.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "AllowOnlyThisCloudFrontDistribution"
      Effect    = "Allow"
      Principal = { Service = "cloudfront.amazonaws.com" }
      Action    = "s3:GetObject"
      Resource  = "${aws_s3_bucket.edge_test.arn}/*"
      Condition = { StringEquals = { "AWS:SourceArn" = aws_cloudfront_distribution.edge_test.arn } }
    }]
  })
  depends_on = [aws_s3_bucket_public_access_block.edge_test]
}

resource "aws_route53_record" "edge_test" {
  for_each = toset(["A", "AAAA"])
  zone_id  = data.aws_route53_zone.nonprod_edge.zone_id
  name     = local.edge_test_domain
  type     = each.value
  alias {
    name                   = aws_cloudfront_distribution.edge_test.domain_name
    zone_id                = aws_cloudfront_distribution.edge_test.hosted_zone_id
    evaluate_target_health = false
  }
}

output "edge_test_url" { value = "https://${local.edge_test_domain}" }
