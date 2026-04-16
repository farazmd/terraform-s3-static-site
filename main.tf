locals {
  # Each environment gets a predictable subdomain by default.
  # Production sits at the apex, everything else gets prefixed.
  default_subdomain_map = {
    production = ""
    staging    = "staging"
    test       = "test"
  }

  # Use the override if one was provided, otherwise fall back to the default above
  subdomain = lookup(
    var.subdomain_overrides,
    var.environment,
    local.default_subdomain_map[var.environment]
  )

  # Build the full domain the site will live at:
  #   production → example.com
  #   staging    → staging.example.com
  site_domain = local.subdomain == "" ? var.root_domain : "${local.subdomain}.${var.root_domain}"

  # Name the bucket after the site domain unless a prefix was given
  bucket_name = var.bucket_name_prefix != "" ? "${var.bucket_name_prefix}-${var.environment}" : local.site_domain

  # Use the caller-supplied cert ARN if provided, otherwise use the one we create below
  certificate_arn = var.acm_certificate_arn != "" ? var.acm_certificate_arn : aws_acm_certificate_validation.this[0].certificate_arn

  # Merge in some useful default tags, but let the caller override any of them
  common_tags = merge(
    {
      Environment = var.environment
      ManagedBy   = "terraform"
      Module      = "s3-static-site"
      Domain      = local.site_domain
    },
    var.tags
  )
}

# Hosted zone ID comes from either the one we just created or the existing one we looked up
locals {
  hosted_zone_id = var.create_hosted_zone ? aws_route53_zone.this[0].zone_id : data.aws_route53_zone.this[0].zone_id
}

# Find the existing hosted zone — we look up by apex domain regardless of what subdomain the site uses,
# since Route53 zones are always scoped to the apex
data "aws_route53_zone" "this" {
  count        = var.create_hosted_zone ? 0 : 1
  name         = var.root_domain
  private_zone = false
}
