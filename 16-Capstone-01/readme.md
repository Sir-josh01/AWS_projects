# Project 16: Capstone Foundation (Architecture and Terraform)

## Objective
Design a three-tier AWS architecture, draw it, and build the network, web tier and data tier with Terraform.

## Why This Matters
Explain in your own words why this layout (two AZs, public/private subnets, chained security groups) is used in real systems.
- Real systems use this layout because it turns a single point of failure into a layered, fault-tolerant perimeter:

- Two Availability Zones (high availability): An AZ is an isolated set of data centers. Spreading the ALB targets and compute across two AZs means a power, network, or hardware issue in one zone doesn't take the whole app offline—and AWS RDS multi-AZ setups rely on two private subnets in separate AZs for failover.

- Public vs. private subnets (blast-radius isolation): Only internet-facing entry points (like the ALB, or a NAT path if needed) sit in public subnets. Application servers and databases live in private subnets with no direct public IPs, so a browser or scanner can't reach the database directly even if a routing mistake happens.

- Chained security groups (least-privilege defense in depth): Instead of opening ports to IP ranges that shift, each layer trusts only the layer immediately in front of it (alb-sg allows HTTP 80 from the internet → web-sg allows 80 only from alb-sg → db-sg allows MySQL 3306 only from web-sg). If an app server is compromised, attackers still can't talk to the database from outside that chain, and your own laptop IP changes won't break tier-to-tier traffic.

## 1. Architecture Diagram
![Architecture diagram](./images/architecture-Diagram.drawio.png)

## 2. Terraform Project
Files: `variables.tf`, `main.tf`, `security.tf`, `web.tf`, `database.tf`, `outputs.tf`

## 3. Plan and Dependency Order
Plan: 16 to add (web tier), then 3 to add (database).
Full text: [plan-output.txt](./project-16/outputs.tf)

- Terraform builds the 16 web-tier resources first and the 3 database resources second—and within each batch, it creates resources in strict dependency order (each resource waits for the IDs or ARNs of the resources it references).

### Phase 1: Web Tier (16 to add) — Built Bottom-Up
- VPC & Networking Foundation:

- VPC (aws_vpc) comes first because every subnet, route table, gateway, and security group needs a vpc_id.

- Internet Gateway (aws_internet_gateway) and Public/Private Subnets (aws_subnet in AZ a and AZ b) follow once the VPC exists.

- Route Table (aws_route_table) and Route Table Associations (aws_route_table_association) connect the public subnets to the Internet Gateway.

- Chained Security Groups (alb-sg → web-sg):

- alb-sg is created first (allows HTTP port 80 from 0.0.0.0/0).

- web-sg follows because its ingress rule references alb-sg's ID (HTTP port 80 from alb-sg only).

- Load Balancer, Target Group & Listener:

- Application Load Balancer (ALB) (aws_lb) needs the public subnet IDs and alb-sg.

- Target Group (aws_lb_target_group) needs the VPC ID.

- Listener (aws_lb_listener) attaches last because it connects the ALB ARN to the Target Group ARN.

- Launch Template & Auto Scaling Group (ASG):

- Launch Template (aws_launch_template) needs web-sg and the AMI lookup.

- Auto Scaling Group (aws_autoscaling_group) builds last because it needs the Launch Template ID, the subnet IDs, and the Target Group ARN to register the EC2 instances automatically.

### Phase 2: Database Tier (3 to add) — Built After the Web Tier
- Because you applied the web tier first (and committed it to Git), the VPC, private subnets, and web-sg already exist in Terraform state. Terraform then builds the 3 RDS resources in order:

- DB Subnet Group (aws_db_subnet_group) — groups your two existing private subnets across AZ a and AZ b.

- DB Security Group (capstone-db-sg / aws_security_group) — references web-sg's ID so MySQL port 3306 is open only from the web servers.

- RDS Instance (aws_db_instance) — builds last because it requires both the DB Subnet Group name and the DB Security Group ID (and lets AWS manage the master password in Secrets Manager).

## 4. Web Tier Proof
Live URL (while running): `"http://capstone-alb-891990948.eu-north-1.elb.amazonaws.com"`
![ALB serving traffic](images/alb-serving.png)
How I confirmed load balancing across two instances:

## 5. Data Tier
![RDS settings](images/Screenshot%20(216).png)
![RDS settings](images/Screenshot%20(217).png)
Private subnets, public access off, security group allows only the web tier.

## 6. Cost and Right-Sizing
### What is free, what charges, and how I controlled costs.
- What can be free / covered: VPCs, subnets, security groups, and route tables have no base resource fee; depending on your account's AWS Free Tier terms (legacy 12-month allowances vs. newer credit-based Free Tier), micro EC2/RDS usage or credits can offset part of lab testing.   
- What charges: The Application Load Balancer (hourly + LCU usage), EC2 t3.micro instances in the ASG (around $0.0108/hr on-demand in eu-north-1, and running two instances doubles hourly compute), RDS instance hours and storage, and any NAT Gateway if you later add one for private outbound traffic.   
- How you controlled costs: Kept min_size = 2 only during verification, used burstable micro sizing and single-AZ RDS for the lab, avoided an always-on NAT Gateway in the current baseline, and run terraform destroy after capturing screenshots and grading evidence.

## 7. Architecture Decisions
See [README.md](README.md)
- Chained security groups (alb-sg → web-sg → db-sg) over IP allowlists so tier-to-tier access survives laptop IP changes.

- Multi-AZ private subnets for RDS isolation, keeping publicly_accessible = false and storing credentials in Secrets Manager.

- Phased Git checkpoints (Web Tier → Data Tier) to isolate 5–10 minute RDS applies.

## 8. Clean Up
Ran `terraform destroy` and confirmed nothing remained.

## What I Learned
Pick your points from the list above and write them in your own words.

- A three-tier design separates the web tier, the data tier and supporting services, so each can be secured and scaled on its own.
- Using two AZs keeps the application available if one data center fails.
- Security groups chained together (ALB, then web, then database) mean each layer accepts traffic only from the layer in front of it.
- The database lives in private subnets with public access off, so the internet can’t reach it.
- count built two subnets from one block, and depends_on forced the route table to exist before the servers booted.
- Splitting Terraform into files by tier keeps a large project readable.
- A plan that says 3 to add, 0 to change proves adding the database didn’t disturb what already existed.
- Letting AWS manage the database password keeps it out of my code and my Git history.
- Placing web servers in public subnets avoids a NAT Gateway cost, with a security trade-off I can explain.
- Cost optimization means right-sizing, tagging, avoiding idle resources, and destroying what I’m not using.
- A clear, labeled diagram shows my design to others faster than any description.