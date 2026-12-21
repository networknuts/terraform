output "bucket_name" {
  description = "Destination bucket for application uploads."
  value       = module.data.name
}

output "bucket_arn" {
  description = "Bucket ARN for an application IAM policy."
  value       = module.data.arn
}
