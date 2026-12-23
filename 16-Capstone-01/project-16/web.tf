# web.tf - the WEB TIER: launch template, load balancer, target group, listener, auto scaling group

# DATA SOURCE: finds the newest Amazon Linux 2023 image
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

# Launch template: the recipe every web server is built from
resource "aws_launch_template" "web" {
  name_prefix            = "${var.project_name}-web-"
  image_id               = data.aws_ami.al2023.id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.web.id]
  update_default_version = true

  # Require the newer, safer way of reading instance metadata (IMDSv2)
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  # Runs once at first boot. Each server builds a page that shows ITS OWN id and zone.
  user_data = base64encode(<<-EOF
    #!/bin/bash
    dnf install -y httpd
    systemctl start httpd
    systemctl enable httpd

    TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
    INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-id)
    AZ=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/placement/availability-zone)
    COLOR=$(echo "$INSTANCE_ID" | tail -c 7)

    cat > /var/www/html/index.html << PAGE
    <!DOCTYPE html>
    <html lang="en">
    <head>
      <meta charset="UTF-8">
      <meta name="viewport" content="width=device-width, initial-scale=1">
      <title>Capstone Project</title>
      <style>
        body { margin: 0; min-height: 100vh; display: flex; align-items: center;
               justify-content: center; font-family: Arial, sans-serif; color: white;
               text-align: center; background: #$COLOR; }
        .card { background: rgba(0,0,0,0.7); padding: 40px; border-radius: 20px; width: 90%; max-width: 560px; }
        .badge { display: inline-block; background: #ff9900; color: #111; font-weight: bold;
                 padding: 6px 14px; border-radius: 20px; margin: 4px; }
        code { background: rgba(255,255,255,0.18); padding: 4px 8px; border-radius: 6px; }
      </style>
    </head>
    <body>
      <div class="card">
        <div style="font-size:56px">&#127959;&#65039;</div>
        <h1>Capstone Project: Three-Tier AWS Architecture</h1>
        <p>Built by <b>${var.student_name}</b> with Terraform</p>
        <p>Served by: <code>$INSTANCE_ID</code></p>
        <div class="badge">Zone: $AZ</div>
        <div class="badge">Web tier</div>
        <div class="badge">Behind an ALB</div>
        <p>Refresh the page: if the ID and color change, load balancing works.</p>
      </div>
    </body>
    </html>
    PAGE
  EOF
  )

  # Name tag for the servers this template launches
  tag_specifications {
    resource_type = "instance"

    tags = {
      Name    = "${var.project_name}-web"
      Project = var.project_name
    }
  }
}

# Application Load Balancer: one public address, spread across BOTH public subnets
resource "aws_lb" "web" {
  name               = "${var.project_name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = aws_subnet.public[*].id

  tags = {
    Name = "${var.project_name}-alb"
  }
}

# Target group: the list of servers the ALB sends visitors to, plus the health check
resource "aws_lb_target_group" "web" {
  name                 = "${var.project_name}-tg"
  port                 = 80
  protocol             = "HTTP"
  vpc_id               = aws_vpc.main.id
  deregistration_delay = 30

  health_check {
    path                = "/"
    matcher             = "200"
    interval            = 15
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = {
    Name = "${var.project_name}-tg"
  }
}

# Listener: "traffic arriving on port 80 goes to the target group"
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.web.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web.arn
  }
}

# Auto Scaling Group: keeps 2 servers running (never fewer than 2, never more than 4)
resource "aws_autoscaling_group" "web" {
  name                      = "${var.project_name}-asg"
  min_size                  = 2
  desired_capacity          = 2
  max_size                  = 4
  vpc_zone_identifier       = aws_subnet.public[*].id
  target_group_arns         = [aws_lb_target_group.web.arn]
  health_check_type         = "ELB"
  health_check_grace_period = 120

  launch_template {
    id      = aws_launch_template.web.id
    version = aws_launch_template.web.latest_version
  }

  tag {
    key                 = "Name"
    value               = "${var.project_name}-web"
    propagate_at_launch = true
  }

  # Terraform cannot see this link on its own: servers need the internet route
  # to download Apache, so wait until the route table is attached first.
  depends_on = [aws_route_table_association.public]
}
