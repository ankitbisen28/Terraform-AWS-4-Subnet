output "autoscaling_group_name" {
  description = "Auto Scaling Group name"
  value       = aws_autoscaling_group.private.name
}

output "autoscaling_group_arn" {
  description = "Auto Scaling Group ARN"
  value       = aws_autoscaling_group.private.arn
}

output "launch_template_id" {
  description = "Launch Template ID"
  value       = aws_launch_template.private.id
}

output "launch_template_latest_version" {
  description = "Launch Template latest version"
  value       = aws_launch_template.private.latest_version
}

output "scale_up_policy_arn" {
  description = "Scale Up Policy ARN"
  value       = aws_autoscaling_policy.scale_up.arn
}

output "scale_down_policy_arn" {
  description = "Scale Down Policy ARN"
  value       = aws_autoscaling_policy.scale_down.arn
}
