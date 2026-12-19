# Prepare the final hostnames without changing live DNS or the current distribution.
resource "aws_acm_certificate" "website_cutover" {
  provider                  = aws.edge
  domain_name               = "cita.org.nz"
  subject_alternative_names = ["www.cita.org.nz", "prod.cita.org.nz"]
  validation_method         = "DNS"
  tags                      = merge(local.website_prod_tags, { Name = "citanz-prod-website-cutover" })

  lifecycle {
    create_before_destroy = true
  }
}

# The existing prod.cita.org.nz validation record is already in this state.
resource "aws_route53_record" "website_cutover_validation" {
  for_each = {
    for option in aws_acm_certificate.website_cutover.domain_validation_options :
    option.domain_name => option if option.domain_name != local.prod_domain
  }

  zone_id = data.aws_route53_zone.prod.zone_id
  name    = each.value.resource_record_name
  type    = each.value.resource_record_type
  records = [each.value.resource_record_value]
  ttl     = 300
}

resource "aws_acm_certificate_validation" "website_cutover" {
  provider        = aws.edge
  certificate_arn = aws_acm_certificate.website_cutover.arn
  validation_record_fqdns = concat(
    [aws_route53_record.prod_validation.fqdn],
    [for record in aws_route53_record.website_cutover_validation : record.fqdn]
  )
}

output "website_cutover_certificate_arn" {
  value = aws_acm_certificate.website_cutover.arn
}
