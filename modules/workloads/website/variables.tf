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

# Non-secret values only: EC2 user data and these host files are not secret stores.
variable "host_environment" {
  type    = map(string)
  default = {}

  validation {
    condition = alltrue([
      for key, value in var.host_environment :
      can(regex("^[A-Z][A-Z0-9_]*$", key)) && can(regex("^[A-Za-z0-9_./-]+$", value))
    ])
    error_message = "Host environment keys must be uppercase identifiers and values must contain only letters, numbers, _, ., / or -."
  }
}
