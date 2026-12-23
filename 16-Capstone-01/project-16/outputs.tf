# outputs.tf - values Terraform prints after apply

output "alb_dns_name" {
  description = "Public address of the load balancer"
  value       = aws_lb.web.dns_name
}

output "website_url" {
  description = "Open this in your browser"
  value       = "http://${aws_lb.web.dns_name}"
}

output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "IDs of the two public subnets"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs of the two private subnets"
  value       = aws_subnet.private[*].id
}
