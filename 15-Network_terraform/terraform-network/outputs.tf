# outputs.tf - values Terraform prints after apply

output "vpc_id" {
  description = "ID of the VPC"
  value       = "vpc-03fb629bc63ae7667"
}

output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = "subnet-064fc593e5ff6500c"
}

output "private_subnet_id" {
  description = "ID of the private subnet"
  value       = "subnet-05ebe99dc8d4000e1"
}
