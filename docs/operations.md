# Before promoting a lab

Use this checklist during a design review. The defaults are small enough to inspect in class. Workload owners must choose their own capacity, compliance controls and recovery objectives.

| Decision | Evidence to bring to the review |
| --- | --- |
| Who can change resources? | Separate sandbox and production accounts, short-lived roles, least-privilege policies, human approval for the exact saved plan and a record of the deployment identity. Restrict `iam:PassRole` to the intended EC2 role. |
| Who controls state? | [Unique S3 keys, versioning and locking](remote-state.md), audited access, protected plan artifacts and a practiced restore. Avoid sharing state across trust boundaries. |
| What can reach the service? | CIDR and route review, DNS ownership, certificate renewal, restricted outbound rules, logging and any required WAF or end-to-end TLS controls. |
| What happens during failure? | Load tests, health checks, tested database restore and failover, queue replay procedures, capacity quotas and a rollback plan for the previous AMI. |
| Who gets paged? | Dashboards for latency, errors, saturation and queue age, tested alarm destinations, log retention, named owners and an incident runbook. |
| What will it cost? | Budget alerts, cost allocation tags, storage growth, traffic estimates and a teardown owner. Include standing charges for NAT, interface endpoints, load balancers and standby capacity. |

## Change routine

1. Make a small change on a branch. Format only `modules` and `prod-examples`. Run `./scripts/check.sh`. CI runs no live AWS deployment. Mocks verify planned properties and input errors. They cannot verify IAM permissions, regional availability, endpoint connectivity or service quotas.
2. Review lock file changes deliberately. To upgrade, run `terraform init -upgrade` in each affected root and inspect the provider release notes. Refresh checksums with `terraform providers lock -platform=linux_amd64 -platform=linux_arm64 -platform=darwin_arm64 -platform=darwin_amd64 -platform=windows_amd64`. Commit the lock files together and rerun the checks.
3. Plan in a sandbox using the intended role. Review replacements and any access changes. Apply the reviewed plan, perform the lab's service check, then check for drift with a second plan.
4. For production, deploy the same reviewed revision with separate state, credentials and input values. Create a new plan for the target account. Keep a maintenance window for replacements and verify application health after the change.

## Troubleshooting

- **Account rejected** — Verify `aws sts get-caller-identity` and the expected account. Fix the selected role or profile before changing input values.
- **Missing network** — Check `terraform -chdir=../02-network output -json network`, re-export `TF_VAR_network` and check that the names and region match.
- **Destroy blocked** — Check deletion protection, attached client security groups, bucket versions and final snapshot name collisions. Correct the dependency and re-plan with the original state.
- **Surprise replacement** — Check AMI changes and immutable fields. Preserve data first. A code rollback alone cannot restore deleted data.
