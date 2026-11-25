# AWS DynamoDB CLI Operations (`visitors` Table)

Practical AWS CLI reference for performing CRUD and Query operations against an Amazon DynamoDB table (`visitors`) in `eu-north-1` from **Windows PowerShell**.

---

## Table & Environment Overview

- **Region:** `eu-north-1` (Europe — Stockholm)
- **Table Name:** `visitors`
- **Primary Partition Key:** `visitorID` (`String`)
- **Global Secondary Index (GSI):** `timestamp-index` (Partition Key: `timestamp` (`String`), Projection: `ALL`)
- **Shell Note:** Windows PowerShell strips double quotes from inline JSON arguments (`--item`, `--key`, `--expression-attribute-values`, `--expression-attribute-names`). All JSON payloads below are passed via `file://` references to preserve valid JSON syntax.

---

## Functions & Problems Solved

- **Problem Solved:** Eliminates `ParamValidation` quote-stripping errors in Windows PowerShell and enables non-primary-key lookups by timestamp without full-table scans.
- **Core Operations Implemented:**
  - `put-item`: Inserts a visitor record using a structured JSON payload (`item.json`).
  - `get-item`: Retrieves a single visitor record directly by `visitorID` (`key.json`).
  - `delete-item`: Removes a record by `visitorID` and returns the deleted attributes (`ALL_OLD`).
  - `query` (Base Table): Queries records directly against the `visitorID` partition key.
  - `query` (GSI `timestamp-index`): Queries records by `timestamp` using expression attribute aliases (`#ts`) to avoid reserved-keyword collisions.
- **Challenges Encountered & Resolved:**
  - **Region Mismatch (`ResourceNotFoundException`):** Explicitly passed `--region eu-north-1` instead of relying on default `us-east-1` CLI settings.
  - **Key Casing (`ValidationException`):** Matched exact case-sensitive partition key naming (`visitorID` vs. `visitorId`).
  - **PowerShell JSON Parsing (`ParamValidation`):** Replaced inline JSON strings with `file://` JSON files.
  - **Reserved Keyword (`timestamp`):** Mapped `#ts` to `timestamp` via `--expression-attribute-names`.

---

## Supporting JSON Files

### `item.json`
```json
{
  "visitorID": {"S": "v-004"},
  "name": {"S": "Ngozi"},
  "timestamp": {"S": "2026-11-14T10:00:00Z"},
  "message": {"S": "Added from the CLI!"}
}
```


## key.json
```json
{
  "visitorID": {"S": "v-004"}
}
```

## names.json
```JSON
{
  "#ts": "timestamp"
}

```

## values.json (Base Table Query)
```JSON
{
  ":v": {"S": "v-004"}
}
```

## values.json (GSI timestamp-index Query)
```JSON
{
  ":t": {"S": "2026-11-14T10:00:00Z"}
}
```

## 1. Put Item (put-item)
Command:

## PowerShell
aws dynamodb put-item --region eu-north-1 --table-name visitors --item file://item.json
Output:

## Plaintext
(No error output returned — item "v-004" successfully written to visitors)
2. Get Item (get-item)
Command:

## PowerShell
aws dynamodb get-item --region eu-north-1 --table-name visitors --key file://key.json
Output:

``` JSON
{
    "Item": {
        "message": {
            "S": "Added from the CLI!"
        },
        "visitorID": {
            "S": "v-004"
        },
        "name": {
            "S": "Ngozi"
        },
        "timestamp": {
            "S": "2026-11-14T10:00:00Z"
        }
    }
}

```

## 3. Delete Item (delete-item)
Command:

## PowerShell
aws dynamodb delete-item --region eu-north-1 --table-name visitors --key file://key.json --return-values ALL_OLD
Output:

```JSON
{
    "Attributes": {
        "message": {
            "S": "Added from the CLI!"
        },
        "visitorID": {
            "S": "v-004"
        },
        "name": {
            "S": "Ngozi"
        },
        "timestamp": {
            "S": "2026-11-14T10:00:00Z"
        }
    }
}
```

## 4. Query — Base Table (visitorID)
Command:

PowerShell
aws dynamodb query --region eu-north-1 --table-name visitors --key-condition-expression "visitorID = :v" --expression-attribute-values file://values.json
Output:

```JSON
{
    "Items": [
        {
            "message": {
                "S": "Added from the CLI!"
            },
            "visitorID": {
                "S": "v-004"
            },
            "name": {
                "S": "Ngozi"
            },
            "timestamp": {
                "S": "2026-11-14T10:00:00Z"
            }
        }
    ],
    "Count": 1,
    "ScannedCount": 1,
    "ConsumedCapacity": null
}
``` 

## 5. Query — Global Secondary Index (timestamp-index)
Command:

PowerShell
aws dynamodb query --region eu-north-1 --table-name visitors --index-name timestamp-index --key-condition-expression "#ts = :t" --expression-attribute-names file://names.json --expression-attribute-values file://values.json
Output:

```JSON
{
    "Items": [
        {
            "message": {
                "S": "Added from the CLI!"
            },
            "visitorID": {
                "S": "v-004"
            },
            "name": {
                "S": "Ngozi"
            },
            "timestamp": {
                "S": "2026-11-14T10:00:00Z"
            }
        }
    ],
    "Count": 1,
    "ScannedCount": 1,
    "ConsumedCapacity": null
}
```