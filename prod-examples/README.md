# Running the AWS examples

Pick one directory. The numbers group related labs. You can run **01 through 05 independently**. The last three use the outputs of [02-network](02-network/README.md).

```mermaid
flowchart LR
  net["02 · VPC"] -->|app subnets| host["06 · EC2"]
  net -->|database subnets| db["07 · RDS"]
  net -->|public and app subnets| web["08 · HTTPS fleet"]
  db -. optional client group .-> host
  db -. optional client group .-> web
```

The [state bucket](01-state/README.md) is optional for an individual lab. Use a [remote backend](../docs/remote-state.md) before collaborating. Keep separate state for each project, environment, region and root. Changing `environment` alone can replace resources in the current state.

## Prepare a sandbox

1. Use a dedicated training account with a budget alert. Check [AWS Pricing Calculator](https://calculator.aws/) before applying. Review the cost section of your chosen lab.
2. Install Terraform 1.x (at least 1.11), the AWS CLI v2 and a shell such as Bash. CI uses Terraform 1.14.5. Each lock file selects the same AWS 6.x provider version. Keep lock files in Git.
3. Use short-lived credentials from an approved role. For example, with a configured IAM Identity Center profile, run the following from the repository root. Set the region consistently for both Terraform and CLI commands.

```sh
export AWS_PROFILE=training
export AWS_REGION=ap-south-1
aws sso login --profile "$AWS_PROFILE"
aws sts get-caller-identity
```

4. Confirm the returned account and role against your approved sandbox. The provider checks `account_id`. Backend access has its own configuration. Keep credentials out of Terraform files, shell history, outputs and saved plans.

## First deployment

Use an unused working directory for a new environment. Start in the repository root.

```sh
cd prod-examples/03-s3
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars`. Enter the expected 12-digit account ID as a quoted string, a unique short project name, an environment (`dev`, `stage` or `prod`) and a region. For another lab, use that directory's own example file and read its prerequisites first.

```sh
terraform init
terraform validate
terraform plan -out=review.tfplan
terraform show review.tfplan
```

For S3, look for versioning, encryption, ownership controls, blocked public access, a TLS policy and a lifecycle rule. Stop if the plan changes an existing workload unexpectedly. For an approved plan, run the following in the same directory.

```sh
terraform apply review.tfplan
terraform output
terraform plan -detailed-exitcode
```

Exit code 0 indicates no pending changes, 2 indicates a difference to inspect, and 1 indicates an error. Run the verification commands in the lab README. Saved plans and state may contain sensitive values. Local state is ignored by Git. Protect it and keep it until teardown is complete.

## Connect network-dependent labs

Apply [02-network](02-network/README.md) first. From inside `06-ec2`, `07-rds` or `08-web`, create your own `terraform.tfvars` from the local example. Use the same project, region, environment and account as the network. Supply its output in the same shell before planning.

```sh
export TF_VAR_network="$(terraform -chdir=../02-network output -json network)"
```

This passes just the required identifiers. Re-export after a network change and in each new shell, including before destroy. A different deployment role can receive the JSON from the network owner without access to the full state. An existing VPC must meet the same [network contract](02-network/README.md).

To allow database access, apply [07-rds](07-rds/README.md) first. From inside `06-ec2` or `08-web`, optionally export the client security group before planning.

```sh
export TF_VAR_database_client_sg="$(terraform -chdir=../07-rds output -raw client_security_group_id)"
```

This permits PostgreSQL traffic only. Provision a separate database role for the application. Unset both variables when switching projects.

## Clean up

1. Back up data you need. Drain queues, check bucket versions and read each lab's retention notes. For DynamoDB, RDS and the ALB, set `deletion_protection = false`, review a normal plan and apply it **before** planning destruction.
2. Remove web and EC2 stacks before any database whose client group they use. Remove the database before the network. Keep the backend until every dependent state is archived or migrated.
3. In each stack directory, verify the account again and review the destruction plan. Apply only if you intend to delete everything listed.

```sh
aws sts get-caller-identity
terraform plan -destroy -out=destroy.tfplan
terraform show destroy.tfplan
terraform apply destroy.tfplan
terraform state list
```

4. Check the AWS console for retained snapshots, bucket versions, logs and other charges. A failed apply can leave resources running. Use the same state to reconcile them. Never delete the state file as a substitute for teardown.

For provider upgrades, access controls and incident recovery, see [operations](../docs/operations.md).
