# 07 · Private PostgreSQL

Follow the [network handoff](../README.md#connect-network-dependent-labs). Choose a unique `snapshot_suffix` for this deployment. The [db.t4g.micro class](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/Concepts.DBInstanceClass.Support.html) is a classroom starting point. Check regional availability and size for your workload.

PostgreSQL 17 runs in the database tier. Storage is encrypted and can grow from 20 to 100 GiB. Backups cover 14 days and CloudWatch retains database and upgrade logs for 30 days. Multi-AZ defaults to true. The sample explicitly selects Single-AZ for a cheaper dev lab. The production input check rejects that choice.

[RDS manages the master password](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/rds-secrets-manager.html). Terraform exposes only the secret ARN. Use a separate least-privilege login for the application. The optional `client_security_group_id` grants a network path on TCP 5432 to hosts that attach it. Use certificate verification when connecting.

## Verify after apply

```sh
terraform output endpoint
aws rds describe-db-instances --query 'DBInstances[].[DBInstanceIdentifier,PubliclyAccessible,MultiAZ,StorageEncrypted,BackupRetentionPeriod]' --output table
aws secretsmanager describe-secret --secret-id "$(terraform output -raw master_secret_arn)" --query '[Name,RotationEnabled]'
```

Locate your project's row. Verify public access is false, storage encryption is true and Multi-AZ matches your selection. The last command inspects secret metadata without reading the password.

**Costs and cleanup** — Instances, standby capacity, storage, log ingestion, secrets and retained snapshots incur charges. Disconnect client groups first. Confirm the final snapshot name is unused, then disable deletion protection in a separate apply. [Destroy](../README.md#clean-up) creates a final snapshot and removes the managed log groups. Archive required logs first. Review the retained snapshot separately after the lab.
