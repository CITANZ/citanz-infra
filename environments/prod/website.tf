module "website_prod" {
  source = "../../modules/workloads/website"

  subnet_id           = aws_subnet.public_2a.id
  security_group_ids  = [aws_security_group.prod_https.id, aws_security_group.prod_acme.id]
  ami_id              = "ami-062900c135ab91582"
  instance_type       = "t3.small"
  detailed_monitoring = true
  private_ip          = null
  instance_tags       = local.website_prod_tags
  eip_tags            = local.website_prod_tags

  instance_role_name         = "citanz-prod-ec2"
  instance_profile_name      = "citanz-prod-ec2"
  aws_account_id             = "172346499757"
  aws_region                 = "ap-southeast-2"
  parameter_path             = local.website_prod_parameter_path
  assets_bucket_name         = "citanz-prod-website-storage"
  s3_write_prefix            = "desensitised"
  ses_sender_domain          = "cita.org.nz"
  ses_configuration_set_name = "my-first-configuration-set"
  role_tags                  = local.website_prod_tags

  # Non-secret host configuration for newly launched instances.
  host_environment = {
    S3_WEBSITE_STORAGE_BUCKET = aws_s3_bucket.website_storage.id
    S3_WEBSITE_BACKUP_BUCKET  = aws_s3_bucket.website_backup.id
    PARAM_STORE_BASE_PATH     = local.website_prod_parameter_base_path
    PARAM_PATH                = local.website_prod_parameter_path
  }

  user_data = <<-SCRIPT
    #!/bin/bash
    set -euo pipefail
    # The EIP is associated after launch. Wait for outbound connectivity
    # before installing packages, otherwise first boot can fail permanently.
    for attempt in $(seq 1 120); do
      if curl -sS -o /dev/null --connect-timeout 3 https://ssm.ap-southeast-2.amazonaws.com/; then
        break
      fi
      sleep 5
    done
    curl -sS -o /dev/null --connect-timeout 3 https://ssm.ap-southeast-2.amazonaws.com/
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

resource "aws_route53_record" "website_prod" {
  zone_id = data.aws_route53_zone.prod.zone_id
  name    = "origin.prod.cita.org.nz"
  type    = "A"
  ttl     = 300
  records = [module.website_prod.eip_public_ip]
}

data "aws_ec2_managed_prefix_list" "cloudfront_origin" {
  name = "com.amazonaws.global.cloudfront.origin-facing"
}

# Each CloudFront prefix-list reference consumes 55 security-group rules in
# this region, so HTTPS and the HTTP-01 challenge use separate groups.
resource "aws_security_group" "prod_https" {
  name        = "citanz-prod-cloudfront-https"
  description = "PROD HTTPS from CloudFront origin-facing addresses"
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
  tags = merge(local.website_prod_tags, { Name = "citanz-prod-cloudfront-https" })
}

resource "aws_security_group" "prod_acme" {
  name        = "citanz-prod-cloudfront-acme"
  description = "PROD HTTP from CloudFront for ACME HTTP-01"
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
  tags = merge(local.website_prod_tags, { Name = "citanz-prod-cloudfront-acme" })
}

locals {
  website_prod_environment         = "prod"
  website_prod_parameter_base_path = "/citanz/${local.website_prod_environment}"
  website_prod_parameter_path      = "${local.website_prod_parameter_base_path}/website/citanz-${local.website_prod_environment}"
  website_prod_tags = {
    Name        = "citanz-prod"
    Environment = "prod"
    ManagedBy   = "terraform.citanz-infra"
    Project     = "CITA Website"
  }
}

output "website_prod_instance_id" {
  value = module.website_prod.instance_id
}

output "website_prod_public_ip" {
  value = module.website_prod.eip_public_ip
}
