locals {
  prod_domain        = "prod.cita.org.nz"
  prod_origin_domain = "origin.prod.cita.org.nz"
  prod_managed_rules = {
    ip-reputation = { priority = 10, name = "AWSManagedRulesAmazonIpReputationList" }
    common        = { priority = 20, name = "AWSManagedRulesCommonRuleSet" }
    bad-inputs    = { priority = 30, name = "AWSManagedRulesKnownBadInputsRuleSet" }
    php           = { priority = 40, name = "AWSManagedRulesPHPRuleSet" }
  }
}

data "aws_route53_zone" "prod" {
  zone_id = "Z06651692FXTUTNSM071K"
}

resource "aws_acm_certificate" "prod" {
  provider          = aws.edge
  domain_name       = local.prod_domain
  validation_method = "DNS"
  tags              = local.website_prod_tags
  lifecycle { create_before_destroy = true }
}

resource "aws_route53_record" "prod_validation" {
  zone_id = data.aws_route53_zone.prod.zone_id
  name    = tolist(aws_acm_certificate.prod.domain_validation_options)[0].resource_record_name
  type    = tolist(aws_acm_certificate.prod.domain_validation_options)[0].resource_record_type
  records = [tolist(aws_acm_certificate.prod.domain_validation_options)[0].resource_record_value]
  ttl     = 300
}

resource "aws_acm_certificate_validation" "prod" {
  provider                = aws.edge
  certificate_arn         = aws_acm_certificate.prod.arn
  validation_record_fqdns = [aws_route53_record.prod_validation.fqdn]
}

resource "aws_wafv2_web_acl" "prod" {
  provider = aws.edge
  name     = "citanz-prod-website"
  scope    = "CLOUDFRONT"
  default_action {
    allow {}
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
      metric_name                = "prod-rate-limit-observe"
      sampled_requests_enabled   = false
    }
  }

  dynamic "rule" {
    for_each = local.prod_managed_rules
    content {
      name     = "prod-aws-${rule.key}"
      priority = rule.value.priority
      # Observe the group result; this does not count every individual rule.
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
        metric_name                = "prod-aws-${rule.key}"
        sampled_requests_enabled   = false
      }
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "citanz-prod-website"
    sampled_requests_enabled   = false
  }
  tags = local.website_prod_tags
}

resource "aws_cloudfront_response_headers_policy" "prod" {
  name = "citanz-prod-website-security"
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
      override     = false
    }
    referrer_policy {
      referrer_policy = "strict-origin-when-cross-origin"
      override        = false
    }
  }
}

resource "aws_cloudfront_distribution" "prod" {
  enabled         = true
  comment         = "CITANZ PROD website"
  aliases         = [local.prod_domain, "cita.org.nz", "www.cita.org.nz"]
  is_ipv6_enabled = true
  http_version    = "http2and3"
  price_class     = "PriceClass_All"
  web_acl_id      = aws_wafv2_web_acl.prod.arn

  origin {
    domain_name = local.prod_origin_domain
    origin_id   = "prod-https"
    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "https-only"
      origin_ssl_protocols   = ["TLSv1.2"]
      origin_read_timeout    = 60
    }
  }
  origin {
    domain_name = local.prod_origin_domain
    origin_id   = "prod-http-acme"
    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "http-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }
  default_cache_behavior {
    target_origin_id           = "prod-https"
    viewer_protocol_policy     = "redirect-to-https"
    allowed_methods            = ["GET", "HEAD", "OPTIONS", "PUT", "PATCH", "POST", "DELETE"]
    cached_methods             = ["GET", "HEAD"]
    cache_policy_id            = "4135ea2d-6df8-44a3-9df3-4b5a84be39ad" # CachingDisabled
    origin_request_policy_id   = "216adef6-5c7f-47e4-b989-5492eafa07d3" # AllViewer
    response_headers_policy_id = aws_cloudfront_response_headers_policy.prod.id
    compress                   = true
    function_association {
      event_type   = "viewer-request"
      function_arn = aws_cloudfront_function.website_apex_redirect.arn
    }
  }
  ordered_cache_behavior {
    path_pattern             = "/.well-known/acme-challenge/*"
    target_origin_id         = "prod-http-acme"
    viewer_protocol_policy   = "allow-all"
    allowed_methods          = ["GET", "HEAD"]
    cached_methods           = ["GET", "HEAD"]
    cache_policy_id          = "4135ea2d-6df8-44a3-9df3-4b5a84be39ad"
    origin_request_policy_id = "216adef6-5c7f-47e4-b989-5492eafa07d3"
    function_association {
      event_type   = "viewer-request"
      function_arn = aws_cloudfront_function.website_apex_redirect.arn
    }
  }
  restrictions {
    geo_restriction { restriction_type = "none" }
  }
  viewer_certificate {
    acm_certificate_arn      = aws_acm_certificate_validation.website_cutover.certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }
  # Ensure the origin exists in public DNS before CloudFront validates it.
  depends_on = [aws_route53_record.website_prod]
  tags       = local.website_prod_tags
}

resource "aws_route53_record" "prod_cloudfront" {
  for_each = toset(["A", "AAAA"])
  zone_id  = data.aws_route53_zone.prod.zone_id
  name     = local.prod_domain
  type     = each.value
  alias {
    name                   = aws_cloudfront_distribution.prod.domain_name
    zone_id                = aws_cloudfront_distribution.prod.hosted_zone_id
    evaluate_target_health = false
  }
}

output "prod_website_url" { value = "https://${local.prod_domain}" }
