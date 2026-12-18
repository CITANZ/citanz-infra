locals {
  website_alarm_arns = [
    "arn:aws:cloudwatch:ap-southeast-2:172346499757:alarm:citanz-prod-website-system-recovery",
    "arn:aws:cloudwatch:ap-southeast-2:172346499757:alarm:citanz-prod-website-instance-reboot"
  ]
}

resource "aws_iam_role_policy" "website_monitoring_read" {
  for_each = aws_iam_role.github_terraform
  name     = "read-prod-website-monitoring"
  role     = each.value.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Effect = "Allow", Action = "cloudwatch:DescribeAlarms", Resource = "*" },
      { Effect = "Allow", Action = "cloudwatch:ListTagsForResource", Resource = local.website_alarm_arns }
    ]
  })
}

resource "aws_iam_role_policy" "website_monitoring_apply" {
  name = "manage-prod-website-monitoring"
  role = aws_iam_role.github_terraform["apply"].name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Effect = "Allow", Action = ["ec2:MonitorInstances", "ec2:UnmonitorInstances"], Resource = "arn:aws:ec2:ap-southeast-2:172346499757:instance/i-08c512d41206998a4" },
      { Effect = "Allow", Action = ["cloudwatch:PutMetricAlarm", "cloudwatch:DeleteAlarms", "cloudwatch:TagResource", "cloudwatch:UntagResource"], Resource = local.website_alarm_arns },
      {
        Effect    = "Allow"
        Action    = "iam:CreateServiceLinkedRole"
        Resource  = "arn:aws:iam::172346499757:role/aws-service-role/events.amazonaws.com/AWSServiceRoleForCloudWatchEvents*"
        Condition = { StringEquals = { "iam:AWSServiceName" = "events.amazonaws.com" } }
      }
    ]
  })
}
