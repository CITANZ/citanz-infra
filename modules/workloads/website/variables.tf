variable "instance_role_name" { type = string }
variable "instance_profile_name" { type = string }
variable "aws_account_id" { type = string }
variable "aws_region" { type = string }
variable "parameter_path" { type = string }
variable "assets_bucket_name" {
  type    = string
  default = null
}
variable "s3_write_prefix" { type = string }
variable "ses_sender_domain" {
  type    = string
  default = null
}
variable "ses_configuration_set_name" {
  type    = string
  default = null
}
variable "role_tags" { type = map(string) }

variable "subnet_id" { type = string }
variable "security_group_ids" { type = list(string) }
variable "ami_id" { type = string }
variable "instance_type" { type = string }
variable "private_ip" { type = string }
variable "instance_tags" { type = map(string) }
variable "eip_tags" { type = map(string) }

variable "detailed_monitoring" {
  type    = bool
  default = false
}

variable "user_data" {
  type    = string
  default = null
}
