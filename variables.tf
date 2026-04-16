# ── Domain & DNS ──────────────────────────────────────────────────────────────

variable "root_domain" {
  description = "Your apex domain, e.g. 'example.com'. This is used to find the Route53 hosted zone and build the site URL."
  type        = string
}

variable "environment" {
  description = "Which environment you're deploying. This drives the subdomain — production gets the apex, staging gets staging.<domain>, test gets test.<domain>."
  type        = string
  validation {
    condition     = contains(["production", "staging", "test"], var.environment)
    error_message = "environment must be one of: production, staging, test."
  }
}

variable "subdomain_overrides" {
  description = <<-EOT
    Want a different subdomain than the default? Override it here per environment.
    By default: production = apex, staging = "staging", test = "test".
    Pass an empty string to force the apex domain for any environment.
    Example: { production = "www" } → www.example.com
  EOT
  type    = map(string)
  default = {}
}

variable "create_hosted_zone" {
  description = "Set to true if you need Terraform to create the Route53 hosted zone. By default it looks up an existing one — most teams already have their zone set up."
  type        = bool
  default     = false
}

# ── S3 ────────────────────────────────────────────────────────────────────────

variable "bucket_name_prefix" {
  description = "Optional. Adds a prefix to the S3 bucket name. If you leave this empty, the bucket will just be named after the site domain (e.g. staging.example.com), which is usually fine."
  type        = string
  default     = ""
}

variable "index_document" {
  description = "The file CloudFront serves at the root of your site. You almost certainly want index.html."
  type        = string
  default     = "index.html"
}

variable "error_document" {
  description = "The error page filename in S3. Only matters if you're not using custom_error_responses to handle 404s yourself."
  type        = string
  default     = "error.html"
}

variable "force_destroy_bucket" {
  description = "Lets Terraform delete the S3 bucket even if it has files in it. Leave this false for production — you don't want an accidental destroy wiping your content. Fine to enable for staging and test."
  type        = bool
  default     = false
}

variable "versioning_enabled" {
  description = "Turns on S3 versioning so you can recover previous versions of your files. Worth enabling for production."
  type        = bool
  default     = false
}

# ── CloudFront ────────────────────────────────────────────────────────────────

variable "cloudfront_price_class" {
  description = "Controls which CloudFront edge locations are used. PriceClass_100 covers US and Europe only — cheapest and usually enough for staging/test. PriceClass_All covers everywhere."
  type        = string
  default     = "PriceClass_100"
  validation {
    condition     = contains(["PriceClass_All", "PriceClass_200", "PriceClass_100"], var.cloudfront_price_class)
    error_message = "cloudfront_price_class must be PriceClass_All, PriceClass_200, or PriceClass_100."
  }
}

variable "cloudfront_enabled" {
  description = "Whether CloudFront is actively serving traffic. You'd only turn this off if you want to pause the distribution without destroying it."
  type        = bool
  default     = true
}

variable "cloudfront_ipv6_enabled" {
  description = "Enables IPv6 on the distribution and creates an AAAA DNS record alongside the A record. Leave this on unless you have a specific reason not to."
  type        = bool
  default     = true
}

variable "cloudfront_http_version" {
  description = "The highest HTTP version CloudFront will negotiate with browsers. http2and3 is the right choice for most sites."
  type        = string
  default     = "http2and3"
  validation {
    condition     = contains(["http1.1", "http2", "http2and3", "http3"], var.cloudfront_http_version)
    error_message = "cloudfront_http_version must be one of: http1.1, http2, http2and3, http3."
  }
}

variable "cloudfront_custom_error_responses" {
  description = <<-EOT
    Custom error handling rules. If you're deploying a SPA (React, Vue, etc.), you'll want to
    map 404s back to index.html with a 200 so client-side routing works properly.
    Example:
      [{
        error_code         = 404
        response_code      = 200
        response_page_path = "/index.html"
      }]
  EOT
  type = list(object({
    error_code            = number
    response_code         = number
    response_page_path    = string
    error_caching_min_ttl = optional(number, 10)
  }))
  default = []
}

# ── ACM ───────────────────────────────────────────────────────────────────────

variable "acm_certificate_arn" {
  description = "Already have a certificate in us-east-1? Paste the ARN here and the module will skip creating one. Leave empty and the module handles the whole cert + DNS validation flow for you."
  type        = string
  default     = ""
}

variable "wait_for_certificate_validation" {
  description = "When true (the default), Terraform waits for ACM to finish validating the certificate before moving on. Only turn this off if you're certain the cert is already valid."
  type        = bool
  default     = true
}

# ── Tagging ───────────────────────────────────────────────────────────────────

variable "tags" {
  description = "Tags to put on every resource this module creates. Handy for cost tracking and filtering in the AWS console."
  type        = map(string)
  default     = {}
}
