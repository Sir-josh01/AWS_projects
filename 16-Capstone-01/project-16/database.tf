# database.tf - the DATA TIER (add this to the project folder in Step 7, not before)

variable "db_instance_class" {
  description = "RDS size (right-sizing lives here)"
  type        = string
  default     = "db.t3.micro"
}

# DB subnet group: tells RDS it may only live in the two PRIVATE subnets
resource "aws_db_subnet_group" "db" {
  name       = "${var.project_name}-db-subnet-group"
  subnet_ids = aws_subnet.private[*].id

  tags = {
    Name = "${var.project_name}-db-subnet-group"
  }
}

# Database firewall: MySQL port 3306 ONLY from the web tier's security group.
# No outbound rule is needed, because the database never starts connections.
resource "aws_security_group" "db" {
  name        = "${var.project_name}-db-sg"
  description = "Allow MySQL only from the web tier"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "MySQL from the web tier security group only"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.web.id]
  }

  tags = {
    Name = "${var.project_name}-db-sg"
  }
}

# The MySQL database
resource "aws_db_instance" "db" {
  identifier        = "${var.project_name}-db"
  engine            = "mysql"
  instance_class    = var.db_instance_class
  allocated_storage = 20
  db_name           = "capstone"
  username          = "admin"

  # AWS creates the password and stores it in Secrets Manager,
  # so it never appears in your code, your Git history or your screenshots.
  manage_master_user_password = true

  db_subnet_group_name   = aws_db_subnet_group.db.name
  vpc_security_group_ids = [aws_security_group.db.id]
  publicly_accessible    = false
  multi_az               = false # saves money; enable it for production
  storage_encrypted      = true

  backup_retention_period = 1
  skip_final_snapshot     = true # lets "terraform destroy" work in a lab; never do this in production
  deletion_protection     = false
  apply_immediately       = true

  tags = {
    Name = "${var.project_name}-db"
  }
}

output "db_endpoint" {
  description = "Address of the database (only reachable from inside the VPC)"
  value       = aws_db_instance.db.address
}

output "db_secret_arn" {
  description = "Where AWS stored the generated database password"
  value       = aws_db_instance.db.master_user_secret[0].secret_arn
}
