project_name          = "4-subnet-project"
vpc_cidr              = "10.2.0.0/16"
public_subnet_cidrs   = ["10.2.1.0/24", "10.2.2.0/24", "10.2.3.0/24"]
private_subnet_cidrs  = ["10.2.10.0/24", "10.2.11.0/24", "10.2.12.0/24"]
availability_zones    = ["us-east-1a", "us-east-1b", "us-east-1c"]

# ============================================================================
# ALB Configuration for Production
# ============================================================================
# IMPORTANT: For HTTPS support in production, provide your ACM certificate ARN below
# Example: alb_certificate_arn = "arn:aws:acm:us-east-1:123456789012:certificate/xxxxx"
# You can obtain the certificate ARN from AWS Secrets Manager or Certificate Manager console

# Uncomment and provide your certificate ARN:
# alb_certificate_arn = ""

# Optional: Configure SNS topic for ALB alarms
# alb_alarm_actions = ["arn:aws:sns:us-east-1:123456789012:your-sns-topic"]
