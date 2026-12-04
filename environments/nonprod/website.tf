import {
  to = aws_security_group.website
  id = "sg-08ae9e4b30fc41bca"
}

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

import {
  to = aws_instance.website
  id = "i-06b5c2c7c5f4a163c"
}

resource "aws_instance" "website" {
  ami                    = "ami-062900c135ab91582"
  instance_type          = "t3.small"
  subnet_id              = aws_subnet.website_public_2a.id
  private_ip             = "10.20.0.40"
  vpc_security_group_ids = [aws_security_group.website.id]
  iam_instance_profile   = aws_iam_instance_profile.website.name

  credit_specification {
    cpu_credits = "standard"
  }
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
  }
  root_block_device {
    volume_size           = 20
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
    iops                  = 3000
    throughput            = 125
  }
  tags = {
    Name        = "citanz-dev"
    Environment = "nonprod"
    Project     = "citanz"
    ManagedBy   = "cloudformation"
  }
  lifecycle {
    prevent_destroy = true
    # Preserve existing launch-time initialization until safely migrated.
    ignore_changes = [user_data, user_data_base64]
  }
}

import {
  to = aws_eip.website
  id = "eipalloc-0348ff8807dca7ad2"
}

resource "aws_eip" "website" {
  domain   = "vpc"
  instance = aws_instance.website.id
  tags = {
    Name        = "citanz-dev"
    Environment = "nonprod"
    Project     = "citanz"
  }
  lifecycle {
    prevent_destroy = true
  }
}

import {
  to = aws_route53_record.website
  id = "Z08755273IMSLT13G5UZ_dev.cita.org.nz_A"
}

resource "aws_route53_record" "website" {
  zone_id = aws_route53_zone.dev.zone_id
  name    = "dev.cita.org.nz"
  type    = "A"
  ttl     = 300
  records = [aws_eip.website.public_ip]
  lifecycle {
    prevent_destroy = true
  }
}
