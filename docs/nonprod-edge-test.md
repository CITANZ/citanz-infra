# NONPROD edge test

Deployed by [GitHub Actions run 49778981435](https://github.com/CITANZ/citanz-infra/actions/runs/49778981435). CloudFront distribution `E1L0342YM84BV8` is deployed and the ACM certificate is issued. After deployment, HTTPS returned 200, the explicit WAF test header returned 403, HTTP returned 301, and direct anonymous access to the S3 object returned 403. The response included the configured HSTS, frame, content-type and referrer headers. [Plan run 49780174878](https://github.com/CITANZ/citanz-infra/actions/runs/49780174878) successfully refreshed the resources; a local plan reported no changes.

`edge.nonprod.cita.org.nz` is an isolated test of an ACM certificate in `us-east-1`, CloudFront, global WAF and a private S3 origin. It does not route to the DEV website or test the PHP, login, file upload, EC2 origin, origin TLS or production cutover. DNS is managed in the existing NONPROD hosted zone; that zone remains owned by bootstrap.

The S3 bucket blocks public access and its policy allows reads only from this CloudFront distribution through Origin Access Control. The edge redirects HTTP to HTTPS and uses a response headers policy with HSTS for the test hostname only. This test uses an S3 object and disabled caching; it is not an example of EC2 origin forwarding or authentication.

WAF contains four AWS managed rule groups and an IP rate rule in observation mode. Group-level `override_action { count {} }` changes the group result to count but does not override each individual rule, so it does not record all possible rule matches. The rate rule counts rather than blocks. A separate test-only rule blocks requests with `X-CITANZ-WAF-TEST: block-me`, allowing a controlled check that the web ACL is actually enforced. Sampling is disabled; metrics are enabled, and no WAF logging destination is configured.

After deployment, check:

```sh
curl -sS -o /dev/null -w '%{http_code}\n' https://edge.nonprod.cita.org.nz/
curl -sS -o /dev/null -w '%{http_code}\n' -H 'X-CITANZ-WAF-TEST: block-me' https://edge.nonprod.cita.org.nz/
curl -sS -o /dev/null -w '%{http_code}\n' http://edge.nonprod.cita.org.nz/
```

Expected responses are 200, 403, and an HTTPS redirect respectively. The web ACL and CloudFront are billable resources. Bootstrap retains the granted create and read permissions at the owner's request; CloudFront create actions are account-wide where AWS does not support resource scoping. Teardown needs separate permissions and a reviewed plan.
