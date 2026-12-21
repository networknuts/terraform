mock_provider "aws" {}

variables {
  account_id = "123456789012"
  project    = "nnstore"
}

run "protect_failed_work" {
  command = plan
  assert {
    condition = (
      aws_sqs_queue.jobs.sqs_managed_sse_enabled &&
      aws_sqs_queue.failed.sqs_managed_sse_enabled &&
      aws_sqs_queue.failed.message_retention_seconds > aws_sqs_queue.jobs.message_retention_seconds &&
      aws_cloudwatch_metric_alarm.failed.threshold == 1
    )
    error_message = "Encrypt both queues, retain failures longer and alert on the first visible failure."
  }
}

run "notify_operations" {
  command = plan
  variables {
    alarm_topic_arn = "arn:aws:sns:ap-south-1:123456789012:ops"
  }
  assert {
    condition     = contains(aws_cloudwatch_metric_alarm.failed.alarm_actions, var.alarm_topic_arn)
    error_message = "Deliver the DLQ alarm to the supplied SNS topic."
  }
}
