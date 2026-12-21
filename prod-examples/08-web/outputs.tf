output "alb_dns_name" {
  description = "Destination for a DNS alias matching the ACM certificate."
  value       = aws_lb.web.dns_name
}

output "alb_zone_id" {
  description = "Canonical hosted zone ID for a Route 53 alias."
  value       = aws_lb.web.zone_id
}

output "target_group_arn" {
  description = "Use with describe-target-health to check rollout readiness."
  value       = aws_lb_target_group.app.arn
}
