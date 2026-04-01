output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "vpc_cidr" {
  description = "VPC CIDR block"
  value       = module.vpc.vpc_cidr
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.subnets.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = module.subnets.private_subnet_ids
}

output "security_group_id" {
  description = "Default security group ID"
  value       = module.security_groups.security_group_id
}

output "bastion_instance_id" {
  description = "Bastion host instance ID"
  value       = module.ec2.bastion_id
}

output "bastion_public_ip" {
  description = "Bastion host public IP"
  value       = module.ec2.bastion_public_ip
}

output "bastion_private_ip" {
  description = "Bastion host private IP"
  value       = module.ec2.bastion_private_ip
}

output "private_instance_ids" {
  description = "Private instance IDs"
  value       = module.ec2.private_instance_ids
}

output "private_instance_private_ips" {
  description = "Private instance private IPs"
  value       = module.ec2.private_instance_private_ips
}

output "autoscaling_group_name" {
  description = "Auto Scaling Group name"
  value       = module.auto_scaling.autoscaling_group_name
}

output "autoscaling_group_arn" {
  description = "Auto Scaling Group ARN"
  value       = module.auto_scaling.autoscaling_group_arn
}

# ============================================================================
# Application Load Balancer Outputs
# ============================================================================
output "alb_id" {
  description = "ID of the Application Load Balancer"
  value       = module.load_balancer.alb_id
}

output "alb_arn" {
  description = "ARN of the Application Load Balancer"
  value       = module.load_balancer.alb_arn
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = module.load_balancer.alb_dns_name
}

output "alb_zone_id" {
  description = "Zone ID of the ALB (for Route53 alias records)"
  value       = module.load_balancer.alb_zone_id
}

output "alb_http_url" {
  description = "HTTP URL of the ALB (redirects to HTTPS in production)"
  value       = module.load_balancer.alb_url
}

output "alb_https_url" {
  description = "HTTPS URL of the ALB"
  value       = module.load_balancer.alb_https_url
}

output "alb_security_group_id" {
  description = "Security group ID of the ALB"
  value       = module.load_balancer.alb_security_group_id
}

output "target_group_id" {
  description = "ID of the ALB target group"
  value       = module.load_balancer.target_group_id
}

output "target_group_arn" {
  description = "ARN of the ALB target group"
  value       = module.load_balancer.target_group_arn
}

output "s3_alb_logs_bucket" {
  description = "S3 bucket for ALB access logs"
  value       = module.load_balancer.s3_bucket_name
}

output "cloudwatch_dashboard_name" {
  description = "CloudWatch dashboard for ALB monitoring"
  value       = module.load_balancer.cloudwatch_dashboard_name
}
