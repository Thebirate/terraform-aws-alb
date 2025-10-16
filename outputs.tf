output "alb_id" {
  description = "The ID of the load balancer."
  value       = aws_lb.main.id
}

output "alb_arn" {
  description = "The ARN of the load balancer."
  value       = aws_lb.main.arn
}

output "alb_arn_suffix" {
  description = "The ARN suffix for use with CloudWatch Metrics."
  value       = aws_lb.main.arn_suffix
}

output "alb_dns_name" {
  description = "The DNS name of the load balancer."
  value       = aws_lb.main.dns_name
}

output "alb_zone_id" {
  description = "The canonical hosted zone ID of the load balancer (for Route53 alias records)."
  value       = aws_lb.main.zone_id
}

output "alb_security_group_id" {
  description = "The ID of the security group attached to the load balancer."
  value       = aws_security_group.alb_sg.id
}

output "target_group_id" {
  description = "The ID of the target group."
  value       = aws_lb_target_group.main.id
}

output "target_group_arn" {
  description = "The ARN of the target group."
  value       = aws_lb_target_group.main.arn
}

output "target_group_arn_suffix" {
  description = "The ARN suffix for use with CloudWatch Metrics."
  value       = aws_lb_target_group.main.arn_suffix
}

output "target_group_name" {
  description = "The name of the target group."
  value       = aws_lb_target_group.main.name
}

output "http_listener_arn" {
  description = "The ARN of the HTTP listener."
  value       = aws_lb_listener.http.arn
}

output "https_listener_arn" {
  description = "The ARN of the HTTPS listener (if enabled)."
  value       = var.enable_https ? aws_lb_listener.https[0].arn : null
}

