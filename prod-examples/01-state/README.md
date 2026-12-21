# 01 · Bootstrap remote state

Use a dedicated S3 bucket when multiple people or a pipeline manage Terraform. This root creates the storage. Each workload opts into locking through its own [backend configuration](../../docs/remote-state.md).

**Prerequisites** — Follow the [sandbox setup](../README.md). Choose a project and environment for the state owner. No VPC is required. Protect the bootstrap state separately.

The [bucket module](../../modules/private-bucket/README.md) generates a unique name, enables versioning and SSE-S3, rejects plaintext requests, disables ACLs and blocks public access. There is no automatic expiration of state history. The outputs are `bucket_name` for backend configuration and `bucket_arn` for IAM policies.

## Verify after apply

```sh
bucket=$(terraform output -raw bucket_name)
aws s3api get-bucket-versioning --bucket "$bucket"
aws s3api get-public-access-block --bucket "$bucket"
```

Expect `Enabled` and all four flags set to true. Follow the [migration guide](../../docs/remote-state.md) for one workload. Compare the state key with the adjacent lock object during an operation.

**Costs and cleanup** — Storage grows with the number of versions and requests. Keep the bucket while any workload depends on it. After an approved migration and backup, check for all object versions and delete markers. Terraform will refuse to empty the bucket automatically. Retire this stack last.
