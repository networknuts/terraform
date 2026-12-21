output "queue_url" {
  description = "URL for application send and receive calls."
  value       = aws_sqs_queue.jobs.url
}

output "queue_arn" {
  description = "Resource ARN for producer and consumer policies."
  value       = aws_sqs_queue.jobs.arn
}

output "failed_queue_url" {
  description = "Inspect messages here before replaying failed work."
  value       = aws_sqs_queue.failed.url
}
