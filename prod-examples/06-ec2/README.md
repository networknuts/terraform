# 06 · Private EC2 with Session Manager

Use an operations host when you need an interactive shell inside the VPC. Follow the [network handoff](../README.md#connect-network-dependent-labs) first. This root launches one `t3.micro` instance in the first application subnet. It has no public IP, SSH key or inbound rule. Its encrypted gp3 root volume is disposable and instance metadata requires IMDSv2.

The host uses an EC2 instance profile and two [Systems Manager interface endpoints](https://docs.aws.amazon.com/systems-manager/latest/userguide/setup-create-vpc.html) across both zones. HTTPS egress is limited to the endpoint security group. A NAT gateway is unnecessary. If these private DNS endpoints already exist in your VPC, reuse the existing services and adapt the rules before applying.

The default public parameter selects Amazon Linux 2023. A newer parameter value can replace the host. Set `ami_id` to a tested regional x86_64 image with SSM Agent 3.3.40.0 or later for controlled rollouts. Add approved connectivity separately for patch repositories, session logs or other AWS services. Review the managed instance policy against your organization's parameter access requirements.

## Verify after apply

Allow time for agent registration. Your operator role needs permission to start sessions. Install the [Session Manager plugin](https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-working-with-install-plugin.html) for interactive use.

```sh
host=$(terraform output -raw instance_id)
aws ssm describe-instance-information --filters "Key=InstanceIds,Values=$host" --query 'InstanceInformationList[].PingStatus'
aws ssm start-session --target "$host"
```

Expect `Online` and a shell. Type `exit` to disconnect. If registration fails, check private DNS, the instance role, agent version and endpoint port 443 rules. To reach [PostgreSQL](../07-rds/README.md), supply its optional client group and use an image that includes your database tools.

**Costs and cleanup** — Budget for EC2, EBS and two interface services in each of two zones, even when idle. End sessions and copy off required files before [destroying the stack](../README.md#clean-up).
