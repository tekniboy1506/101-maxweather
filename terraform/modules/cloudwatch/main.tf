locals {
  common_tags = merge(
    {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "terraform"
      Module      = "cloudwatch"
    },
    var.tags
  )
}

# Pre-created log group for application

resource "aws_cloudwatch_log_group" "app" {
  name              = "/${var.project_name}/${var.environment}/app"
  retention_in_days = var.app_log_retention_days

  tags = local.common_tags
}

resource "aws_eks_addon" "cloudwatch_observability" {
  count = var.install_observability_addon ? 1 : 0

  cluster_name  = var.cluster_name
  addon_name    = "amazon-cloudwatch-observability"
  addon_version = var.observability_addon_version

  service_account_role_arn    = var.cloudwatch_agent_role_arn
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"

  tags = local.common_tags
}
