# 03 · Private application uploads

Use this as a first deployment. Follow the [walkthrough](../README.md#first-deployment). No network, existing bucket or IAM user is required. The [shared bucket module](../../modules/private-bucket/README.md) supplies access and encryption controls. This root adds a lifecycle rule to remove incomplete multipart uploads after seven days and noncurrent versions after 90 days. Current objects have no age-based expiration.

Use `bucket_name` in an upload client and `bucket_arn` when scoping IAM permissions. Grant only the required operations and prefix to the application's role.

## Verify after apply

```sh
bucket=$(terraform output -raw bucket_name)
aws s3api get-bucket-encryption --bucket "$bucket"
aws s3api get-bucket-versioning --bucket "$bucket"
aws s3api get-bucket-lifecycle-configuration --bucket "$bucket"
aws s3api get-public-access-block --bucket "$bucket"
```

Check for `AES256`, enabled versioning, the two lifecycle actions and four true public access flags. Compare this plan with [01-state](../01-state/README.md). Why should the two buckets have different retention rules?

**Costs and cleanup** — Requests, transfers and every retained version can cost money. These verification commands do not upload objects. If you add lab data, archive anything needed, then remove all lab versions and delete markers before [teardown](../README.md#clean-up). A simple object delete can leave previous versions behind.
