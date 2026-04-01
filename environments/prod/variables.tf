variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "prod"
}

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDR blocks"
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "Private subnet CIDR blocks"
  type        = list(string)
}

variable "availability_zones" {
  description = "Availability zones"
  type        = list(string)
}

variable "bastion_instance_type" {
  description = "Instance type for bastion host"
  type        = string
  default     = "t3.micro"
}

variable "private_instance_type" {
  description = "Instance type for private instances"
  type        = string
  default     = "t3.micro"
}

variable "asg_instance_type" {
  description = "Instance type for Auto Scaling Group"
  type        = string
  default     = "t3.micro"
}

variable "asg_min_size" {
  description = "Minimum number of instances in ASG"
  type        = number
  default     = 1
}

variable "asg_max_size" {
  description = "Maximum number of instances in ASG"
  type        = number
  default     = 4
}

variable "asg_desired_capacity" {
  description = "Desired number of instances in ASG"
  type        = number
  default     = 3
}

# ============================================================================
# Application Load Balancer Variables
# ============================================================================
variable "enable_alb_deletion_protection" {
  description = "Enable deletion protection for ALB"
  type        = bool
  default     = true  # Production requires deletion protection
}

variable "enable_alb_access_logs" {
  description = "Enable ALB access logs to S3"
  type        = bool
  default     = true
}

variable "enable_alb_https" {
  description = "Enable HTTPS listener"
  type        = bool
  default     = true  # Production requires HTTPS
}

variable "alb_allowed_cidr_blocks" {
  description = "CIDR blocks allowed to access ALB"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "alb_target_port" {
  description = "Port where application listens"
  type        = number
  default     = 80
}

variable "alb_health_check_path" {
  description = "Path for ALB health checks"
  type        = string
  default     = "/"
}

variable "alb_health_check_matcher" {
  description = "HTTP status codes for successful health checks"
  type        = string
  default     = "200"
}

variable "alb_health_check_healthy_threshold" {
  description = "Number of consecutive healthy checks before marking healthy"
  type        = number
  default     = 2
}

variable "alb_health_check_unhealthy_threshold" {
  description = "Number of consecutive unhealthy checks before marking unhealthy"
  type        = number
  default     = 2
}

variable "alb_health_check_timeout" {
  description = "Health check timeout in seconds"
  type        = number
  default     = 5
}

variable "alb_health_check_interval" {
  description = "Health check interval in seconds"
  type        = number
  default     = 30
}

variable "alb_enable_stickiness" {
  description = "Enable sticky sessions"
  type        = bool
  default     = true  # Production apps often need stickiness
}

variable "alb_stickiness_cookie_duration" {
  description = "Duration of sticky session cookie in seconds"
  type        = number
  default     = 86400
}

variable "alb_deregistration_delay" {
  description = "Time to wait for in-flight requests to complete (seconds)"
  type        = number
  default     = 30
}

variable "alb_certificate_arn" {
  description = "ACM certificate ARN for HTTPS - REQUIRED for production"
  type        = string
  default     = ""  # Must be provided via terraform.tfvars in production
}

variable "alb_ssl_policy" {
  description = "SSL policy for HTTPS listener"
  type        = string
  default     = "ELBSecurityPolicy-TLS-1-2-Ext-2018-06"
}

variable "alb_alarm_actions" {
  description = "SNS topic ARNs for ALB alarms"
  type        = list(string)
  default     = []
}
