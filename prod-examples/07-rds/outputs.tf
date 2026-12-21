output "endpoint" {
  description = "Private PostgreSQL host and port."
  value       = aws_db_instance.postgres.endpoint
}

output "master_secret_arn" {
  description = "ARN only. RDS manages the master password in Secrets Manager."
  value       = aws_db_instance.postgres.master_user_secret[0].secret_arn
}

output "client_security_group_id" {
  description = "Optional database_client_sg input for EC2 or the web fleet."
  value       = aws_security_group.client.id
}
