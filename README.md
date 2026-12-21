# Terraform on AWS · Network Nuts

Learn Terraform by planning one AWS workload at a time. Start with a private bucket, then follow a request through a load balancer, a fleet of EC2 instances and a private database.

**Following an older recording?** The [original lesson index](legacy/README.md) maps every old filename to its new location. Those examples preserve the original syntax and assumptions. Use the examples below for current practice.

## Choose a lab

| Goal | Example | What to look for in the plan |
| --- | --- | --- |
| Share state safely | [01 · State bucket](prod-examples/01-state/README.md) | S3 versioning, public access blocks and TLS enforcement |
| Separate network tiers | [02 · VPC](prod-examples/02-network/README.md) | Six subnets, two zones and optional NAT gateways |
| Store uploads | [03 · Private S3](prod-examples/03-s3/README.md) | Encryption, blocked public access and old-version cleanup |
| Store customer orders | [04 · DynamoDB](prod-examples/04-dynamodb/README.md) | Composite keys, on-demand capacity and point-in-time recovery |
| Retry failed jobs | [05 · SQS](prod-examples/05-sqs/README.md) | Dead-letter queue, redrive policy and CloudWatch alarm |
| Administer a private host | [06 · EC2](prod-examples/06-ec2/README.md) | Session Manager, IAM, VPC endpoints and encrypted EBS |
| Run PostgreSQL | [07 · RDS](prod-examples/07-rds/README.md) | Private DB subnets, managed credentials, backups and failover |
| Serve HTTPS | [08 · Web fleet](prod-examples/08-web/README.md) | ALB, restricted ingress, launch template and rolling refresh |

## Try it without an AWS account

Install [Terraform](https://developer.hashicorp.com/terraform/install) 1.11 or newer in the 1.x series. Run these commands from the repository root in Bash or Zsh. Initialization downloads the locked AWS provider. The tests use a [mock provider](https://developer.hashicorp.com/terraform/language/tests/mocking) and only run plans.

```sh
cd prod-examples/02-network
terraform init -backend=false
terraform test -verbose
```

Compare the `isolated_by_default` and `per_zone_egress` plans. Find the two new routes and trace each route to a NAT gateway in the same zone. Which subnets still have no default route?

To check all eight examples, run `./scripts/check.sh` from the repository root. It checks formatting, initializes each root, validates it and runs its tests. The [CI workflow](.github/workflows/terraform.yml) runs the same script. Historical lessons are excluded.

## Deploy in a sandbox

Start with the [deployment guide](prod-examples/README.md) and [private S3 lab](prod-examples/03-s3/README.md). Each numbered directory is an independent Terraform root. Only the network-dependent labs need another stack first. Running `terraform apply` can incur charges.

The examples demonstrate production practices at classroom scale. Before adopting one, review the [operational checklist](docs/operations.md) with the people who own the workload. The [shared bucket module](modules/private-bucket/README.md) is used by both state and application storage.
