output "user_pool_id" {
  value       = aws_cognito_user_pool.this.id
}

output "user_pool_arn" {
  value       = aws_cognito_user_pool.this.arn
}

output "user_pool_endpoint" {
  value       = aws_cognito_user_pool.this.endpoint
}

output "domain_prefix" {
  value       = aws_cognito_user_pool_domain.this.domain
}

output "hosted_ui_domain" {
  value       = "https://${aws_cognito_user_pool_domain.this.domain}.auth.${data.aws_region.current.name}.amazoncognito.com"
}

output "app_client_id" {
  description = "required by the ALB Ingress's auth-idp-cognito annotation"
  value       = aws_cognito_user_pool_client.this.id
}

output "app_client_secret" {
  value       = aws_cognito_user_pool_client.this.client_secret
  sensitive   = true
}

output "test_user_username" {
  description = "Only set when create_test_user = true."
  value       = var.create_test_user ? aws_cognito_user.test[0].username : null
}

output "test_user_temporary_password" {
  value       = var.create_test_user ? random_password.test_user[0].result : null
  sensitive   = true
}
