import json
import uuid
from datetime import datetime, timezone

import boto3

# Connect to the DynamoDB table created in Project 11
dynamodb = boto3.resource("dynamodb")
table = dynamodb.Table("Visitors")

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
        "body": json.dumps(body),
    }


def lambda_handler(event, context):
    try:
        # Through API Gateway, the data arrives as TEXT inside event["body"].
        # In the Lambda console test, the event IS the data itself.
        if event.get("body"):
            data = json.loads(event["body"])
        else:
            data = event

        name = data.get("name")
        if not name:
            return respond(400, {"error": "name is required"})

        # Build the new visitor record
        item = {
            "visitorId": str(uuid.uuid4()),  # unique ID, so records never overwrite each other
            "name": name,
            "timestamp": datetime.now(timezone.utc).isoformat(),
            "message": data.get("message", ""),
        }

        # Save it to DynamoDB
        table.put_item(Item=item)

        return respond(201, {"message": "Visitor saved", "visitor": item})

    except json.JSONDecodeError:
        return respond(400, {"error": "Request body must be valid JSON"})
    except Exception as error:
        print("ERROR:", error)  # this shows up in CloudWatch Logs
        return respond(500, {"error": "Something went wrong"})
