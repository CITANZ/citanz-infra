# Allow the host to prove control of the website names for certificate renewal.
resource "aws_iam_role_policy" "website_certificate_dns" {
  name = "manage-prod-website-certificate-dns"
  role = "citanz-prod-ec2"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["route53:ListHostedZones", "route53:ListHostedZonesByName"]
        Resource = "*"
      },
      {
        Effect   = "Allow"
        Action   = "route53:ListResourceRecordSets"
        Resource = "arn:aws:route53:::hostedzone/Z06651692FXTUTNSM071K"
      },
      {
        Effect   = "Allow"
        Action   = "route53:GetChange"
        Resource = "arn:aws:route53:::change/*"
      },
      {
        Effect   = "Allow"
        Action   = "route53:ChangeResourceRecordSets"
        Resource = "arn:aws:route53:::hostedzone/Z06651692FXTUTNSM071K"
        Condition = {
          "ForAllValues:StringEquals" = {
            "route53:ChangeResourceRecordSetsRecordTypes" = ["TXT"]
            "route53:ChangeResourceRecordSetsNormalizedRecordNames" = [
              "_acme-challenge.www.cita.org.nz",
              "_acme-challenge.prod.cita.org.nz"
            ]
          }
          Null = {
            "route53:ChangeResourceRecordSetsRecordTypes"           = "false"
            "route53:ChangeResourceRecordSetsNormalizedRecordNames" = "false"
          }
        }
      }
    ]
  })
  depends_on = [module.website_prod]
}
