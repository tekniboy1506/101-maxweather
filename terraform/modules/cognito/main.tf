data "aws_region" "current" {}

locals {
  common_tags = merge(
    {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "terraform"
      Module      = "cognito"
    },
    var.tags
  )
}

resource "aws_cognito_user_pool" "this" {
  name = "${var.project_name}-${var.environment}"

  auto_verified_attributes = ["email"]

  password_policy {
    minimum_length    = var.password_minimum_length
    require_lowercase = true
    require_uppercase = true
    require_numbers   = true
    require_symbols   = var.password_require_symbols
  }

  admin_create_user_config {
    allow_admin_create_user_only = var.allow_admin_create_user_only
  }

  tags = local.common_tags
}

resource "aws_cognito_user_pool_domain" "this" {
  domain       = var.domain_prefix
  user_pool_id = aws_cognito_user_pool.this.id
}

resource "aws_cognito_user_pool_client" "this" {
  name         = "${var.project_name}-${var.environment}-alb"
  user_pool_id = aws_cognito_user_pool.this.id

  generate_secret = true

  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_flows                  = var.allowed_oauth_flows
  allowed_oauth_scopes                 = var.allowed_oauth_scopes

  callback_urls = var.callback_urls
  logout_urls   = var.logout_urls

  supported_identity_providers = ["COGNITO"]

  access_token_validity  = var.access_token_validity_minutes
  id_token_validity      = var.id_token_validity_minutes
  refresh_token_validity = var.refresh_token_validity_days

  token_validity_units {
    access_token  = "minutes"
    id_token      = "minutes"
    refresh_token = "days"
  }
}

# ---------------------------------------------------------------------------
# Optional demo user -- for manually running the OAuth2/Hosted UI flow (e.g.
# the Postman collection). Nothing automated consumes this (there's no live
# CI here), so it defaults off. `message_action = "SUPPRESS"` skips Cognito's
# invite email (no SES setup needed for this).
#
# Note: the user lands in FORCE_CHANGE_PASSWORD status after creation, since
# aws_cognito_user only supports a *temporary* password, not a permanent one.
# That's fine for a manual demo -- Cognito's Hosted UI itself prompts for a
# new password on first login.
# ---------------------------------------------------------------------------

resource "random_password" "test_user" {
  count = var.create_test_user ? 1 : 0

  length      = 16
  min_upper   = 1
  min_lower   = 1
  min_numeric = 1
  min_special = var.password_require_symbols ? 1 : 0
  special     = var.password_require_symbols
}

resource "aws_cognito_user" "test" {
  count = var.create_test_user ? 1 : 0

  user_pool_id = aws_cognito_user_pool.this.id
  username     = var.test_user_username

  attributes = {
    email          = var.test_user_username
    email_verified = "true"
  }

  temporary_password = random_password.test_user[0].result
  message_action     = "SUPPRESS"
}
