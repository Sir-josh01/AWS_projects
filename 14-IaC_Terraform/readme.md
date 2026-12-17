# Project 14: Deploy Your First Terraform Configuration

## Objective
Use Terraform to build a security group and an EC2 web server, modify them, and destroy them.

## Why This Matters
Explain in your own words what Infrastructure as Code is and why plan before apply is useful.

- Infrastructure as Code (IaC) means defining servers, firewalls, networks, and other cloud resources in version-controlled configuration files (like .tf files in Terraform) rather than clicking through a web console manually each time. Instead of treating infrastructure as one-off manual setup steps, your code becomes the repeatable blueprint for creating, updating, and destroying environments consistently.

- Running terraform plan before terraform apply is useful because it acts as a dry-run preview of what Terraform intends to change in your real cloud account before any API calls modify or delete resources. It lets you catch mistakes—such as unintended resource replacements, open firewall ports, or missing variables—while changes are still harmless on paper.

### Why Both Matter in Practice
- Repeatable & traceable setups: You can spin up the same security group and EC2 web server across environments or recreate it cleanly without forgetting a console setting, while tracking edits in Git.

- Safer changes with plan: Seeing + (add), ~ (in-place update), and - / -/+ (destroy or replace) ahead of time prevents accidental downtime or unwanted changes when you run terraform apply.

## 1. Installation
![terraform version](images/Screenshot%20(200).png)

## 2. The Configuration
Full file: [main.tf](./project-14-terraform/main.tf)
Explain in your own words the provider, the security group, the instance and the outputs.

- Provider (aws): Tells Terraform which cloud platform and region (eu-north-1) to talk to and manage resources in.

- Security group (aws_security_group.web_sg): Acts as a virtual firewall around the server—here allowing SSH (port 22) only from your IP, HTTP (port 80) from anywhere, and outbound traffic so the server can install packages.

- Instance (aws_instance.web): The virtual EC2 server (t3.micro running Amazon Linux 2023) that launches with your SSH key and runs user_data at startup to install and start Apache with your web page.

- Outputs (public_ip, website_url): Useful values Terraform prints in your terminal after apply finishes—like the server's public IP and ready-to-open browser URL—so you don't have to hunt for them in the console.

## 3. Init and Plan
`terraform plan` showed: Plan: 2 to add, 0 to change, 0 to destroy.

## 4. Apply
![terraform apply output](images/Screenshot%20(201).png)
![terraform apply output](images/Screenshot%20(202).png)
![terraform apply output](images/Screenshot%20(204).png)
Public IP from the output block: `IP: 197.211.57.82`

## 5. Modify the Configuration
What I changed, what plan showed (1 to change), and the result.
### Here is a quick breakdown of what a 1 to change Terraform cycle means for your setup:

- What you changed: You updated an attribute on an existing resource in your Terraform files (for example, changing my_ip in terraform.tfvars for the SSH ingress rule on aws_security_group.web_sg, or updating a tag/setting that supports in-place modification).

- What terraform plan showed (1 to change): Terraform compared your current .tf configuration and terraform.tfvars against terraform.tfstate and found 1 existing resource that can be updated in place (~ in the plan output) without destroying and recreating the instance or security group (0 to add, 1 to change, 0 to destroy).

- The result: Running terraform apply and typing yes applies that single attribute update to AWS (Apply complete! Resources: 0 added, 1 changed, 0 destroyed.), keeping your running t3.micro web server ([http://16.16.64.32/](http://16.16.64.32/) or your newly created instance URL) and existing Apache/CloudWatch setup intact without downtime or a new public IP change.

## 6. Destroy
Both resources removed, confirmed in the console.
![terraform destroy output](images/Screenshot%20(203).png)
![terraform destroy output](images/Screenshot%20(204).png)
![terraform destroy output](images/Screenshot%20(205).png)


## What I Learned
- Terraform builds cloud resources from code, which is called Infrastructure as Code.
- init downloads the provider, plan previews, apply builds, and destroy removes.
- I read the plan first, and Plan: 2 to add told me exactly what would be created.
- A variable keeps my IP out of the code I share.
- A data source reads information (like the latest AMI) without creating anything.
- Terraform removes the default outbound rule, so I had to define it, or the server couldn't install Apache.
- The state file records what Terraform built, and I must never delete it or commit it.
- Changing a tag was an in-place update, and Terraform changed only the difference.
- destroy removed everything in the right order, with a clean teardown.
- .gitignore stops big or sensitive files, like the .terraform folder and state, from reaching GitHub.