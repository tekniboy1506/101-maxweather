locals {
  common_tags = merge(
    {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "terraform"
      Module      = "secrets"
    },
    var.tags
  )
}

resource "aws_secretsmanager_secret" "google_api_key" {
  name        = "${var.project_name}/${var.environment}/google-api-key"
  description = "Google Geocoding API key for the max-weather app. Value populated out-of-band, not by Terraform."

  recovery_window_in_days = var.recovery_window_in_days

  tags = local.common_tags
}
