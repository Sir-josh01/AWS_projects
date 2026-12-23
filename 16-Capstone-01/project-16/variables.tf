# variables.tf - settings you can change WITHOUT touching the resource files

variable "region" {
  description = "AWS region to build in"
  type        = string
  default     = "eu-north-1"
}

variable "project_name" {
  description = "Short name used to label every resource"
  type        = string
  default     = "capstone"
}

variable "student_name" {
  description = "Your name, shown on the web page"
  type        = string
  default     = "EGENE JOSHUA"
}

variable "vpc_cidr" {
  description = "IP range for the whole VPC"
  type        = string
  default     = "10.0.0.0/16"
}

# Two public subnets (one per AZ): the load balancer and web servers live here
variable "public_subnet_cidrs" {
  description = "IP ranges for the public subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

# Two private subnets (one per AZ): the database lives here
variable "private_subnet_cidrs" {
  description = "IP ranges for the private subnets"
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

# Right-sizing lives here: change the size in ONE place
variable "instance_type" {
  description = "EC2 size for the web tier"
  type        = string
  default     = "t3.micro"
}
