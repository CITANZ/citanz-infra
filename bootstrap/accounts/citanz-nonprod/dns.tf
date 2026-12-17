resource "aws_route53_zone" "nonprod" {
  name    = "nonprod.cita.org.nz"
  comment = "Public DNS zone for NONPROD workloads"

  tags = {
    Name             = "nonprod.cita.org.nz"
    Purpose          = "NonproductionDNS"
    EnvironmentClass = "nonprod"
  }

  lifecycle {
    prevent_destroy = true
  }
}
