output "instance_id" {
  description = "Target for aws ssm start-session."
  value       = aws_instance.host.id
}

output "private_ip" {
  description = "Host address inside the VPC."
  value       = aws_instance.host.private_ip
}
