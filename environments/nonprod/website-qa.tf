module "website_qa" {
  source = "../../modules/workloads/website"

  subnet_id          = aws_subnet.website_public_2a.id
  security_group_ids = [aws_security_group.qa_https.id, aws_security_group.qa_acme.id]
  ami_id             = "ami-062900c135ab91582"
  instance_type      = "t3.small"
  private_ip         = null
  instance_tags      = local.website_qa_tags
  eip_tags           = local.website_qa_tags

  instance_role_name    = "citanz-qa-ec2"
  instance_profile_name = "citanz-qa-ec2"
  aws_account_id        = "320013858432"
  aws_region            = "ap-southeast-2"
  parameter_path        = "/citanz/qa/website/citanz-qa"
  assets_bucket_name    = "cita-assets-db-storage"
  s3_write_prefix       = "desensitised"
  ses_sender_domain     = "dev.cita.org.nz"
  role_tags             = local.website_qa_tags

  user_data = <<-SCRIPT
    #!/bin/bash
    set -euo pipefail
    dnf install -y git docker
    systemctl enable --now docker
    compose_tmp=$(mktemp)
    trap 'rm -f "$compose_tmp"' EXIT
    curl -fsSL -o "$compose_tmp" https://github.com/docker/compose/releases/download/v2.27.0/docker-compose-linux-x86_64
    echo "f3ba3bf1e4ab18e96c2d36526a075a02a78fb5f8e80d3e3ca9c5bf256d81d0a0  $compose_tmp" | sha256sum -c -
    install -D -m 0755 "$compose_tmp" /usr/local/lib/docker/cli-plugins/docker-compose
    docker compose version
  SCRIPT
}

resource "aws_route53_record" "website_qa" {
  zone_id = data.aws_route53_zone.qa.zone_id
  name    = "origin.qa.nonprod.cita.org.nz"
  type    = "A"
  ttl     = 300
  records = [module.website_qa.eip_public_ip]
}

data "aws_ec2_managed_prefix_list" "cloudfront_origin" {
  name = "com.amazonaws.global.cloudfront.origin-facing"
}

# Each CloudFront prefix-list reference consumes 55 security-group rules in
# this region, so HTTPS and the HTTP-01 challenge use separate groups.
resource "aws_security_group" "qa_https" {
  name        = "citanz-qa-cloudfront-https"
  description = "QA HTTPS from CloudFront origin-facing addresses"
  vpc_id      = aws_vpc.shared.id

  ingress {
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    prefix_list_ids = [data.aws_ec2_managed_prefix_list.cloudfront_origin.id]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = merge(local.website_qa_tags, { Name = "citanz-qa-cloudfront-https" })
}

resource "aws_security_group" "qa_acme" {
  name        = "citanz-qa-cloudfront-acme"
  description = "QA HTTP from CloudFront for ACME HTTP-01"
  vpc_id      = aws_vpc.shared.id

  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    prefix_list_ids = [data.aws_ec2_managed_prefix_list.cloudfront_origin.id]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = merge(local.website_qa_tags, { Name = "citanz-qa-cloudfront-acme" })
}

locals {
  website_qa_tags = {
    Name        = "citanz-qa"
    Environment = "qa"
    ManagedBy   = "terraform.citanz-infra"
    Project     = "CITA Website"
  }
}

output "website_qa_instance_id" {
  value = module.website_qa.instance_id
}

output "website_qa_public_ip" {
  value = module.website_qa.eip_public_ip
}
