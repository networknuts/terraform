# 05 · Retryable background jobs

Follow the [sandbox workflow](../README.md). No VPC is required. Send jobs to `queue_url`. A worker receives a message, completes the work and deletes it using the receipt handle. Design for duplicate delivery. Extend visibility for jobs that can outlast the 120-second timeout.

After five unsuccessful receives, the redrive policy moves work to the dead-letter queue. Both queues use SQS-managed encryption and deny insecure requests. The source retains messages for four days and the failure queue for 14. With [standard queues](https://docs.aws.amazon.com/AWSSimpleQueueService/latest/SQSDeveloperGuide/sqs-dead-letter-queues.html), the original enqueue time still counts toward expiry.

The CloudWatch alarm watches for a visible failed message. By default it records alarm state only. For notifications, set `alarm_topic_arn` to an existing standard SNS topic in this account and region, permit the alarm to publish and verify the subscription.

## Verify after apply

```sh
aws sqs get-queue-attributes --queue-url "$(terraform output -raw queue_url)" --attribute-names RedrivePolicy VisibilityTimeout SqsManagedSseEnabled
aws sqs get-queue-attributes --queue-url "$(terraform output -raw failed_queue_url)" --attribute-names RedriveAllowPolicy MessageRetentionPeriod
```

Confirm that only the jobs queue can use this failure destination. Before replaying real messages, diagnose the consumer failure and make the operation idempotent.

**Costs and cleanup** — SQS requests, alarms and notifications incur charges. Stop producers, drain both queues and preserve any failed jobs needed for diagnosis before [teardown](../README.md#clean-up).
