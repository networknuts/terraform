# Original classroom material

This archive preserves all 45 source files from revision `6387b01`. Use the old filenames below to follow along with recordings. Each Terraform lesson has its own folder. Files with mixed prose and code are reading material, even when the original name ends in `.tf`. The module caller now sits beside its `ec2-instance` child. Web examples include a local copy of the shared Apache script where needed. The variable exercises also refer to [that script](05-web/install_apache.sh).

**Read these before using any commands.** Some lessons include obsolete syntax, outdated AMIs, example account IDs, credential placeholders, public S3 ACLs, unrestricted SSH or scripts fetched from the internet. Do not paste credentials into code or apply these files unchanged. For a working exercise, start with the [current AWS examples](../prod-examples/README.md).

## Variables, loops and checks

- [`variables-different-ways.txt`](01-language/variables-different-ways.txt)
- [`variables-more.txt`](01-language/variables-more.txt)
- [`map-variables.txt`](01-language/map-variables.txt)
- [`users-loops.tf`](01-language/users-loops/users-loops.tf)
- [`custom-condition-checks.tf`](01-language/custom-condition-checks/custom-condition-checks.tf)
- [`local-provisioner.tf`](01-language/local-provisioner/local-provisioner.tf)

## Provider versions and aliases

- [`ec2-instance-specific-version.tf`](02-providers/ec2-instance-specific-version/ec2-instance-specific-version.tf)
- [`locking-version`](02-providers/locking-version.txt)
- [`multiple-instances-of-provider.tf`](02-providers/multiple-instances-of-provider/multiple-instances-of-provider.tf)

## EC2, storage and IP addresses

- [`simple-ec2-instance.tf`](03-ec2/simple-ec2-instance/simple-ec2-instance.tf)
- [`variables-for-ec2-instance.tf`](03-ec2/variables-for-ec2-instance/variables-for-ec2-instance.tf)
- [`ec2-instance-with-ebs-volume.tf`](03-ec2/ec2-instance-with-ebs-volume/ec2-instance-with-ebs-volume.tf)
- [`ec2-instance-with-security-group.tf`](03-ec2/ec2-instance-with-security-group/ec2-instance-with-security-group.tf)
- [`ec2-instance-with-ssh-keys`](03-ec2/ec2-instance-with-ssh-keys.txt)
- [`ec2-with-custom-root-device`](03-ec2/ec2-with-custom-root-device.txt)
- [`instance-eip.tf`](03-ec2/instance-eip/instance-eip.tf)
- [`instance-eip-variables.tf`](03-ec2/instance-eip-variables/instance-eip-variables.tf)
- [`multiple-ec2-instances.tf`](03-ec2/multiple-ec2-instances/multiple-ec2-instances.tf)
- [`multiple-ec2-instances-list.tf`](03-ec2/multiple-ec2-instances-list/multiple-ec2-instances-list.tf)

## VPCs, subnets and S3

- [`vpc-subnet-network.tf`](04-network-storage/vpc-subnet-network/vpc-subnet-network.tf)
- [`custom-vpc-with-ec2-instances.tf`](04-network-storage/custom-vpc-with-ec2-instances/custom-vpc-with-ec2-instances.tf)
- [`s3_bucket.tf`](04-network-storage/s3_bucket/s3_bucket.tf)

## User data and load balancing

- [`webserver-with-internal-user-data.tf`](05-web/webserver-with-internal-user-data/webserver-with-internal-user-data.tf)
- [`webserver-with-external-user-data.tf`](05-web/webserver-with-external-user-data/webserver-with-external-user-data.tf)
- [`webserver-elb.tf`](05-web/webserver-elb/webserver-elb.tf)
- [`webstack-with-loops-conditions.tf`](05-web/webstack-with-loops-conditions/webstack-with-loops-conditions.tf)
- [`cluster-webserver-with-asg-alb`](05-web/cluster-webserver-with-asg-alb.txt)
- [`install_apache.sh`](05-web/install_apache.sh)

## Building and calling modules

- [`main.tf-using-module`](06-modules/main.tf)
- [`module-main.tf`](06-modules/ec2-instance/main.tf)
- [`module-output.tf`](06-modules/ec2-instance/output.tf)
- [`module-variables.tf`](06-modules/ec2-instance/variables.tf)
- [`terraform-module`](06-modules/terraform-module.txt)

## State and workspaces

- [`state-file-on-s3`](07-state/state-file-on-s3.txt)
- [`state-file-s3-step-by-step`](07-state/state-file-s3-step-by-step.txt)
- [`state-on-terraform-cloud-workspace`](07-state/state-on-terraform-cloud-workspace.txt)
- [`workspace-remote-backend.tf`](07-state/workspace-remote-backend/workspace-remote-backend.tf)
- [`workspaces-more-examples`](07-state/workspaces-more-examples.txt)
- [`workspaces-with-variables`](07-state/workspaces-with-variables.txt)
- [`workspaces.tf`](07-state/workspaces/workspaces.tf)

## Policy, cost and tooling

- [`sentinel-samples`](08-operations/sentinel-samples.txt)
- [`terraform-cost-estimate`](08-operations/terraform-cost-estimate.txt)
- [`terrascan`](08-operations/terrascan.txt)
- [`using-tflint`](08-operations/using-tflint.txt)
- [`vault-terraform-integration`](08-operations/vault-terraform-integration.txt)
