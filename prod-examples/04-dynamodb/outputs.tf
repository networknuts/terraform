output "table_name" {
  description = "Table name for the orders service."
  value       = aws_dynamodb_table.orders.name
}

output "table_arn" {
  description = "ARN for restricting application access to this table."
  value       = aws_dynamodb_table.orders.arn
}
