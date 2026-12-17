# Project 14 - My first Terraform configuration
# Builds: 1 security group + 1 EC2 web server (exactly 2 resources)

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Tell Terraform which cloud and region to work in
provider "aws" {
  region = "eu-north-1"
}

# Your IP address is passed in as a variable so it is NOT hard-coded in this file.
# Set it in terraform.tfvars, for example:  my_ip = "203.0.113.10/32"
variable "my_ip" {
  description = "Your public IP in CIDR form (ends with /32). SSH is allowed only from here."
  type        = string
}

# DATA SOURCE: only LOOKS UP the newest Amazon Linux 2023 image.
# It reads information, it does not create anything, so it is not counted in the plan.
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# RESOURCE 1: the security group (firewall)
resource "aws_security_group" "web_sg" {
  name        = "terraform-web-sg"
  description = "Allow SSH from my IP and HTTP from anywhere"

  ingress {
    description = "SSH from my IP only"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  ingress {
    description = "HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Terraform removes AWS's default "allow all out" rule, so we must add it back.
  # Without it, the server cannot download Apache.
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "terraform-web-sg"
    Environment = "dev"
  }
}

# RESOURCE 2: the EC2 web server
resource "aws_instance" "web" {
  ami                         = data.aws_ami.al2023.id
  instance_type               = "t3.micro"
  key_name                    = "project-08-newKey"
  vpc_security_group_ids      = [aws_security_group.web_sg.id] # uses the group above
  associate_public_ip_address = true

  # Runs once at first boot: installs Apache and writes a web page
  user_data = <<-EOF
    #!/bin/bash
    dnf install -y httpd
    systemctl start httpd
    systemctl enable httpd
    cat > /var/www/html/index.html << 'HTML'
    <!DOCTYPE html>
    <html lang="en">
    <head>
      <meta charset="UTF-8">
      <meta name="viewport" content="width=device-width, initial-scale=1">
      <title>Built with Terraform</title>
      <style>
        body { margin: 0; min-height: 100vh; display: flex; align-items: center;
               justify-content: center; font-family: Arial, sans-serif; color: white;
               text-align: center; background: linear-gradient(135deg, #5c4ee5, #232f3e); }
        .card { background: rgba(255,255,255,0.12); padding: 40px; border-radius: 20px; width: 90%; max-width: 480px; }
        .badge { display: inline-block; background: #ff9900; color: #111; font-weight: bold;
                 padding: 6px 14px; border-radius: 20px; margin: 6px; }
      </style>
    </head>
    <body>
      <div class="card">
        <div style="font-size:60px">&#127959;&#65039;</div>
        <h1>Hi, I am EGENE JOSHUA</h1>
        <p>This server was built by <b>code</b>, not by clicking!</p>
        <div class="badge">Terraform</div>
        <div class="badge">Infrastructure as Code</div>
        <p>Cloud Computing Course: Project 14</p>
      </div>
    </body>
    </html>
    HTML
  EOF

  tags = {
    Name = "terraform-web-server"
  }
}

# OUTPUTS: values Terraform prints after apply
output "public_ip" {
  description = "Public IP address of the web server"
  value       = aws_instance.web.public_ip
}

output "website_url" {
  description = "Open this in your browser"
  value       = "http://${aws_instance.web.public_ip}"
}
