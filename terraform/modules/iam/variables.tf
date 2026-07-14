variable "project_name" {
  description = "Short project prefix for resource names/tags."
  type        = string
  default     = "maxweather"
}

variable "environment" {
  description = "Deployment environment identifier (e.g. staging, production)."
  type        = string
}

variable "oidc_provider_arn" {
  description = "ARN of the cluster's IAM OIDC provider (eks module output oidc_provider_arn). Required to build IRSA trust policies."
  type        = string
}

variable "oidc_provider_url" {
  description = "OIDC issuer URL without the https:// prefix (eks module output oidc_provider_url). Required to build IRSA trust policy Condition keys."
  type        = string
}

variable "google_api_key_secret_arn" {
  description = "ARN of the Secrets Manager secret holding the Google Geocoding API key (secrets module output secret_arn). Scopes the app pod's IRSA role to just that one secret."
  type        = string
}

variable "tags" {
  description = "Additional tags merged onto every resource this module creates."
  type        = map(string)
  default     = {}
}
