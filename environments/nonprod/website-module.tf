module "website" {
  source = "../../modules/workloads/website"

  subnet_id          = aws_subnet.website_public_2a.id
  security_group_ids = [aws_security_group.website.id]
  ami_id             = "ami-062900c135ab91582"
  instance_type      = "t3.small"
  private_ip         = "10.20.0.40"
  instance_tags      = { Name = "citanz-dev", Environment = "nonprod", Project = "citanz", ManagedBy = "cloudformation" }
  eip_tags           = { Name = "citanz-dev", Environment = "nonprod", Project = "citanz" }

  instance_role_name    = "citanz-dev-ec2"
  instance_profile_name = "citanz-dev-ec2"
  aws_account_id        = "320013858432"
  aws_region            = "ap-southeast-2"
  parameter_path        = "/citanz/dev"
  assets_bucket_name    = "cita-assets-db-storage"
  s3_write_prefix       = "desensitised"
  ses_sender_domain     = "dev.cita.org.nz"
  role_tags             = { Project = "citanz", Environment = "nonprod", ManagedBy = "cloudformation" }
}
