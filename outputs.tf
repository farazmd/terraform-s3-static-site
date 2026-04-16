output "site_domain" {
  description = "The full domain where the site is deployed, e.g. staging.example.com."
  value       = local.site_domain
}

output "site_url" {
  description = "Ready-to-use HTTPS URL for the site."
  value       = "https://${local.site_domain}"
}

output "s3_bucket_id" {
  description = "The S3 bucket name. You'll need this in CI to upload your built files: aws s3 sync ./dist s3://<bucket_id>"
  value       = aws_s3_bucket.site.id
}

output "s3_bucket_arn" {
  description = "ARN of the S3 bucket, useful if you need to grant other IAM roles access to it."
  value       = aws_s3_bucket.site.arn
}

output "s3_bucket_regional_domain_name" {
  description = "The regional S3 domain name. Mainly useful if you're wiring up a second CloudFront distribution to the same bucket."
  value       = aws_s3_bucket.site.bucket_regional_domain_name
}

output "cloudfront_distribution_id" {
  description = "The CloudFront distribution ID. Use this in CI to bust the cache after deploying: aws cloudfront create-invalidation --distribution-id <id> --paths '/*'"
  value       = aws_cloudfront_distribution.this.id
}

output "cloudfront_distribution_arn" {
  description = "ARN of the CloudFront distribution."
  value       = aws_cloudfront_distribution.this.arn
}

output "cloudfront_domain_name" {
  description = "The raw CloudFront domain (e.g. d1234abcd.cloudfront.net). Useful for debugging — though end users should always go through your custom domain."
  value       = aws_cloudfront_distribution.this.domain_name
}

output "acm_certificate_arn" {
  description = "ARN of the certificate attached to CloudFront. This is in us-east-1 regardless of where the rest of your infrastructure lives."
  value       = local.certificate_arn
}

output "route53_zone_id" {
  description = "The Route53 hosted zone where DNS records were created."
  value       = local.hosted_zone_id
}

output "route53_name_servers" {
  description = "Name servers for the hosted zone. Only set when create_hosted_zone = true — you'll need to update your domain registrar to point to these."
  value       = var.create_hosted_zone ? aws_route53_zone.this[0].name_servers : []
}
