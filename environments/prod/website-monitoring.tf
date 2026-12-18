resource "aws_cloudwatch_metric_alarm" "website_system_recovery" {
  alarm_name          = "citanz-prod-website-system-recovery"
  alarm_description   = "Recover the website instance after two failed system status checks."
  namespace           = "AWS/EC2"
  metric_name         = "StatusCheckFailed_System"
  statistic           = "Maximum"
  period              = 60
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = 0
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "missing"
  dimensions          = { InstanceId = module.website_prod.instance_id }
  alarm_actions       = ["arn:aws:automate:ap-southeast-2:ec2:recover"]
  tags                = local.website_prod_tags
}

resource "aws_cloudwatch_metric_alarm" "website_instance_reboot" {
  alarm_name          = "citanz-prod-website-instance-reboot"
  alarm_description   = "Reboot the website instance after three failed instance status checks."
  namespace           = "AWS/EC2"
  metric_name         = "StatusCheckFailed_Instance"
  statistic           = "Maximum"
  period              = 60
  evaluation_periods  = 3
  datapoints_to_alarm = 3
  threshold           = 0
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "missing"
  dimensions          = { InstanceId = module.website_prod.instance_id }
  alarm_actions       = ["arn:aws:automate:ap-southeast-2:ec2:reboot"]
  tags                = local.website_prod_tags
}
