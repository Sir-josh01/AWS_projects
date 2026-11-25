# Project 11: Serverless Data Table (DynamoDB)

## Objective
Create a DynamoDB table, add and retrieve data using the console and AWS CLI, and use a Global Secondary Index.

## Why This Matters

Serverless doesn't mean there are no servers running in the background—it means you don't manage them. You don't pick virtual machine sizes, patch operating systems, manage disk space growth, or manually tune scaling rules when traffic spikes. The cloud provider handles the underlying infrastructure and scaling automatically, and you typically pay based on actual usage (requests/reads/writes and storage) rather than keeping idle servers running around the clock.   With DynamoDB, you never manage a database host or maintenance window. You define tables, keys, and indexes, and AWS scales capacity and distributes data across partitions behind the scenes.   

## 1. Table Setup
- Table: `Visitors`
- Partition key: `visitorId` (String)
- Capacity mode: On-Demand
![Dynamo table created](images/Screenshot%20(169).png)

## 2. Items Added in the Console
Describe the three sample items.
![Dynamo table created](images/Screenshot%20(169).png)
![Dynamo table created](images/Screenshot%20(170).png)

## 3. CLI Commands
Full file: [dynamodb-commands.txt](./dynamodb-CLI.md)
```bash
CLI commands are located in the link above "dynamodb-commands"
```

## 4. Global Secondary Index
Index `timestamp-index` and the query I used.
![Global Security Index](images/Screenshot%20(171).png)
![Global Security Index](images/Screenshot%20(172).png)
![Global Security Index](images/Screenshot%20(173).png)

## 5. Delete and Confirm
![Item gone from console](images/Screenshot%20(174).png)

## 6. Clean Up
Deleted the table.

## What I Learned
- DynamoDB is a serverless NoSQL database, with no servers to manage.
- On-Demand mode means I pay per request, with no capacity to plan.
- Items only need the partition key, and other attributes can vary.
- get-item fetches one item by key, and query finds items by key condition.
- A scan reads the whole table, so it gets slow and expensive on big tables.
- A GSI gives me another fast search path, but costs extra storage and writes.
- Reserved words like timestamp and name need # placeholders in expressions.
- DynamoDB suits fast lookups at scale, while RDS suits structured data and joins.
- The CLI needs the right region and the right IAM permissions.