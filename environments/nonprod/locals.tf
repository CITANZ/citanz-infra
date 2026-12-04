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
