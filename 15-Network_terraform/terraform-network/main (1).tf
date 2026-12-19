# Project 15 - Multi-tier network with Terraform
# Builds 6 resources: VPC, public subnet, private subnet,
# internet gateway, public route table, route table association

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

# DATA SOURCE: only looks up the Availability Zones in the region.
# It reads information and creates nothing, so it is not counted in the plan.
data "aws_availability_zones" "available" {
  state = "available"
}

# 1. The VPC: our own private network
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "tf-bootcamp-vpc"
  }
}

# 2. Public subnet, in the first AZ
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id # this reference makes Terraform build the VPC first
  cidr_block              = var.public_subnet_cidr
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "tf-public-subnet"
  }
}

# 3. Private subnet, in a different AZ
resource "aws_subnet" "private" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.private_subnet_cidr
  availability_zone = data.aws_availability_zones.available.names[1]

  tags = {
    Name = "tf-private-subnet"
  }
}

# 4. Internet gateway: the door to the internet
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "tf-bootcamp-igw"
  }
}

# 5. Public route table: sends all outside traffic (0.0.0.0/0) to the internet gateway
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "tf-public-rt"
  }
}

# 6. Link the public route table to the public subnet.
#    This is what makes the subnet truly public.
#    The private subnet has no association, so it uses the VPC's default route table
#    (local traffic only, no internet).
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}
