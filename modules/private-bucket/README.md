# Private, versioned S3 bucket

Shared by [state storage](../../prod-examples/01-state/README.md) and [application files](../../prod-examples/03-s3/README.md). The caller supplies the AWS provider, tags and a lowercase `prefix` ending in a dash. The provider adds a unique suffix. Outputs are `name` and `arn`.

```hcl
module "files" {
  source = "../../modules/private-bucket"
  prefix = "shop-dev-files-"
}
```

The module owns the entire bucket policy. It denies insecure transport, blocks public access, disables ACLs, enables versioning and configures SSE-S3. Grant application permissions separately through scoped IAM policies. Merge any required bucket policy statements into the existing policy to avoid conflicting policy resources.

The bucket cannot be force-emptied by Terraform. Retention belongs to the caller so a data cleanup rule cannot expire state history by accident. Review organizational requirements for customer-managed keys, replication, audit events and object retention before use.
