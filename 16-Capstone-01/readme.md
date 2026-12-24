# Project 16: Capstone Foundation (Architecture and Terraform)

## Objective
Design a three-tier AWS architecture, draw it, and build the network, web tier and data tier with Terraform.

## Why This Matters
Spreading compute and subnets across two Availability Zones prevents a single data-center fault from taking the app down, public/private subnet separation keeps the database off the internet even if routing drifts, and chained security groups (`alb-sg` -> `web-sg` -> `db-sg`) enforce least privilege without hardcoding shifting IP addresses.

## 1. Architecture Diagram
![Architecture diagram](images/architecture-Diagram.drawio.png)

## 2. Terraform Project
Files: `variables.tf`, `main.tf`, `security.tf`, `web.tf`, `database.tf`, `outputs.tf`

## 3. Plan and Dependency Order
Plan: 16 to add (web tier), then 3 to add (database).
Full text: [plan-output.txt](project-16/plan-output.txt)
Terraform builds resources in dependency order rather than file order:
- **Web tier (16 to add):** VPC first -> Internet Gateway, public/private subnets, and route tables -> `alb-sg` -> `web-sg` (references `alb-sg`) -> ALB, target group, and listener -> launch template -> Auto Scaling Group (waits for launch template, subnets, and target group).
- **Database tier (3 to add):** DB subnet group (uses existing private subnets) -> `capstone-db-sg` (references `web-sg` on port `3306`) -> RDS instance (waits for both the subnet group and security group).

## 4. Web Tier Proof
Live URL (while running): `http://capstone-alb-891990948.eu-north-1.elb.amazonaws.com`
![ALB serving traffic](images/Screenshot%20(216).png)
![ALB serving traffic](images/Screenshot%20(217).png)
How I confirmed load balancing across two instances: Verified both targets were `healthy` in `capstone-tg`, refreshed `http://<ALB-DNS>` (and/or ran `curl -s http://<ALB-DNS> | grep "Served by"` six times) to observe alternating instance IDs/AZs, and confirmed the two instances sat in different AZs with `web-sg` allowing HTTP `80` only from `alb-sg`.

## 5. Data Tier
![RDS settings](images/rds-private-1.png)
![RDS settings](images/rds-private-2.png)
![RDS settings](images/rds-private-3.png)
Private subnets, public access off, security group allows only the web tier.
- DB subnet group spans both private subnets; `Publicly accessible` is `No`; `capstone-db-sg` allows MySQL (`3306`) only from `capstone-web-sg`; master credentials are generated/stored in AWS Secrets Manager rather than Terraform code or Git; `db_endpoint` is unreachable from a laptop.

## 6. Cost and Right-Sizing
- **What is free:** VPCs, subnets, route tables, and security groups have no base fee; depending on account Free Tier/credit terms (legacy 12-month allowances vs. post-July 2025 credit plans), part of micro EC2/RDS or storage usage may be offset.
- **What charges:** Application Load Balancer (hourly + LCU), EC2 `t3.micro` instances in the ASG (x2 baseline, e.g. ~$0.0104/hr+ depending on region/terms), RDS `db.t3.micro` compute + storage, and any NAT Gateway if added (~$0.046/hr + per-GB processing in `eu-north-1`, plus public IPv4 fees).
- **How I controlled costs:** Used micro instance sizing, omitted an always-on NAT Gateway in the lab baseline, tagged resources, set budget alerts, and ran `terraform destroy` after verification.

## 7. Architecture Decisions
See [README.md](project-16/README.md) (decisions 1–6: 2 AZs, public/private subnets, no NAT Gateway, chained security groups, single-AZ `db.t3.micro` with no final snapshot, and AWS-managed DB password).

## 8. Clean Up
Ran `terraform destroy` and confirmed nothing remained.

## What I Learned
- **Dependency-driven builds:** Terraform orders creation by resource references, not file names—so catching undeclared or unquoted outputs early saves wasted apply cycles.
- **Layered network defense:** Combining two AZs, public/private subnets, and chained security groups (`alb-sg` → `web-sg` → `db-sg`) keeps databases off the internet without brittle IP allowlists.
- **Safer rollouts & secrets:** Committing a working web-tier checkpoint before adding RDS isolates 5–10 minute database changes, while AWS-managed Secrets Manager credentials keep passwords out of code and Git history.
- **Practical cost discipline:** Skipping an always-on NAT Gateway, right-sizing to micro instances, and running `terraform destroy` after verification keep capstone spending minimal.