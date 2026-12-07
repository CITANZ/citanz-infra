output "instance_profile_name" {
  value = aws_iam_instance_profile.website.name
}

output "instance_role_arn" {
  value = aws_iam_role.website.arn
}

output "eip_public_ip" {
  value = aws_eip.website.public_ip
}

output "instance_id" {
  value = aws_instance.website.id
}
