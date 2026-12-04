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
    key                 = "workloads/citanz-dev-existing/terraform.tfstate"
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

# Phase 1 of the NONPROD root migration: remove state bindings without
# destroying the real website resources. Import into the network-backed root
# only after this operation has completed successfully.

removed {
  from = aws_security_group.website
  lifecycle {
    destroy = false
  }
}

removed {
  from = aws_instance.website
  lifecycle {
    destroy = false
  }
}

removed {
  from = aws_eip.website
  lifecycle {
    destroy = false
  }
}

removed {
  from = aws_route53_record.website
  lifecycle {
    destroy = false
  }
}
