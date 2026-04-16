# Only needed for greenfield setups where the hosted zone doesn't exist yet
resource "aws_route53_zone" "this" {
  count = var.create_hosted_zone ? 1 : 0
  name  = var.root_domain
  tags  = local.common_tags
}

# Points your domain at CloudFront.
resource "aws_route53_record" "site_a" {
  zone_id = local.hosted_zone_id
  name    = local.site_domain
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.this.domain_name
    zone_id                = aws_cloudfront_distribution.this.hosted_zone_id
    evaluate_target_health = false # CloudFront doesn't support health check evaluation on alias records
  }
}

# Same as above but for IPv6. Only created if you've enabled IPv6 on the distribution.
resource "aws_route53_record" "site_aaaa" {
  count   = var.cloudfront_ipv6_enabled ? 1 : 0
  zone_id = local.hosted_zone_id
  name    = local.site_domain
  type    = "AAAA"

  alias {
    name                   = aws_cloudfront_distribution.this.domain_name
    zone_id                = aws_cloudfront_distribution.this.hosted_zone_id
    evaluate_target_health = false
  }
}
