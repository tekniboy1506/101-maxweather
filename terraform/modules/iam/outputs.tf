output "alb_controller_role_arn" {
  value       = aws_iam_role.alb_controller.arn
}

output "alb_controller_service_account_name" {
  description = "ServiceAccount name the Helm chart must create/use for the trust policy to match"
  value       = local.alb_controller_service_account
}

output "alb_controller_namespace" {
  description = "Namespace the Helm chart must install into for the trust policy to match."
  value       = local.alb_controller_namespace
}

output "cloudwatch_agent_role_arn" {
  description = "Pass to the cloudwatch module / aws_eks_addon.amazon-cloudwatch-observability as service_account_role_arn."
  value       = aws_iam_role.cloudwatch_agent.arn
}

output "cloudwatch_agent_service_accounts" {
  description = "ServiceAccount names the add-on must create/use for the trust policy to match."
  value       = local.cloudwatch_agent_service_accounts
}

output "cloudwatch_agent_namespace" {
  description = "Namespace the add-on must install into for the trust policy to match."
  value       = local.cloudwatch_agent_namespace
}

output "app_role_arn" {
  description = "Annotate the max-weather-api ServiceAccount with eks.amazonaws.com/role-arn = this value."
  value       = aws_iam_role.app.arn
}

output "app_service_account_name" {
  description = "ServiceAccount name the k8s Deployment must use for the trust policy to match."
  value       = local.app_service_account
}

output "app_namespace" {
  description = "Namespace the k8s Deployment must install into for the trust policy to match."
  value       = local.app_namespace
}
