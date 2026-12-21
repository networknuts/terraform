# 02 · Two-zone VPC

Create a dedicated VPC with separate public, application and database routing. Follow the [sandbox setup](../README.md) and choose two standard availability zones offered to your account. Pick a non-overlapping RFC 1918 /16. Keep zone order stable because it determines subnet addresses.

```sh
aws ec2 describe-availability-zones --filters Name=state,Values=available Name=zone-type,Values=availability-zone --query 'AvailabilityZones[].ZoneName'
```

| Tier | Zone A and B with the sample CIDR | Default route |
| --- | --- | --- |
| Public | `10.42.0.0/24` and `10.42.1.0/24` | Internet gateway |
| App | `10.42.16.0/24` and `10.42.17.0/24` | None unless `enable_nat = true`, then same-zone NAT |
| DB | `10.42.32.0/24` and `10.42.33.0/24` | None |

No subnet automatically assigns public IPv4 addresses. Local VPC routing still connects tiers. Security groups determine which applications can talk to each other.

## Verify after apply

```sh
terraform output network
```

In the VPC console, inspect the route table associated with each subnet. Verify that the database tables have only the local route. Run `terraform plan -var='enable_nat=true'` without applying and find two Elastic IPs, two gateways and two application routes.

## Network contract

The `network` output contains `account_id`, `region`, `name` (`project-environment`), `vpc_id` and three lists of subnet IDs named `public`, `app` and `db`. Each list follows `zones` order. [Pass this output to the dependent labs](../README.md#connect-network-dependent-labs). For an existing VPC, supply the same object and verify that each pair spans two zones, VPC DNS is enabled, the public subnets route to an internet gateway and the private tiers match the routing above.

**Costs and cleanup** — NAT is disabled by default. Enabling it incurs per-gateway, data processing and public IPv4 charges. Destroy dependent resources and check for attached network interfaces before removing the VPC.
