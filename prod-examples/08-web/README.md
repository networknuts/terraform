# 08 · HTTPS load balancer and private Auto Scaling fleet

Follow the [network handoff](../README.md#connect-network-dependent-labs). To study the plan without a certificate or image, run `terraform init -backend=false` and `terraform test -verbose` in this directory with the untouched sample files.

## Bring these inputs for a live deployment

| Input | Requirement |
| --- | --- |
| `certificate_arn` | Issued ACM certificate in the same region and account for a hostname you control |
| `client_cidr` | Your fixed public egress address with `/32` or an approved network. The sample documentation IP will not reach your service. |
| `ami_id` | Tested x86_64 EBS-backed image for `t3.micro` with root device `/dev/xvda`. Start the app automatically on `0.0.0.0:8080` and return HTTP 200 at `/health` within three minutes. |

Bake dependencies into the image. The fleet has no general outbound access, instance role or SSH rule. Optional `database_client_sg` permits a database connection. Application credentials and access to external services require separate design.

The public ALB accepts authorized HTTPS clients with an [AWS TLS policy](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/describe-ssl-policies.html). TLS terminates there. Traffic to private targets uses HTTP on port 8080. The app security group accepts that port only from the ALB. Use HTTPS targets if policy requires end-to-end encryption.

The group starts with two instances, scales toward 60% average CPU up to six and uses ELB health checks. A new launch template version triggers a rolling refresh. Keep capacity headroom for overlap. Inspect the refresh status after each rollout.

## Verify after apply

```sh
aws elbv2 describe-target-health --target-group-arn "$(terraform output -raw target_group_arn)" --query 'TargetHealthDescriptions[].TargetHealth.State'
terraform output alb_dns_name
terraform output alb_zone_id
```

Wait for two healthy targets. Create a DNS alias for the certificate hostname using the ALB DNS name and canonical zone ID. From the allowed network, run `curl --fail https://your-service.example.com/health` with your real hostname. A certificate mismatch on the raw ALB name is expected. If targets fail health checks, inspect boot logs, the bind address and the health path before trying another rollout.

**Costs and cleanup** — Budget for the ALB, traffic, public IPv4 addresses, EC2 and EBS. Remove the DNS record and drain traffic first. Set `deletion_protection = false` and apply before [destroying](../README.md#clean-up). The externally supplied certificate, AMI and snapshots remain under their owners' control.
