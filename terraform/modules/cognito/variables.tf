variable "project_name" {
  type        = string
  default     = "maxweather"
}

variable "environment" {
  type        = string
}

variable "domain_prefix" {
  description = "Cognito Hosted UI domain prefix. Must be globally unique within the region"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{0,61}[a-z0-9]$", var.domain_prefix))
    error_message = "domain_prefix must be lowercase alphanumeric and hyphens only, 2-63 characters, per Cognito domain naming rules!"
  }
}

variable "callback_urls" {
  description = "OAuth2 redirect URIs after login."
  type        = list(string)
}

variable "logout_urls" {
  description = "Redirect URIs after sign-out"
  type        = list(string)
  default     = []
}

variable "allowed_oauth_flows" {
  description = "OAuth2 grant types to allow."
  type        = list(string)
  default     = ["code"]
}

variable "allowed_oauth_scopes" {
  description = "OAuth2 scopes the app client can request"
  type        = list(string)
  default     = ["openid", "email", "profile"]
}

variable "access_token_validity_minutes" {
  type    = number
  default = 60
}

variable "id_token_validity_minutes" {
  type    = number
  default = 60
}

variable "refresh_token_validity_days" {
  type    = number
  default = 30
}

variable "allow_admin_create_user_only" {
  description = "If true, users can't self-sign-up through the Hosted UI --> only an admin can create accounts"
  type        = bool
  default     = true
}

variable "password_minimum_length" {
  type    = number
  default = 8
}

variable "password_require_symbols" {
  type    = bool
  default = false
}

variable "tags" {
  description = "Additional tags merged onto every resource this module creates"
  type        = map(string)
  default     = {}
}

variable "create_test_user" {
  description = "Create a demo Cognito user for manually exercising the OAuth2/Hosted UI flow"
  type        = bool
  default     = false
}

variable "test_user_username" {
  description = "Username/email for the demo user. Only used when create_test_user = true"
  type        = string
  default     = "demo.user@maxweather.com"
}
