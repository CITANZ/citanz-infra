resource "aws_route53_record" "website_apex" {
  for_each = toset(["A", "AAAA"])
  zone_id  = data.aws_route53_zone.prod.zone_id
  name     = "cita.org.nz"
  type     = each.value

  alias {
    name                   = aws_cloudfront_distribution.prod.domain_name
    zone_id                = aws_cloudfront_distribution.prod.hosted_zone_id
    evaluate_target_health = false
  }
}
