output "instance_profile_name" {
  value = aws_iam_instance_profile.website.name
}

output "instance_role_arn" {
  value = aws_iam_role.website.arn
}
