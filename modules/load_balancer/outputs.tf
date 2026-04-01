# ============================================================================
# ALB Module Outputs
# ============================================================================

output "alb_id" {
  description = "ID of the load balancer"
  value       = aws_lb.main.id
}

output "alb_arn" {
  description = "ARN of the load balancer"
  value       = aws_lb.main.arn
}

output "alb_dns_name" {
  description = "DNS name of the load balancer"
  value       = aws_lb.main.dns_name
}

output "alb_zone_id" {
  description = "Zone ID of the load balancer (for Route53)"
  value       = aws_lb.main.zone_id
}

output "alb_url" {
  description = "HTTP URL of the ALB"
  value       = "http://${aws_lb.main.dns_name}"
}

output "alb_https_url" {
  description = "HTTPS URL of the ALB (if HTTPS enabled)"
  value       = var.enable_https ? "https://${aws_lb.main.dns_name}" : null
}

output "target_group_id" {
  description = "ID of the target group"
  value       = aws_lb_target_group.main.id
}

output "target_group_arn" {
  description = "ARN of the target group"
  value       = aws_lb_target_group.main.arn
}

output "target_group_name" {
  description = "Name of the target group"
  value       = aws_lb_target_group.main.name
}

output "alb_security_group_id" {
  description = "Security group ID of the ALB"
  value       = aws_security_group.alb.id
}

output "alb_http_listener_arn" {
  description = "ARN of the HTTP listener"
  value       = aws_lb_listener.http.arn
}

output "alb_https_listener_arn" {
  description = "ARN of the HTTPS listener (if enabled)"
  value       = var.enable_https ? aws_lb_listener.https[0].arn : null
}

output "s3_bucket_name" {
  description = "S3 bucket name for ALB access logs"
  value       = aws_s3_bucket.alb_logs.id
}

output "s3_bucket_arn" {
  description = "S3 bucket ARN for ALB access logs"
  value       = aws_s3_bucket.alb_logs.arn
}

output "cloudwatch_dashboard_name" {
  description = "CloudWatch dashboard name for ALB"
  value       = aws_cloudwatch_dashboard.alb.dashboard_name
}

output "health_check_path" {
  description = "Health check path configured"
  value       = var.health_check_path
}

output "health_check_matcher" {
  description = "Health check HTTP status matcher"
  value       = var.health_check_matcher
}
