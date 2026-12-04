import {
  to = aws_route53_zone.dev
  id = "Z08755273IMSLT13G5UZ"
}

resource "aws_route53_zone" "dev" {
  name    = "dev.cita.org.nz"
  comment = "Delegated from cita.org.nz (citanz-production). Remove the dev NS record there BEFORE deleting this zone."
  tags    = { Project = "citanz", Environment = "nonprod", ManagedBy = "cloudformation" }

  lifecycle {
    prevent_destroy = true
  }
}
