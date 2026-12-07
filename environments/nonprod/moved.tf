moved {
  from = aws_iam_role.website
  to   = module.website.aws_iam_role.website
}

moved {
  from = aws_iam_instance_profile.website
  to   = module.website.aws_iam_instance_profile.website
}

moved {
  from = aws_iam_role_policy_attachment.website_ssm
  to   = module.website.aws_iam_role_policy_attachment.website_ssm
}

moved {
  from = aws_iam_role_policy.website
  to   = module.website.aws_iam_role_policy.website
}
