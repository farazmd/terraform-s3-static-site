# CloudFront only accepts certificates from us-east-1, regardless of where everything else lives.
# That's why this resource uses the aws.us_east_1 provider alias passed in by the caller.
resource "aws_acm_certificate" "this" {
  count    = var.acm_certificate_arn == "" ? 1 : 0
  provider = aws.us_east_1

  domain_name       = local.site_domain
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }

  tags = local.common_tags
}

# ACM gives us CNAME records to add to Route53 to prove we own the domain.
# This creates them automatically so you don't have to do it by hand.
resource "aws_route53_record" "acm_validation" {
  for_each = var.acm_certificate_arn == "" ? {
    for dvo in aws_acm_certificate.this[0].domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      type   = dvo.resource_record_type
      record = dvo.resource_record_value
    }
  } : {}

  zone_id = local.hosted_zone_id
  name    = each.value.name
  type    = each.value.type
  ttl     = 60
  records = [each.value.record]

  # allow_overwrite is safe here — ACM validation records are deterministic for a given domain,
  # so two certs for the same domain produce identical records
  allow_overwrite = true
}

# Waits for ACM to confirm the certificate is valid before Terraform moves on.
# You can skip this wait by setting wait_for_certificate_validation = false,
# but then you'll need to make sure the cert is valid before CloudFront can use it.
resource "aws_acm_certificate_validation" "this" {
  count    = var.acm_certificate_arn == "" && var.wait_for_certificate_validation ? 1 : 0
  provider = aws.us_east_1

  certificate_arn         = aws_acm_certificate.this[0].arn
  validation_record_fqdns = [for record in aws_route53_record.acm_validation : record.fqdn]
}
