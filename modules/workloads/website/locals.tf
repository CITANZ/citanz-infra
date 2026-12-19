locals {
  # Both files contain non-secret configuration only. Interactive login shells
  # source the profile; SSM Run Command and systemd must read the env file explicitly.
  host_environment_script = <<-SCRIPT
    install -d -m 0755 /etc/citanz
    cat > /etc/citanz/website.env <<'CITANZ_WEBSITE_ENV'
    ${join("\n", [for key, value in var.host_environment : "${key}=${value}"])}
    CITANZ_WEBSITE_ENV
    chmod 0644 /etc/citanz/website.env
    cat > /etc/profile.d/citanz-website.sh <<'CITANZ_WEBSITE_PROFILE'
    if [ -r /etc/citanz/website.env ]; then
      . /etc/citanz/website.env
      export ${join(" ", keys(var.host_environment))}
    fi
    CITANZ_WEBSITE_PROFILE
    chmod 0644 /etc/profile.d/citanz-website.sh
  SCRIPT

  website_parameter_arns = [
    "arn:aws:ssm:${var.aws_region}:${var.aws_account_id}:parameter${var.parameter_path}",
    "arn:aws:ssm:${var.aws_region}:${var.aws_account_id}:parameter${var.parameter_path}/*"
  ]
  website_inline_policies = merge(var.assets_bucket_name == null ? {} : {
    s3-db-storage = { Version = "2012-10-17", Statement = [
      { Sid = "ListBucket", Effect = "Allow", Action = "s3:ListBucket", Resource = "arn:aws:s3:::${var.assets_bucket_name}" },
      { Sid = "ReadAllObjects", Effect = "Allow", Action = "s3:GetObject", Resource = "arn:aws:s3:::${var.assets_bucket_name}/*" },
      { Sid = "WriteDesensitisedOnly", Effect = "Allow", Action = ["s3:PutObject", "s3:AbortMultipartUpload"], Resource = "arn:aws:s3:::${var.assets_bucket_name}/${var.s3_write_prefix}/*" }
    ] }
    }, var.ses_sender_domain == null ? {} : {
    ses-send = { Version = "2012-10-17", Statement = concat([
      { Sid = "SendFromDevDomainOnly", Effect = "Allow", Action = ["ses:SendEmail", "ses:SendRawEmail"], Resource = "arn:aws:ses:${var.aws_region}:${var.aws_account_id}:identity/*", Condition = { StringLike = { "ses:FromAddress" = "*@${var.ses_sender_domain}" } } }
      ], var.ses_configuration_set_name == null ? [] : [
      { Sid = "UseEmailConfigurationSet", Effect = "Allow", Action = ["ses:SendEmail", "ses:SendRawEmail"], Resource = "arn:aws:ses:${var.aws_region}:${var.aws_account_id}:configuration-set/${var.ses_configuration_set_name}", Condition = { StringLike = { "ses:FromAddress" = "*@${var.ses_sender_domain}" } } }
    ]) }
    }, {
    ssm-parameters = { Version = "2012-10-17", Statement = [
      { Sid = "ReadDevParameters", Effect = "Allow", Action = ["ssm:GetParameter", "ssm:GetParameters", "ssm:GetParametersByPath"], Resource = local.website_parameter_arns },
      { Sid = "DenyOtherParameters", Effect = "Deny", Action = "ssm:GetParameter*", NotResource = local.website_parameter_arns }
    ] }
  })
}
