resource "aws_security_group" "website" {
  name        = "citanz-dev-ec2-SecurityGroup-ubl6v2Bq1juZ"
  description = "citanz dev EC2 - web in, all outbound"
  vpc_id      = aws_vpc.shared.id

  ingress {
    description = "http - cert challenge and redirect"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description = "https"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    description = "all outbound - packages, images, AWS APIs, mail"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name        = "citanz-dev"
    Environment = "nonprod"
    Project     = "citanz"
  }
  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_route53_record" "website" {
  zone_id = aws_route53_zone.dev.zone_id
  name    = "dev.cita.org.nz"
  type    = "A"
  ttl     = 300
  records = [module.website.eip_public_ip]
  lifecycle {
    prevent_destroy = true
  }
}
