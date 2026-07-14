output "vpc_id" {
  value       = aws_vpc.this.id
}

output "vpc_cidr_block" {
  value       = aws_vpc.this.cidr_block
}

output "public_subnet_ids" {
  description = "Public subnet IDs, ordered to match availability_zones."
  value       = [for idx in range(length(local.azs)) : aws_subnet.public[tostring(idx)].id]
}

output "private_subnet_ids" {
  description = "Private subnet IDs, ordered to match availability_zones."
  value       = [for idx in range(length(local.azs)) : aws_subnet.private[tostring(idx)].id]
}

output "nat_gateway_public_ips" {
  value       = [for n in aws_nat_gateway.this : n.public_ip]
}