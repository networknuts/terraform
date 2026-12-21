# 04 · Customer orders in DynamoDB

Use the [sandbox workflow](../README.md) without a VPC. The orders table uses string keys. `customer_id` selects the partition and `order_id` sorts orders within it. Query by customer to list their orders. Supply both keys for a single order. If chronological order matters, design the sort key accordingly.

Capacity is on demand. Encryption, point-in-time recovery and deletion protection are enabled. Give the application only the actions it needs on `table_arn`.

## Verify after apply

```sh
table=$(terraform output -raw table_name)
aws dynamodb describe-table --table-name "$table" --query 'Table.[KeySchema,DeletionProtectionEnabled,TableStatus]'
aws dynamodb describe-continuous-backups --table-name "$table"
aws dynamodb query --table-name "$table" --key-condition-expression 'customer_id = :id' --expression-attribute-values '{":id":{"S":"student-01"}}'
```

Expect an active table with protection enabled. A new table has no matching orders. Compare this query to a full table scan and discuss why a very busy customer could create uneven load.

**Costs and cleanup** — Reads, writes, storage and recovery backups are metered. Export required data before teardown. Set `deletion_protection = false` and apply that change before [destroying the table](../README.md#clean-up).
