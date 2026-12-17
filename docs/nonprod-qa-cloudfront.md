# NONPROD QA website behind CloudFront

QA is configured at `qa.nonprod.cita.org.nz`: Route 53 aliases point to a QA CloudFront distribution, whose custom origin is `origin.qa.nonprod.cita.org.nz`, an A record pointing to the QA EC2 EIP. The zone is owned by bootstrap; the records, ACM certificate, QA WAF, CloudFront distribution and EC2 resources are in the NONPROD environment state.

QA has independent CloudFront-only HTTPS and HTTP security groups in the existing public subnet. The separate HTTP origin and CloudFront behavior for `/.well-known/acme-challenge/*` support Caddy HTTP-01 after the QA hostname points to CloudFront. Other requests use HTTPS to the origin. The managed CloudFront prefix list permits traffic from CloudFront generally, not exclusively this distribution. Origin authentication or an equivalent restriction must be designed before relying on WAF as an exclusive entry point.

CloudFront forwards viewer headers, cookies and query strings using `AllViewer` and disables caching for the PHP site. The viewer certificate uses ACM in `us-east-1`; the origin needs a separately provisioned valid certificate covering the forwarded viewer Host. Until Caddy is deployed and has a valid certificate, normal requests through CloudFront may return 502. The app is not installed or deployed by this infrastructure change.

The QA WAF rate rule and managed rule groups initially use Count for group results, not blocking. Group-result Count does not override each individual rule evaluation. No WAF logs or request sampling are configured. Tune and test authentication, uploads and rules before using this as production protection.

QA Parameter Store values are deliberately not created by Terraform. After the owner supplies them, the website deployment can use `DOMAIN=qa.nonprod.cita.org.nz`, `PARAMETER_PATH=/citanz/qa/website/citanz-qa`, `MAIL_FROM=noreply@dev.cita.org.nz`, and `ENABLE_DAILY_TASKS=false`, subject to reviewing the application deployment script. Do not run `--load-data` without explicitly deciding to reload the QA database and assets.

The QA creation policy is retained in bootstrap at the owner's request. It can create and change inline policies on `citanz-qa-ec2` and launch EC2 instances using the specified AMI/subnet; it is not a permissions boundary. Review it before using the role for unrelated infrastructure. CloudFront, WAF, EC2, EIP and other resources incur usage charges.
