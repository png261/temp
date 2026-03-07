output "vpc_id" {
  value       = aws_vpc.main.id
  description = "The ID of the VPC."
}

output "vpc_arn" {
  value       = aws_vpc.main.arn
  description = "The ARN of the VPC."
}

output "public_subnet_ids" {
  value       = aws_subnet.public[*].id
  description = "A list of IDs of the public subnets."
}

output "private_subnet_ids" {
  value       = aws_subnet.private[*].id
  description = "A list of IDs of the private subnets."
}

output "public_route_table_ids" {
  value       = aws_route_table.public[*].id
  description = "A list of IDs of the public route tables."
}

output "private_route_table_ids" {
  value       = aws_route_table.private[*].id
  description = "A list of IDs of the private route tables."
}

output "nat_gateway_ids" {
  value       = aws_nat_gateway.main[*].id
  description = "A list of IDs of the NAT Gateways."
}

output "internet_gateway_id" {
  value       = aws_internet_gateway.main.id
  description = "The ID of the Internet Gateway."
}
