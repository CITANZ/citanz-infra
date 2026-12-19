# The zone apex remains unchanged.
resource "aws_route53_record" "website_www" {
  zone_id = data.aws_route53_zone.prod.zone_id
  name    = "www.cita.org.nz"
  type    = "CNAME"
  ttl     = 300
  records = [aws_cloudfront_distribution.prod.domain_name]
}
