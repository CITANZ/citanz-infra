module "website_qa" {
  source = "../../modules/workloads/website"

  subnet_id          = aws_subnet.website_public_2a.id
  security_group_ids = [aws_security_group.website.id]
  ami_id             = "ami-062900c135ab91582"
  instance_type      = "t3.small"
  private_ip         = null
  instance_tags      = local.website_qa_tags
  eip_tags           = local.website_qa_tags

  instance_role_name    = "citanz-qa-ec2"
  instance_profile_name = "citanz-qa-ec2"
  aws_account_id        = "320013858432"
  aws_region            = "ap-southeast-2"
  # Match the existing DEV instance's permissions during initial deployment testing.
  parameter_path     = "/citanz/dev"
  assets_bucket_name = "cita-assets-db-storage"
  s3_write_prefix    = "desensitised"
  ses_sender_domain  = "dev.cita.org.nz"
  role_tags          = local.website_qa_tags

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
  zone_id = aws_route53_zone.dev.zone_id
  name    = "qa.dev.cita.org.nz"
  type    = "A"
  ttl     = 300
  records = [module.website_qa.eip_public_ip]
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
