output "certificate_arn" {
  description = "Validated cert ARN"
  value       = aws_acm_certificate_validation.app.certificate_arn
}

output "zone_id" {
  value = data.aws_route53_zone.this.zone_id
}

output "record_fqdn" {
  value = var.record_fqdn
}
