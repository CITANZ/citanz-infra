module "website" {
  source = "../../modules/workloads/website"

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
