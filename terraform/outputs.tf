output "vpc_id" {
  value = module.network.vpc_id
}

output "public_subnet_ids" {
  value = module.network.public_subnet_ids
}

output "private_subnet_ids" {
  value = module.network.private_subnet_ids
}

output "nat_gateway_public_ips" {
  value = module.network.nat_gateway_public_ips
}

output "cluster_name" {
  value = module.eks.cluster_name
}

output "cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "cluster_certificate_authority_data" {
  value     = module.eks.cluster_certificate_authority_data
  sensitive = true
}

output "oidc_provider_arn" {
  value = module.eks.oidc_provider_arn
}

output "oidc_provider_url" {
  value = module.eks.oidc_provider_url
}

output "alb_controller_role_arn" {
  value = module.iam.alb_controller_role_arn
}

output "ecr_repository_url" {
  value = module.ecr.repository_url
}

output "cognito_user_pool_arn" {
  value = module.cognito.user_pool_arn
}

output "cognito_domain_prefix" {
  value = module.cognito.domain_prefix
}

output "cognito_hosted_ui_domain" {
  value = module.cognito.hosted_ui_domain
}

output "cognito_app_client_id" {
  value = module.cognito.app_client_id
}

output "cloudwatch_agent_role_arn" {
  value = module.iam.cloudwatch_agent_role_arn
}

output "app_log_group_name" {
  value = module.cloudwatch.app_log_group_name
}

output "cognito_test_user_username" {
  value = module.cognito.test_user_username
}

output "cognito_test_user_temporary_password" {
  value     = module.cognito.test_user_temporary_password
  sensitive = true
}

output "google_api_key_secret_arn" {
  value = module.secrets.secret_arn
}

output "google_api_key_secret_name" {
  value = module.secrets.secret_name
}

output "app_role_arn" {
  description = "Annotate the max-weather-api ServiceAccount with eks.amazonaws.com/role-arn with this value"
  value       = module.iam.app_role_arn
}

output "app_service_account_name" {
  value = module.iam.app_service_account_name
}

output "app_namespace" {
  value = module.iam.app_namespace
}

output "app_certificate_arn" {
  value       = module.dns.certificate_arn
}

output "app_hostname" {
  value = module.dns.record_fqdn
}