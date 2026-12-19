resource "aws_cloudfront_function" "website_apex_redirect" {
  name    = "citanz-prod-apex-to-www"
  runtime = "cloudfront-js-2.0"
  comment = "Redirect cita.org.nz to the canonical www website"
  publish = true
  code    = file("${path.module}/functions/apex-to-www.js")
}
