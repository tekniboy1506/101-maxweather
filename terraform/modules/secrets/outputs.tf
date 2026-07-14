output "secret_arn" {
  description = "Pass to the iam module's google_api_key_secret_arn input to scope the app's IRSA role."
  value       = aws_secretsmanager_secret.google_api_key.arn
}

output "secret_name" {
  value = aws_secretsmanager_secret.google_api_key.name
}
