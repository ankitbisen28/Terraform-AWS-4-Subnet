module "vpc" {
  source = "../../modules/vpc"

  vpc_cidr              = var.vpc_cidr
  environment           = var.environment
  enable_dns_hostnames = true
  enable_dns_support   = true
  common_tags          = local.common_tags
}

module "subnets" {
  source = "../../modules/subnets"

  vpc_id                = module.vpc.vpc_id
  environment           = var.environment
  public_subnet_cidrs   = var.public_subnet_cidrs
  private_subnet_cidrs  = var.private_subnet_cidrs
  availability_zones    = var.availability_zones
  internet_gateway_id   = module.vpc.internet_gateway_id
  common_tags           = local.common_tags
}

module "security_groups" {
  source = "../../modules/security_groups"

  vpc_id      = module.vpc.vpc_id
  vpc_cidr    = module.vpc.vpc_cidr
  environment = var.environment
  common_tags = local.common_tags
}

module "ec2" {
  source = "../../modules/ec2"

  environment          = var.environment
  public_subnet_id     = module.subnets.public_subnet_ids[0]
  private_subnet_ids   = module.subnets.private_subnet_ids
  security_group_id    = module.security_groups.security_group_id
  internet_gateway_id  = module.vpc.internet_gateway_id
  bastion_instance_type = var.bastion_instance_type
  private_instance_type = var.private_instance_type
  common_tags          = local.common_tags

  depends_on = [module.subnets, module.security_groups]
}

module "auto_scaling" {
  source = "../../modules/auto_scaling"

  environment        = var.environment
  private_subnet_ids = module.subnets.private_subnet_ids
  security_group_id  = module.security_groups.security_group_id
  instance_type      = var.asg_instance_type
  min_size          = var.asg_min_size
  max_size          = var.asg_max_size
  desired_capacity  = var.asg_desired_capacity
  common_tags       = local.common_tags

  depends_on = [module.subnets, module.security_groups]
}

# ============================================================================
# Application Load Balancer Module (Production-Grade)
# ============================================================================
module "load_balancer" {
  source = "../../modules/load_balancer"

  environment                = var.environment
  aws_region                 = var.aws_region
  vpc_id                     = module.vpc.vpc_id
  public_subnet_ids          = module.subnets.public_subnet_ids
  instance_security_group_id = module.security_groups.security_group_id
  autoscaling_group_name     = module.auto_scaling.autoscaling_group_name
  
  # ALB Configuration
  enable_deletion_protection = var.enable_alb_deletion_protection
  enable_access_logs        = var.enable_alb_access_logs
  enable_https              = var.enable_alb_https
  allowed_cidr_blocks       = var.alb_allowed_cidr_blocks
  
  # Target Group Configuration
  target_port                      = var.alb_target_port
  health_check_path                = var.alb_health_check_path
  health_check_matcher             = var.alb_health_check_matcher
  health_check_healthy_threshold   = var.alb_health_check_healthy_threshold
  health_check_unhealthy_threshold = var.alb_health_check_unhealthy_threshold
  health_check_timeout             = var.alb_health_check_timeout
  health_check_interval            = var.alb_health_check_interval
  enable_stickiness               = var.alb_enable_stickiness
  stickiness_cookie_duration      = var.alb_stickiness_cookie_duration
  deregistration_delay            = var.alb_deregistration_delay
  
  # HTTPS Configuration
  certificate_arn = var.alb_certificate_arn
  ssl_policy     = var.alb_ssl_policy
  
  # Monitoring
  alarm_actions = var.alb_alarm_actions
  
  # Tags
  common_tags = local.common_tags

  depends_on = [module.auto_scaling, module.security_groups, module.subnets]
}
