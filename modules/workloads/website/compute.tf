resource "aws_instance" "website" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  private_ip             = var.private_ip
  vpc_security_group_ids = var.security_group_ids
  iam_instance_profile   = aws_iam_instance_profile.website.name
  user_data = length(var.host_environment) == 0 ? var.user_data : join("\n", [
    "#!/bin/bash",
    "set -euo pipefail",
    local.host_environment_script,
    var.user_data == null ? "" : var.user_data
  ])
  monitoring = var.detailed_monitoring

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
  tags = var.instance_tags
  lifecycle {
    # Temporarily removed for the explicitly requested PROD instance replacement.
    # Restore immediately after the replacement workflow has completed.
    # Preserve existing launch-time initialization until safely migrated.
    ignore_changes = [user_data, user_data_base64]
  }
}

resource "aws_eip" "website" {
  domain   = "vpc"
  instance = aws_instance.website.id
  tags     = var.eip_tags
  lifecycle {
    prevent_destroy = true
  }
}

