terraform {
  required_version = ">= 1.10.0, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
    bucket              = "citanz-nonprod-infra-tfstate-320013858432"
    key                 = "network/terraform.tfstate"
    region              = "ap-southeast-2"
    encrypt             = true
    use_lockfile        = true
    allowed_account_ids = ["320013858432"]
  }
}

provider "aws" {
  region              = "ap-southeast-2"
  allowed_account_ids = ["320013858432"]
}

# Import is only a proposed plan until CloudFormation relinquishes ownership.
import {
  to = aws_vpc.shared
  id = "vpc-081525b425eeda552"
}

resource "aws_vpc" "shared" {
  cidr_block           = "10.20.0.0/24"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "citanz-nonprod-shared-vpc"
    Environment = "nonprod"
    Project     = "citanz"
  }

  lifecycle {
    prevent_destroy = true
  }
}

import {
  to = aws_subnet.website_public_2a
  id = "subnet-0532e618a85238b9e"
}

resource "aws_subnet" "website_public_2a" {
  vpc_id                  = aws_vpc.shared.id
  cidr_block              = "10.20.0.0/24"
  availability_zone       = "ap-southeast-2a"
  map_public_ip_on_launch = true

  tags = {
    Name        = "citanz-nonprod-website-public-subnet-2a"
    Environment = "nonprod"
    Project     = "citanz"
  }

  lifecycle {
    prevent_destroy = true
  }
}

output "vpc_id" {
  value = aws_vpc.shared.id
}

output "website_public_subnet_id" {
  value = aws_subnet.website_public_2a.id
}

import {
  to = aws_internet_gateway.shared
  id = "igw-0768ed5fea519f9da"
}

resource "aws_internet_gateway" "shared" {
  vpc_id = aws_vpc.shared.id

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
  to = aws_route_table.public
  id = "rtb-07ad9900d844975d9"
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.shared.id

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
  to = aws_route.public_internet
  id = "rtb-07ad9900d844975d9_0.0.0.0/0"
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.shared.id
}

import {
  to = aws_route_table_association.website_public_2a
  id = "subnet-0532e618a85238b9e/rtb-07ad9900d844975d9"
}

resource "aws_route_table_association" "website_public_2a" {
  subnet_id      = aws_subnet.website_public_2a.id
  route_table_id = aws_route_table.public.id
}

import {
  to = aws_vpc_endpoint.s3
  id = "vpce-0fd942b4c10c71811"
}

resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.shared.id
  service_name      = "com.amazonaws.ap-southeast-2.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.public.id]

  tags = {
    Environment = "nonprod"
    Project     = "citanz"
  }

  lifecycle {
    prevent_destroy = true
  }
}
