# Project 15: Provision a Multi-Tier Network with Terraform

## Objective
Build a VPC with a public and a private subnet, an internet gateway and a route table using Terraform.

## Why This Matters
Explain in your own words why Terraform plans, dependencies and variables make network changes safer.

## 1. Project Structure
- `variables.tf`: region, vpc_cidr, public_subnet_cidr, private_subnet_cidr
- `main.tf`: VPC, two subnets, internet gateway, route table, association
- `outputs.tf`: VPC ID and subnet IDs

## 2. Plan
Plan: 6 to add, 0 to change, 0 to destroy.
![terraform plan](images/Screenshot%20(206).png)
![terraform plan](images/Screenshot%20(207).png)
Full text: [plan-output.txt](./terraform-network/plan-output.txt)

## 3. Dependency Order
Terraform builds resources in dependency order, not necessarily in the order they appear in your .tf files or outputs.tf. For your network setup (Project 15), the VPC (aws_vpc) comes first, followed by the subnets (aws_subnet for public and private), and outputs are evaluated last once all referenced resources exist.

### Why That Order Happens
- VPC first (aws_vpc): A VPC is the isolated network boundary itself. Subnets cannot exist in AWS without a vpc_id, so Terraform must create or resolve the VPC before it can create any subnet inside it.

- Subnets second (aws_subnet): Both the public and private subnets depend on the VPC's ID (and any routing/gateway setup that attaches to that VPC). Terraform can often create independent subnets in parallel once the VPC is ready.

- Routing / security attachments (if present): Route tables, internet gateways, NAT gateways, and security groups tied to that VPC follow once their target IDs are known.

- Outputs last (outputs.tf): Outputs only read values after apply finishes—which is also why an undeclared or invalid reference in outputs.tf blocks validate/plan/apply before anything is printed.

## 4. Apply and Console Check
![terraform apply](images/Screenshot%20(208).png)
![terraform apply](images/Screenshot%20(209).png)
Full text: [apply-output.txt](./terraform-network/apply-output.txt)

## 5. Outputs
![terraform output](images/Screenshot%20(210).png)

## 6. Deliberate Change
What I changed, whether Terraform proposed an update or a replacement, and why.
![replace plan](images/Screenshot%20(211).png)
![replace plan](images/Screenshot%20(212).png)

## 7. Destroy
All six resources removed, confirmed in the console.

## What I Learned
- Pick your points from the list above and write them in your own words.
- Splitting Terraform into variables.tf, main.tf and outputs.tf keeps a project readable and reusable.
- Variables let me change the region or CIDR ranges without editing the resources.
- When one resource refers to another, Terraform builds them in the right order automatically.
- terraform plan -out=tfplan saves a plan, and applying it builds exactly what I reviewed.
- A subnet is public only because its route table has a route to the internet gateway, and I linked them with an association.
- The private subnet had no association, so it used the VPC's default route table with no internet.
- Adding outputs didn't change any infrastructure.
- Changing a subnet's CIDR forced a destroy-and-recreate, because AWS can't edit a subnet's IP range.
- A resource that depends on a replaced resource (the association) is replaced too.
- Changing a tag is an in-place update, but changing a CIDR is a replacement, so I always read the plan.
- terraform destroy removed all six resources in reverse order with one command.