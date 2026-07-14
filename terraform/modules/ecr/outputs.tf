output "repository_name" {
  value       = aws_ecr_repository.this.name
}

output "repository_url" {
  description = "Full repository URI for docker push/pull"
  value       = aws_ecr_repository.this.repository_url
}

output "repository_arn" {
  value       = aws_ecr_repository.this.arn
}
