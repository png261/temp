output "vpc_id" {
  value       = aws_vpc.main.id
  description = "The ID of the created VPC."
}

output "public_subnet_id" {
  value       = aws_subnet.public.id
  description = "The ID of the created public subnet."
}

output "instance_public_ip" {
  value       = aws_instance.test_instance.public_ip
  description = "The public IP address of the EC2 instance."
}

output "instance_id" {
  value       = aws_instance.test_instance.id
  description = "The ID of the EC2 instance."
}
