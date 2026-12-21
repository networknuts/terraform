# Move one workload to S3 state

Keep the bootstrap state outside the bucket it manages. Use a separately secured backend for that root or retain its encrypted, access-controlled state backup. Never put live application objects and state in the same bucket.

1. Deploy [01-state](../prod-examples/01-state/README.md) once. Confirm versioning and record the bucket name.
2. In the workload root, stop concurrent changes. Back up any existing state securely. The following example assumes the files do not already exist and that you are starting in the repository root.

```sh
cd prod-examples/03-s3
terraform -chdir=../01-state output -raw bucket_name
cp ../../docs/backend.tf.example backend.tf
cp ../../docs/backend.tfbackend.example workload.tfbackend
```

3. Edit `workload.tfbackend`. Set the bucket, its region, the expected backend account and a **unique** key such as `nnstore/dev/ap-south-1/03-s3/terraform.tfstate`. Do not reuse the same key across roots. Leave encryption and `use_lockfile` enabled. Keep the non-secret `backend.tf` declaration with the workload in your deployment repository. Distribute the ignored backend values through your normal configuration process.
4. For a new workload, run `terraform init -backend-config=workload.tfbackend`. To migrate existing local state instead, run the following and confirm the source and destination at the prompt.

```sh
terraform init -migrate-state -backend-config=workload.tfbackend
terraform state list
terraform plan -lock-timeout=2m
```

Compare the resource addresses with your backup. Investigate an unexpected full creation plan before continuing. Each new checkout needs the same backend configuration during initialization.

## Limit access

Following the [S3 backend permissions guide](https://developer.hashicorp.com/terraform/language/backend/s3), grant the execution role `s3:ListBucket` on the bucket scoped to its prefix, `s3:GetObject` and `s3:PutObject` on its state key, plus `s3:GetObject`, `s3:PutObject` and `s3:DeleteObject` on the adjacent `.tflock` object. This assumes the default workspace. Keep recovery and bucket administration permissions separate. A DynamoDB lock table is unnecessary with this configuration.

## Recovery

For a lock timeout, identify the owner and confirm the previous run has stopped. Avoid disabling locking. For corrupted state, pause writers, preserve the current version and compare S3 versions against the last approved run. Have the state owner restore a verified version, then reconcile with a reviewed plan before enabling writes. Migrate or archive all workloads before retiring the bucket.
