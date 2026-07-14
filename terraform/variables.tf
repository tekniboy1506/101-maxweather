variable "aws_region" {
  type        = string
  default     = "ap-southeast-1"
}

variable "environment" {
  type        = string
  default     = "production"
}

variable "cluster_name" {
  type        = string
  default     = "production-cluster"
}

variable "vpc_cidr_block" {
  type    = string
  default = "10.0.0.0/16"
}

variable "az_count" {
  type    = number
  default = 3
}

variable "enable_nat_per_az" {
  type    = bool
  default = false
}

variable "cluster_version" {
  type    = string
  default = "1.31"
}

variable "node_instance_types" {
  type    = list(string)
  default = ["t3.small"]
}

variable "node_capacity_type" {
  type    = string
  default = "ON_DEMAND"
}

variable "node_min_size" {
  type    = number
  default = 2
}

variable "node_max_size" {
  type    = number
  default = 6
}

variable "node_desired_size" {
  type    = number
  default = 2
}

variable "cognito_domain_prefix" {
  description = "Cognito Hosted UI domain prefix"
  type        = string
  default     = "maxweather-prod"
}

variable "dns_zone_name" {
  type        = string
  default     = "maxweather.site"
}

variable "app_hostname" {
  description = "FQDN the app is served on. Used for the ACM cert and Cognito's callback URL"
  type        = string
  default     = "api.maxweather.site"
}

variable "cognito_callback_urls" {
  description = "OAuth2 redirect URIs. Must match app_hostname above"
  type        = list(string)
  default     = ["https://api.maxweather.site/oauth2/idpresponse"]
}

variable "cognito_create_test_user" {
  description = "Create a demo Cognito user for manually running the OAuth2/Hosted UI flow"
  type        = bool
  default     = false
}

variable "app_log_retention_days" {
  type        = number
  default     = 14
}

variable "install_observability_addon" {
  type        = bool
  default     = true
}

variable "secret_recovery_window_days" {
  type        = number
  default     = 0
}