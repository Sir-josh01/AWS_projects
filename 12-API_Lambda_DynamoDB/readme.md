# Project 12: Serverless REST API

## Objective
Build a serverless API using Lambda, API Gateway and DynamoDB.

## Why This Matters
- Serverless means you write and deploy application code without managing, provisioning, or patching the underlying servers yourself. The cloud provider runs your code on demand, scales it automatically with incoming traffic, and bills you only for active execution time and resources used rather than idle server hours.

- Least privilege means granting an IAM execution role only the exact permissions required to complete its specific job—nothing more. Even if a function or credential is compromised or behaves unexpectedly, limiting access to specific actions and resources (like dynamodb:PutItem or dynamodb:Scan on one specific DynamoDB table) keeps the blast radius small.

- How Both Fit Together
Serverless execution: Functions start, run, and scale dynamically per request, so runtime boundaries stay short-lived and event-driven.

- Scoped IAM role: Each function gets its own role tied only to the services and ARNs it touches, preventing accidental edits or unauthorized reads across other tables or AWS resources.

- Clearer debugging and auditability: Tight permissions make configuration errors explicit (such as AccessDeniedException when a required action or table ARN is missing) instead of silently succeeding on overly broad access.

## 1. Lambda Function and Role
- Function: `visitor-api` (Python)
- Role permissions: PutItem, GetItem, Scan on the Visitors table only
Full file: [visitor_api.py](./visitor_api.py)

## 2. Console Test
Describe the test event and the result.
![Table and Method](images/Screenshot%20(177).png)
![Table and Method](images/Screenshot%20(178).png)


## 3. API Gateway
- REST API with `POST /visitors`
- Deployed to the `prod` stage, CORS enabled
- Invoke URL: `https://ryzh1wl0yj.execute-api.eu-north-1.amazonaws.com/Dev`
- Invoke URL: `https://ryzh1wl0yj.execute-api.eu-north-1.amazonaws.com/Prod`

## 4. Live Test: POST and GET
![curl POST and GET](images/Screenshot%20(180).png)
![curl POST and GET](images/Screenshot%20(181).png)


## 5. Second Lambda and GET Route
Full file: [list_visitors.py](./list_visitors.py)

## 6. Clean Up
Deleted the API, Lambda functions and table.

## What I Learned
- Lambda runs code only when triggered, with no servers to manage.
- A Lambda's execution role decides what it can do, so I give it only the permissions it needs.
- API Gateway turns a web request into a Lambda call and returns the reply.
- With Lambda proxy integration, my code must build the full response (status code, headers, body).
- Data from API Gateway arrives as text in event["body"], so I must parse it.
- I must Deploy the API to a stage, and redeploy after every change.
- CORS lets web pages from other sites call my API, and it needs an OPTIONS method and response - headers.
- Testing the Lambda alone first helps me find where a problem is.
- CloudWatch Logs show the real error behind a vague "Internal server error".
- A public API without authentication is open to anyone, so real APIs add authentication and rate limits.