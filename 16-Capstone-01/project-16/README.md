# Capstone: Three-Tier Web Application on AWS

Built with Terraform in `eu-north-1`.

![Architecture diagram](../images/architecture-Diagram.drawio.png)

## 1. What this project is
Write 2 to 3 sentences in your own words: what the application is, who it is for,
and what the three tiers are (web, data, plus storage and monitoring planned).


## 2. Architecture at a glance
| Layer | Service | Where it lives | Status |
|-------|---------|----------------|--------|
| Network | VPC 10.0.0.0/16, IGW, route table | 2 AZs | Built |
| Web tier | ALB + Auto Scaling Group (min 2, max 4) | 2 public subnets | Built |
| Data tier | RDS MySQL (db.t3.micro) | 2 private subnets | Built |
| Static assets | S3 | Regional service | Planned |
| Monitoring | CloudWatch | Regional service | Planned |

## 3. Architecture decisions
For each decision, what was chosen, why, and the trade-off.

### Decision 1: Two Availability Zones
- **Chose:** Spread networking, ALB targets, and Auto Scaling capacity across two AZs in `eu-north-1`.
- **Why:** Prevents a single data-center outage from taking the entire web tier offline and satisfies AWS subnet-group redundancy requirements.
- **Trade-off:** Slightly more configuration and cross-AZ data-transfer awareness than a single-AZ lab.

### Decision 2: Public and private subnets
- **Chose:** Place the ALB and ASG web instances in public subnets, and keep RDS MySQL in private subnets with no public access.
- **Why:** Keeps the database unreachable directly from the internet and limits the blast radius if an edge component is misconfigured.
- **Trade-off:** Direct administrative debugging to private resources is more restricted, requiring controlled paths rather than public database endpoints.

### Decision 3: Web servers in public subnets (no NAT Gateway)
- **Chose:** Run the web instances in public subnets with an Internet Gateway instead of placing them behind a NAT Gateway.
- **Why:** A NAT Gateway adds a constant hourly charge (around $0.046/hour in `eu-north-1` plus per-GB processing—roughly $33+/month before IPv4 fees), which is heavy for a short-lived capstone lab.
- **Trade-off:** Production systems typically keep compute in private subnets behind NAT Gateway(s) (or VPC endpoints) so instances do not carry public exposure for outbound updates or dependencies.

### Decision 4: Security groups that point to other security groups
- **Chose:** internet -> ALB -> web servers -> database, each layer accepting traffic only from the one before it
- **Why:** Enforces least privilege by identity rather than brittle IP allowlists, so laptop IP changes do not break tier-to-tier communication.
- **Trade-off:** Slightly harder to trace at a glance when troubleshooting, and a compromised tier still has access to whatever downstream port its security group allows.

### Decision 5: RDS settings (single AZ, small instance, no final snapshot)
- **Chose:** Single-AZ `db.t3.micro` MySQL with final snapshot skipped for teardown.
- **Why:** Keeps lab spend low and avoids lingering snapshot storage charges after grading.
- **Trade-off:** No automatic standby failover or retained backup after `terraform destroy`. Enable Multi-AZ and final snapshots for production, staging with real user data, or any database you cannot rebuild from migrations/seeds.

### Decision 6: Database password managed by AWS
- **Chose:** Let AWS generate and store the master credential (e.g., via Secrets Manager / AWS-managed credentials) rather than hardcoding it in `.tf` files.
- **Why:** Prevents secrets from leaking into source code or Git history.
- **Trade-off:** Adds IAM/secrets wiring and rotation awareness for applications connecting to the database.

## 4. Cost and right-sizing
- Instance sizes chosen and why: Burstable micro sizing (`t3.micro` / `db.t3.micro`) fits low-traffic verification without paying for oversized compute, with ASG bounded to `min 2, max 4` only to prove multi-AZ distribution.
- Which parts stay free, and which parts charge by the hour: VPCs, subnets, route tables, and security groups have no base hourly fee; ALB runs hourly + LCU usage, EC2 and RDS bill by instance hours/storage (subject to your account's Free Tier eligibility or credits), and S3/CloudWatch scale mostly with storage, requests, and log volume.
- How I keep costs under control (tags, budget alert, destroy when finished): Tag resources by project/environment, keep an AWS Budgets billing alert active, avoid idle NAT Gateways, and run `terraform destroy` once screenshots and verification are complete.
- Well-Architected Cost Optimization pillar: one idea from it that I applied: **Right-sizing and eliminating unutilized spend**—deferring always-on NAT Gateway/monitoring extras until needed and tearing down the lab after testing.

## 5. How to deploy
```bash
terraform init
terraform plan -out=tfplan
terraform apply tfplan
```
To tear everything down: `terraform destroy`

## 6. What comes next
List what is still to build (S3 bucket for assets, CloudWatch alarms and dashboard) and why.

- S3 bucket for assets: Offload static images, CSS, and downloads from EC2 disks so web instances stay stateless and cheaper to scale.

- CloudWatch alarms and dashboard: Centralize ALB 5xx/target-health metrics, EC2 CPU, RDS connections/storage, and logs so regressions are caught before users report them.
