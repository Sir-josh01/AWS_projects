# Project 13: Monitoring and Alerting with CloudWatch

## Objective
Monitor an EC2 instance with CloudWatch, send alerts through SNS, ship logs, and build a dashboard.

## Why This Matters
Monitoring and alerts keep a system healthy by turning raw activity—like CPU spikes, memory pressure, disk usage, and HTTP errors—into visible signals and timely notifications before small issues become outages. Monitoring gives you visibility into how your server behaves over time and during stress tests, while alerts notify you automatically when a metric crosses a threshold so you do not have to stare at graphs all day.

Memory and disk usage need the CloudWatch Agent because default EC2 metrics only observe the instance from the outside hypervisor level. The hypervisor can see metrics like CPU utilization and network or disk I/O at the virtualization layer, but it cannot see inside the guest operating system to measure how much RAM is actively used or how full the mounted filesystems (used_percent) are—the agent runs inside the OS to read those kernel/filesystem counters and publish them to CloudWatch.

Why Each Piece Matters
Monitoring: Shows baseline behavior, reveals how resources respond under load, and helps you trace problems when requests fail or slow down.

Alerts: Turn passive graphs into early warnings (for example, high CPU, low free disk space, or repeated HTTP 404/500 responses) so you can act quickly.

CloudWatch Agent for memory and disk: Bridges the gap between the guest OS and CloudWatch by collecting in-OS memory and disk utilization metrics that basic EC2 monitoring does not expose by default.

## 1. Server and CloudWatch Agent
- t3.micro with Apache
- IAM role: CloudWatchAgentServerPolicy
- Agent config: [cloudwatch-agent-config.json](cloudwatch-agent-config.json)

## 2. SNS Topic and Alarm
- Topic `ops-alerts` with a confirmed email subscription
- Alarm `high-cpu-alarm`: CPUUtilization > 70% for 5 minutes, notifies `ops-alerts`
![Alert configuration](images/Screenshot%20(190).png)
![Alert configuration](images/Screenshot%20(192).png)
![Alert configuration](images/Screenshot%20(193).png)


## 3. Triggering the Alarm
How I stressed the CPU and what happened.
![Alert email](images/Screenshot%20(195).png)
![Alert email](images/Screenshot%20(196).png)

## 4. Log Shipping
Apache access log sent to log group `/bootcamp/httpd/access_log`.
![Apache installation](images/Screenshot%20(185).png)
![Apache installation](images/Screenshot%20(187).png)
![Apache installation](images/Screenshot%20(188).png)
![Apache installation](images/Screenshot%20(189).png)


## 5. Dashboard
![Dashboard](images/Screenshot%20(197).png)
![Dashboard](images/Screenshot%20(198).png)

## 6. Clean Up
Deleted the dashboard, alarm, topic, log group and instance.

## What I Learned
CloudWatch collects metrics (numbers) and logs (text) from my resources.
EC2 reports CPU by default, but memory and disk need the CloudWatch Agent.
The agent needs an IAM role, or its data never arrives.
An alarm watches a metric against a threshold and changes state (OK, In alarm, Insufficient data).
SNS delivers the alarm message, and an email subscription must be confirmed first.
A t3.micro has 2 cores, so I needed two stress processes to push CPU above 70%.
Shipping logs to CloudWatch keeps them even if the server is terminated.
A dashboard puts metrics and logs on one screen, and it must be saved.
Alarms and dashboards let me find problems before users complain.