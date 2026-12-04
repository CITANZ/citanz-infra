import {
  to = aws_iam_role.website
  id = "citanz-dev-ec2"
}

resource "aws_iam_role" "website" {
  name                 = "citanz-dev-ec2"
  description          = "citanz dev EC2 instance role, Session Manager access and no SSH"
  max_session_duration = 3600
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "ec2.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
  tags = { Project = "citanz", Environment = "nonprod", ManagedBy = "cloudformation" }
  lifecycle {
    prevent_destroy = true
  }
}

import {
  to = aws_iam_instance_profile.website
  id = "citanz-dev-ec2"
}

resource "aws_iam_instance_profile" "website" {
  name = "citanz-dev-ec2"
  role = aws_iam_role.website.name
  lifecycle {
    prevent_destroy = true
  }
}

import {
  to = aws_iam_role_policy_attachment.website_ssm
  id = "citanz-dev-ec2/arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy_attachment" "website_ssm" {
  role       = aws_iam_role.website.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

locals {
  website_parameter_arns = [
    "arn:aws:ssm:ap-southeast-2:320013858432:parameter/citanz/dev",
    "arn:aws:ssm:ap-southeast-2:320013858432:parameter/citanz/dev/*"
  ]
  website_inline_policies = {
    s3-db-storage = { Version = "2012-10-17", Statement = [
      { Sid = "ListBucket", Effect = "Allow", Action = "s3:ListBucket", Resource = "arn:aws:s3:::cita-assets-db-storage" },
      { Sid = "ReadAllObjects", Effect = "Allow", Action = "s3:GetObject", Resource = "arn:aws:s3:::cita-assets-db-storage/*" },
      { Sid = "WriteDesensitisedOnly", Effect = "Allow", Action = ["s3:PutObject", "s3:AbortMultipartUpload"], Resource = "arn:aws:s3:::cita-assets-db-storage/desensitised/*" }
    ] }
    ses-send = { Version = "2012-10-17", Statement = [
      { Sid = "SendFromDevDomainOnly", Effect = "Allow", Action = ["ses:SendEmail", "ses:SendRawEmail"], Resource = "arn:aws:ses:ap-southeast-2:320013858432:identity/*", Condition = { StringLike = { "ses:FromAddress" = "*@dev.cita.org.nz" } } }
    ] }
    ssm-parameters = { Version = "2012-10-17", Statement = [
      { Sid = "ReadDevParameters", Effect = "Allow", Action = ["ssm:GetParameter", "ssm:GetParameters", "ssm:GetParametersByPath"], Resource = local.website_parameter_arns },
      { Sid = "DenyOtherParameters", Effect = "Deny", Action = "ssm:GetParameter*", NotResource = local.website_parameter_arns }
    ] }
  }
}

import {
  for_each = local.website_inline_policies
  to       = aws_iam_role_policy.website[each.key]
  id       = "citanz-dev-ec2:${each.key}"
}

resource "aws_iam_role_policy" "website" {
  for_each = local.website_inline_policies
  name     = each.key
  role     = aws_iam_role.website.name
  policy   = jsonencode(each.value)
}
