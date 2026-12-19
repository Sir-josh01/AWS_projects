# variables.tf - the settings you can change WITHOUT touching main.tf

variable "region" {
  description = "AWS region to build in"
  type        = string
  default     = "eu-north-1"
}

variable "vpc_cidr" {
  description = "IP range for the whole VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "IP range for the public subnet (must sit inside the VPC range)"
  type        = string
  default     = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  description = "IP range for the private subnet (must sit inside the VPC range)"
  type        = string
  default     = "10.0.2.0/24"
}
