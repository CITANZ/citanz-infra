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

resource "aws_iam_instance_profile" "website" {
  name = "citanz-dev-ec2"
  role = aws_iam_role.website.name
  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_iam_role_policy_attachment" "website_ssm" {
  role       = aws_iam_role.website.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy" "website" {
  for_each = local.website_inline_policies
  name     = each.key
  role     = aws_iam_role.website.name
  policy   = jsonencode(each.value)
}
