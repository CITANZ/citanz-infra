resource "aws_vpc" "shared" {
  cidr_block           = "10.200.1.0/24"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "citanz-prod-shared-vpc"
    Environment = "prod"
    Project     = "citanz"
  }

  lifecycle {
    prevent_destroy = true
  }
}

output "shared_vpc_id" {
  value = aws_vpc.shared.id
}
