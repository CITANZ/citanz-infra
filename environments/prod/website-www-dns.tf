# Import the existing www CNAME and direct it to the production distribution.
# The zone apex remains unchanged.
import {
  to = aws_route53_record.website_www
  id = "Z06651692FXTUTNSM071K_www.cita.org.nz_CNAME"
}

resource "aws_route53_record" "website_www" {
  zone_id = data.aws_route53_zone.prod.zone_id
  name    = "www.cita.org.nz"
  type    = "CNAME"
  ttl     = 300
  records = [aws_cloudfront_distribution.prod.domain_name]
}
