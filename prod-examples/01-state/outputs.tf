output "bucket_name" {
  description = "State bucket to put in each workload's backend configuration."
  value       = module.state.name
}

output "bucket_arn" {
  description = "State bucket ARN for scoping backend permissions."
  value       = module.state.arn
}
