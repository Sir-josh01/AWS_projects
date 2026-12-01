import json

import boto3

# Connect to the DynamoDB table created in Project 11
dynamodb = boto3.resource("dynamodb")
table = dynamodb.Table("visitors")

# These headers let a browser on another website call this API (CORS)
HEADERS = {
    "Content-Type": "application/json",
    "Access-Control-Allow-Origin": "*",
}


def respond(status_code, body):
    """Build the response format that API Gateway expects."""
    return {
        "statusCode": status_code,
        "headers": HEADERS,
        # default=str protects us if DynamoDB returns a number type
        "body": json.dumps(body, default=str),
    }


def lambda_handler(event, context):
    try:
        # A scan reads the whole table. Fine for a small lab table.
        response = table.scan()
        items = response.get("Items", [])

        # DynamoDB returns data in pages. Keep reading until there are no more pages.
        while "LastEvaluatedKey" in response:
            response = table.scan(ExclusiveStartKey=response["LastEvaluatedKey"])
            items.extend(response.get("Items", []))

        return respond(200, {"count": len(items), "visitors": items})

    except Exception as error:
        print("ERROR:", error)  # this shows up in CloudWatch Logs
        return respond(500, {"error": "Something went wrong"})
