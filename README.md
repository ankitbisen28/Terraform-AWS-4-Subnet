# Terraform Project Structure

## Overview
Production-level Terraform configuration for a 4-subnet AWS networking project with multi-environment support (dev, staging, prod).

## Directory Structure

```
.
├── modules/                      # Reusable Terraform modules
│   ├── vpc/                     # VPC module
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── subnets/                 # Subnets module
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── security_groups/         # Security groups module
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── ec2/                     # EC2 instances module
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── userdata.sh
│   ├── auto_scaling/            # Auto Scaling Group module
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── userdata.sh
│   └── load_balancer/           # Application Load Balancer module (Production-Grade)
│       ├── main.tf              # ALB, Target Group, Listeners, Security Groups
│       ├── variables.tf         # Comprehensive ALB configuration variables
│       └── outputs.tf           # ALB and target group outputs
│
├── environments/                 # Environment-specific configurations
│   ├── dev/                      # Development environment
│   │   ├── terraform.tf         # Provider & backend config
│   │   ├── variables.tf         # Variable definitions
│   │   ├── main.tf              # Resource instantiation
│   │   ├── outputs.tf           # Output definitions
│   │   └── terraform.tfvars    # Environment-specific values
│   ├── staging/                 # Staging environment
│   │   └── ...
│   └── prod/                    # Production environment
│       └── ...
│
├── global/                       # Global configurations
│   ├── common.tfvars           # Common variables across environments
│   └── BACKEND_SETUP.md        # Backend setup instructions
│
├── scripts/                      # Automation scripts
│   ├── init.sh                 # Initialize Terraform
│   ├── plan.sh                 # Create execution plan
│   ├── apply.sh                # Apply changes
│   ├── destroy.sh              # Destroy infrastructure
│   └── validate.sh             # Validate configuration
│
├── tests/                        # Terraform tests (placeholder)
│
└── README.md                     # Project documentation
```

## Quick Start

### 1. Setup AWS S3 Backend (One-time setup)
```bash
# Follow instructions in global/BACKEND_SETUP.md
```

### 2. Initialize Terraform
```bash
./scripts/init.sh dev
# Or manually:
cd environments/dev
terraform init
```

### 3. Plan Changes
```bash
./scripts/plan.sh dev
# Or manually:
cd environments/dev
terraform plan
```

### 4. Apply Configuration
```bash
./scripts/apply.sh dev
# Or manually:
cd environments/dev
terraform apply
```

## Environments

### Development (dev)
- VPC CIDR: 10.0.0.0/16
- Public Subnets: 10.0.1.0/24, 10.0.2.0/24
- Private Subnets: 10.0.10.0/24, 10.0.11.0/24
- AZs: us-east-1a, us-east-1b
- Bastion Host: 1 x t3.micro in public subnet
- Private Instances: 1 x t3.micro in each private subnet
- Auto Scaling Group: Min 1, Max 3, Desired 2 (t3.micro)

### Staging (staging)
- VPC CIDR: 10.1.0.0/16
- Public Subnets: 10.1.1.0/24, 10.1.2.0/24
- Private Subnets: 10.1.10.0/24, 10.1.11.0/24
- AZs: us-east-1a, us-east-1b
- Bastion Host: 1 x t3.micro in public subnet
- Private Instances: 1 x t3.micro in each private subnet
- Auto Scaling Group: Min 1, Max 3, Desired 2 (t3.micro)

### Production (prod)
- VPC CIDR: 10.2.0.0/16
- Public Subnets: 10.2.1.0/24, 10.2.2.0/24, 10.2.3.0/24
- Private Subnets: 10.2.10.0/24, 10.2.11.0/24, 10.2.12.0/24
- AZs: us-east-1a, us-east-1b, us-east-1c
- Bastion Host: 1 x t3.micro in public subnet
- Private Instances: 1 x t3.micro in each private subnet
- Auto Scaling Group: Min 1, Max 4, Desired 3 (t3.micro)

## Modules

### VPC Module
Creates an AWS VPC with Internet Gateway.

**Inputs:**
- `vpc_cidr`: VPC CIDR block
- `environment`: Environment name
- `common_tags`: Common tags for resources

**Outputs:**
- `vpc_id`: VPC ID
- `internet_gateway_id`: IGW ID

### Subnets Module
Creates public and private subnets across multiple AZs.

**Inputs:**
- `vpc_id`: VPC ID
- `public_subnet_cidrs`: Public subnet CIDR blocks
- `private_subnet_cidrs`: Private subnet CIDR blocks
- `availability_zones`: AZ list

**Outputs:**
- `public_subnet_ids`: List of public subnet IDs
- `private_subnet_ids`: List of private subnet IDs

### Security Groups Module
Creates default security groups for VPC.

**Inputs:**
- `vpc_id`: VPC ID
- `vpc_cidr`: VPC CIDR block

**Outputs:**
- `security_group_id`: Security group ID

### EC2 Module
Creates EC2 instances including a bastion host and private application instances.

**Components:**
- **Bastion Host**: Public-facing instance in public subnet (t3.micro)
  - Auto-assigned public IP
  - Gateway for SSH/secure access to private instances
  - Includes CloudWatch and SSM agent
- **Private Instances**: One instance per private subnet (t3.micro)
  - No public IP (isolated from internet)
  - Managed via SSM Session Manager
  - CloudWatch monitoring enabled
  
**Inputs:**
- `environment`: Environment name
- `public_subnet_id`: Public subnet ID for bastion host
- `private_subnet_ids`: List of private subnet IDs
- `security_group_id`: Security group ID
- `bastion_instance_type`: Instance type for bastion (default: t3.micro)
- `private_instance_type`: Instance type for private instances (default: t3.micro)

**Outputs:**
- `bastion_id`: Bastion host instance ID
- `bastion_public_ip`: Bastion host public IP address
- `bastion_private_ip`: Bastion host private IP address
- `private_instance_ids`: List of private instance IDs
- `private_instance_private_ips`: List of private instance IP addresses

### Auto Scaling Group Module
Creates and manages Auto Scaling Group for private instances with automatic scaling policies.

**Components:**
- **Launch Template**: Defines instance configuration, user data, and tagging
- **Auto Scaling Group**: Distributes instances across private subnets
- **Scaling Policies**: 
  - Scale Up: When CPU utilization > 70%
  - Scale Down: When CPU utilization < 30%
- **CloudWatch Alarms**: Monitor CPU metrics and trigger scaling actions
- **User Data**: Installs Apache web server, SSM agent, and CloudWatch agent

**Configuration by Environment:**
- **Dev**: Min 1, Max 3, Desired 2 instances
- **Staging**: Min 1, Max 3, Desired 2 instances
- **Prod**: Min 1, Max 4, Desired 3 instances

**Inputs:**
- `environment`: Environment name
- `private_subnet_ids`: List of private subnet IDs for ASG distribution
- `security_group_id`: Security group ID for ASG instances
- `instance_type`: EC2 instance type (default: t3.micro)
- `min_size`: Minimum number of instances (default: 1)
- `max_size`: Maximum number of instances (default: 3)
- `desired_capacity`: Desired number of instances (default: 2)
- `health_check_type`: Type of health check - EC2 or ELB (default: EC2)
- `health_check_grace_period`: Seconds to wait before health checks (default: 300)

**Outputs:**
- `autoscaling_group_name`: ASG name
- `autoscaling_group_arn`: ASG ARN
- `launch_template_id`: Launch template ID
- `scale_up_policy_arn`: Scale up policy ARN
- `scale_down_policy_arn`: Scale down policy ARN

### Application Load Balancer Module
Creates a production-grade Application Load Balancer with advanced features, monitoring, and security.

**Components:**
- **Application Load Balancer**: Multi-AZ ALB in public subnets
- **Target Group**: Health checks and connection draining
- **HTTPS/TLS Support**: Configurable SSL policy for secure connections
- **HTTP Redirect**: Automatic redirect to HTTPS (in production)
- **Access Logging**: S3 bucket for ALB access logs (for compliance/auditing)
- **Security Groups**: Separate ALB and instance security groups
- **CloudWatch Integration**: Comprehensive monitoring with alarms and dashboards
- **Auto Scaling Attachment**: Automatic instance registration with ALB

**Key Features:**
- ✓ Multi-AZ deployment for high availability
- ✓ HTTP/2 and cross-zone load balancing enabled
- ✓ Advanced health checks with configurable path, interval, and thresholds
- ✓ Sticky sessions support (enabled in production)
- ✓ Connection draining for graceful shutdowns
- ✓ Access logging to encrypted S3 bucket
- ✓ CloudWatch alarms for monitoring:
  - Healthy/Unhealthy host count
  - Target response time
  - 4XX and 5XX errors
- ✓ CloudWatch dashboard for real-time metrics
- ✓ Deletion protection (enabled in production)
- ✓ HTTPS/TLS with configurable SSL policy

**Environment-Specific Configuration:**
- **Dev & Staging**: 
  - No deletion protection
  - HTTP only (no HTTPS)
  - Access logs enabled
  - Health checks enabled
- **Production**:
  - Deletion protection enabled
  - HTTPS required (HTTP redirects to HTTPS)
  - Access logs enabled
  - Sticky sessions enabled
  - Higher health check standards

**Inputs:**
- `environment`: Environment name
- `vpc_id`: VPC ID
- `public_subnet_ids`: Public subnet IDs for ALB
- `instance_security_group_id`: Security group for instances
- `autoscaling_group_name`: ASG name for target attachment
- `enable_deletion_protection`: Enable ALB deletion protection (default: true)
- `enable_access_logs`: Enable S3 access logging (default: true)
- `enable_https`: Enable HTTPS listener (default: true)
- `allowed_cidr_blocks`: CIDR blocks allowed to access ALB (default: 0.0.0.0/0)
- `target_port`: Port where application listens (default: 80)
- `health_check_path`: Health check path (default: /)
- `health_check_matcher`: HTTP status codes for healthy response (default: 200)
- `health_check_healthy_threshold`: Successful health checks before marking healthy (default: 2)
- `health_check_unhealthy_threshold`: Failed health checks before marking unhealthy (default: 2)
- `health_check_timeout`: Health check timeout in seconds (default: 5)
- `health_check_interval`: Health check interval in seconds (default: 30)
- `enable_stickiness`: Enable sticky sessions (default: false)
- `stickiness_cookie_duration`: Cookie duration in seconds (default: 86400)
- `deregistration_delay`: Time to drain connections in seconds (default: 30)
- `certificate_arn`: ACM certificate ARN for HTTPS (required for production)
- `ssl_policy`: SSL policy name (default: ELBSecurityPolicy-TLS-1-2-Ext-2018-06)
- `alarm_actions`: SNS topic ARNs for alarm notifications (optional)

**Outputs:**
- `alb_id`: ALB ID
- `alb_arn`: ALB ARN
- `alb_dns_name`: DNS name for accessing ALB
- `alb_zone_id`: Zone ID for Route53 alias records
- `alb_url`: HTTP URL of ALB
- `alb_https_url`: HTTPS URL of ALB (if enabled)
- `alb_security_group_id`: Security group ID of ALB
- `target_group_id`: Target group ID
- `target_group_arn`: Target group ARN
- `s3_bucket_name`: S3 bucket name for access logs
- `s3_bucket_arn`: S3 bucket ARN
- `cloudwatch_dashboard_name`: CloudWatch dashboard name

## Best Practices Implemented

✓ **Modularity**: Reusable modules for core components (VPC, Subnets, Security Groups, EC2, ASG, ALB)
✓ **Environment Separation**: Dev, staging, prod isolated configurations with different capacities
✓ **State Management**: Remote S3 backend with encryption and DynamoDB locking
✓ **Tagging**: Consistent tagging strategy across all resources
✓ **Documentation**: Clear structure and inline comments
✓ **Variables**: Fully parameterized for flexibility across environments
✓ **Automation**: Shell scripts for common operations
✓ **Security**: 
  - Encrypted S3 state backend
  - Private subnets for application instances
  - Security groups with least privilege access
  - Bastion host for secure management
  - SSM Session Manager for agentless access
  - HTTPS/TLS support with configurable SSL policies
  - ALB access logging for compliance auditing
✓ **High Availability**: 
  - Multi-AZ deployment
  - Auto Scaling Groups for resilience
  - Automatic scaling based on CPU metrics
  - Distributed across private subnets
  - Application Load Balancer for traffic distribution
✓ **Monitoring**: 
  - CloudWatch integration with automatic scaling alarms
  - ALB-specific alarms (healthy/unhealthy hosts, response time, errors)
  - CloudWatch dashboards for real-time metrics
✓ **Load Balancing**:
  - Application Load Balancer with advanced routing
  - Health checks with configurable thresholds
  - Sticky sessions and connection draining
  - Access logging for auditing and troubleshooting

## Common Commands

```bash
# Validate syntax
./scripts/validate.sh

# Format code
terraform fmt -recursive .

# Show state
terraform state list
terraform state show <resource>

# Destroy infrastructure
./scripts/destroy.sh dev

# Get outputs
terraform output <output_name>

# Get specific outputs
terraform output bastion_public_ip
terraform output private_instance_ids
terraform output autoscaling_group_name
```

## Accessing Instances

### Method 1: SSH via Bastion Host
```bash
# Get bastion public IP
BASTION_IP=$(terraform output -raw bastion_public_ip)

# SSH to bastion
ssh -i your-key-pair.pem ec2-user@$BASTION_IP

# From bastion, SSH to private instance (using private IP)
ssh -i your-key-pair.pem ec2-user@<private-instance-ip>
```

### Method 2: AWS Systems Manager Session Manager (Recommended)
```bash
# List all instances
aws ec2 describe-instances --query 'Reservations[].Instances[].[InstanceId,PrivateIpAddress,Tags[?Key==`Name`].Value|[0]]' --output table

# Start session
aws ssm start-session --target <instance-id>
```

### Method 3: EC2 Instance Connect
```bash
# Use AWS Console or CLI
aws ec2-instance-connect send-ssh-public-key \
  --instance-id <instance-id> \
  --instance-os-user ec2-user \
  --ssh-public-key file://~/.ssh/id_rsa.pub
```

## Accessing Application via Load Balancer

### Get ALB DNS Name
```bash
# Http URL
ALB_URL=$(terraform output -raw alb_http_url)
echo $ALB_URL

# Or get just the DNS name
ALB_DNS=$(terraform output -raw alb_dns_name)
echo $ALB_DNS

# HTTPS URL (if enabled)
ALB_HTTPS=$(terraform output -raw alb_https_url)
echo $ALB_HTTPS
```

### Test ALB Connectivity
```bash
# HTTP test
curl -v http://$ALB_DNS

# HTTPS test (production)
curl -v https://$ALB_DNS

# Check ALB health
aws elbv2 describe-target-health \
  --target-group-arn $(terraform output -raw target_group_arn) \
  --query 'TargetHealthDescriptions[*].[Target.Id,TargetHealth.State,TargetHealth.Description]' \
  --output table
```

### Monitor ALB Performance
```bash
# View CloudWatch dashboard (in AWS Console or via CLI)
DASHBOARD=$(terraform output -raw cloudwatch_dashboard_name)
echo "View dashboard: $DASHBOARD"

# Check ALB metrics
aws cloudwatch get-metric-statistics \
  --namespace AWS/ApplicationELB \
  --metric-name TargetResponseTime \
  --start-time $(date -u -d '-1 hour' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 300 \
  --statistics Average \
  --dimensions Name=LoadBalancer,Value=$(terraform output -raw alb_arn | awk -F':' '{print $NF}')
```

### Access ALB Logs
```bash
# List access logs in S3
S3_BUCKET=$(terraform output -raw s3_alb_logs_bucket)
aws s3 ls s3://$S3_BUCKET/alb-logs/

# Download and view logs
aws s3 sync s3://$S3_BUCKET/alb-logs/ ./alb-logs/
# Logs are gzipped, decompress to view
gunzip alb-logs/*
cat alb-logs/*
```

## Requirements

- Terraform >= 1.0
- AWS CLI configured with credentials
- Bash shell (for scripts)

## ALB Configuration Guide

### Development & Staging (HTTP Only)
Default configuration uses HTTP (port 80) without HTTPS. Suitable for internal testing.

```bash
# In environments/dev/terraform.tfvars or environments/staging/terraform.tfvars
# ALB HTTP configuration is enabled by default
```

### Production (HTTPS Required)
Production environment requires HTTPS with TLS/SSL certificates.

#### Step 1: Create or Import Certificate in AWS Certificate Manager
```bash
# Request a new certificate (if you don't have one)
aws acm request-certificate \
  --domain-name example.com \
  --subject-alternative-names www.example.com \
  --validation-method DNS \
  --region us-east-1

# Or import an existing certificate
aws acm import-certificate \
  --certificate fileb:///path/to/certificate.pem \
  --certificate-chain fileb:///path/to/chain.pem \
  --private-key fileb:///path/to/private-key.pem \
  --region us-east-1
```

#### Step 2: Get Certificate ARN
```bash
# List certificates
aws acm list-certificates --region us-east-1 --query 'CertificateSummaryList[*].[CertificateArn,DomainName]' --output table

# Or describe a specific certificate
aws acm describe-certificate --certificate-arn arn:aws:acm:us-east-1:123456789012:certificate/xxxxx
```

#### Step 3: Update Production Configuration
```bash
# In environments/prod/terraform.tfvars
alb_certificate_arn = "arn:aws:acm:us-east-1:123456789012:certificate/xxxxx"

# Optionally enable SNS alarms
alb_alarm_actions = ["arn:aws:sns:us-east-1:123456789012:your-sns-topic"]
```

#### Step 4: Configure Custom Domain with Route53
```bash
# Get ALB Zone ID and DNS name
ALB_ZONE_ID=$(terraform output -raw alb_zone_id)
ALB_DNS=$(terraform output -raw alb_dns_name)

# Create Route53 alias record (via AWS Console or CLI)
aws route53 change-resource-record-sets \
  --hosted-zone-id <your-hosted-zone-id> \
  --change-batch "{
    \"Changes\": [{
      \"Action\": \"CREATE\",
      \"ResourceRecordSet\": {
        \"Name\": \"app.example.com\",
        \"Type\": \"A\",
        \"AliasTarget\": {
          \"HostedZoneId\": \"$ALB_ZONE_ID\",
          \"DNSName\": \"$ALB_DNS\",
          \"EvaluateTargetHealth\": true
        }
      }
    }]
  }"
```

### ALB Health Check Configuration

Customize health checks for your application:

```hcl
# In environments/{env}/terraform.tfvars
alb_health_check_path = "/health"              # Application health endpoint
alb_health_check_matcher = "200,301"            # Acceptable HTTP status codes
alb_health_check_interval = 30                  # Check every 30 seconds
alb_health_check_timeout = 5                    # 5 second timeout
alb_health_check_healthy_threshold = 3          # 3 consecutive successes
alb_health_check_unhealthy_threshold = 2        # 2 consecutive failures
```

### Sticky Sessions
Enable sticky sessions for stateful applications:

```hcl
# In environments/{env}/terraform.tfvars
alb_enable_stickiness = true
alb_stickiness_cookie_duration = 86400          # 1 day in seconds
```

## Deployed Resources Summary

### Per Environment
Each environment (dev, staging, prod) deploys:

**Networking:**
- 1 VPC
- 1 Internet Gateway
- 2-4 Public Subnets
- 2-4 Private Subnets
- 1 Public Route Table
- Security Groups (VPC, ALB)

**Compute:**
- 1 Bastion Host (Public Subnet)
- 2-4 Private Instances (one per private subnet)
- 1 Auto Scaling Group (1-4 instances depending on load)
- 1 Launch Template

**Load Balancing & Routing:**
- 1 Application Load Balancer (Multi-AZ in public subnets)
- 1 Target Group
- 1 HTTP Listener (port 80)
- 1 HTTPS Listener (port 443) - Production only
- HTTP → HTTPS Redirect (Production only)
- 1 S3 Bucket for ALB access logs (encrypted)

**Monitoring & Management:**
- CloudWatch Metrics Collection
- CloudWatch Alarms (High/Low CPU, Healthy/Unhealthy hosts, Response time, 4XX/5XX errors)
- CloudWatch Dashboard (ALB-specific dashboard)
- SSM Session Manager Access
- CloudWatch Logs

**State Management:**
- S3 Backend (Encrypted)
- DynamoDB Lock Table

## Troubleshooting

### Backend access denied
- Verify AWS credentials
- Check S3 bucket permissions
- Ensure DynamoDB table exists

### Plan shows unexpected changes
- Check `terraform.tfvars` values
- Verify module versions
- Run `terraform refresh`

### State lock issues
- Check for orphaned locks in DynamoDB
- Delete stale lock if necessary: `aws dynamodb delete-item --table-name terraform-locks --key '{"LockID": {"S": "..."}}'`

### Instances not launching
- Check security group rules
- Verify subnet has available IPs
- Check IAM permissions for SSM and CloudWatch
- Review EC2 user data logs: `tail -f /var/log/user-data.log`

### Auto Scaling not working
- Verify CloudWatch alarms are active
- Check ASG desired capacity matches configuration
- Ensure IAM role allows scaling operations
- Review CloudWatch metrics in AWS Console

### Cannot access private instances
- Verify security group allows traffic from bastion/SSM
- Check VPC route tables for private subnets
- Ensure NAT Gateway exists (if internet access needed)
- Verify SSM agent is running: `sudo systemctl status amazon-ssm-agent`

## Auto Scaling Management

### View ASG Status
```bash
ASG_NAME=$(terraform output -raw autoscaling_group_name)

# Get current capacity
aws autoscaling describe-auto-scaling-groups \
  --auto-scaling-group-names $ASG_NAME \
  --query 'AutoScalingGroups[0].[MinSize,MaxSize,DesiredCapacity,length(Instances)]' \
  --output table

# View running instances
aws autoscaling describe-auto-scaling-groups \
  --auto-scaling-group-names $ASG_NAME \
  --query 'AutoScalingGroups[0].Instances[].InstanceId' \
  --output table
```

### Manually Update Desired Capacity
```bash
# Scale to 4 instances
aws autoscaling set-desired-capacity \
  --auto-scaling-group-name $ASG_NAME \
  --desired-capacity 4

# Scale to 1 instance
aws autoscaling set-desired-capacity \
  --auto-scaling-group-name $ASG_NAME \
  --desired-capacity 1
```

### Update ASG Capacity via Terraform
```bash
# Modify terraform.tfvars
asg_desired_capacity = 5

# Then apply
terraform plan
terraform apply
```

### Monitor Scaling Events
```bash
# View scaling activities
aws autoscaling describe-scaling-activities \
  --auto-scaling-group-name $ASG_NAME \
  --query 'Activities[0:5].[StartTime,Description,StatusCode]' \
  --output table
```

### ALB-Specific Troubleshooting

#### Targets Marked as Unhealthy
```bash
# Check health status
TG_ARN=$(terraform output -raw target_group_arn)
aws elbv2 describe-target-health \
  --target-group-arn $TG_ARN \
  --query 'TargetHealthDescriptions[*].[Target.Id,TargetHealth.State,TargetHealth.Description,TargetHealth.Reason]' \
  --output table

# Common causes:
# - Instance not running application on configured port
# - Health check path returns non-200 status
# - Security group rules blocking health check traffic
# - Application takes too long to respond

# Solutions:
# 1. SSH into instance and check application is running
# 2. Verify health check path endpoint returns healthy response
# 3. Review security group ingress rules allow ALB traffic
# 4. Increase health_check_timeout if application is slow to start
# 5. Add instance IAM role if application needs AWS permissions
```

#### ALB Not Receiving Traffic
```bash
# Check ALB status
ALB_ARN=$(terraform output -raw alb_arn)
aws elbv2 describe-load-balancers \
  --load-balancer-arns $ALB_ARN

# Verify target group has healthy targets
TG_ARN=$(terraform output -raw target_group_arn)
aws elbv2 describe-target-health --target-group-arn $TG_ARN

# Check ALB security group allows inbound traffic
ALB_SG=$(terraform output -raw alb_security_group_id)
aws ec2 describe-security-groups --group-ids $ALB_SG --query 'SecurityGroups[0].IpPermissions'

# Test ALB directly
curl -v http://$(terraform output -raw alb_dns_name)
```

#### HTTPS/Certificate Issues
```bash
# Verify certificate is valid and not expired
CERT_ARN=$(terraform output --json alb_certificate_arn 2>/dev/null | tr -d '"')
aws acm describe-certificate --certificate-arn $CERT_ARN

# Check certificate domain matches your custom domain
# Check HTTPS listener exists in production
aws elbv2 describe-listeners \
  --load-balancer-arn $(terraform output -raw alb_arn) \
  --query 'Listeners[*].[Protocol,Port,DefaultActions[0].Type]'

# If certificate expired or doesn't match domain:
# 1. Request new certificate in ACM
# 2. Update alb_certificate_arn in terraform.tfvars
# 3. Run terraform apply
```

#### Access Logs Not Being Written
```bash
# Verify S3 bucket exists and ALB has permission
S3_BUCKET=$(terraform output -raw s3_alb_logs_bucket)
aws s3 ls s3://$S3_BUCKET/

# Check bucket policy allows ALB account access
aws s3api get-bucket-policy --bucket $S3_BUCKET

# If issues:
# 1. Verify ALB has logs enabled: check enable_alb_access_logs in terraform.tfvars
# 2. Check S3 bucket policy grants PutObject permission to ALB service account
# 3. Verify bucket has public access block disabled for logging
# 4. Re-run terraform apply to recreate bucket policy
```

## Architecture Overview

The infrastructure follows a highly available, secure, production-grade architecture:

1. **Network Layer**: VPC with public and private subnets across multiple AZs
2. **Load Balancing Layer**: Application Load Balancer in public subnets with:
   - Multi-AZ distribution for high availability
   - HTTPS/TLS termination (production)
   - Health-check driven routing
   - Access logging for auditing
3. **Access Layer**: Bastion host in public subnet for SSH access
4. **Application Layer**: Private instances managed by Auto Scaling Group
5. **Security Layer**: 
   - Security groups restrict ALB traffic to HTTP/HTTPS
   - Security groups restrict instance traffic to ALB only
   - Instances isolated in private subnets
6. **Monitoring Layer**: 
   - CloudWatch metrics and alarms drive scaling decisions
   - ALB-specific dashboards track load balancer health
   - Access logs provide traffic analysis
7. **Management Layer**: SSM Session Manager for secure instance access
8. **State Management**: S3 backend with DynamoDB locking

### Data Flow
```
Internet → ALB (Public Subnets) → Target Group → ASG Instances (Private Subnets)
         ↓
      HTTPS Termination (Prod)
      Health Checks
      Access Logging
```

## Support & Maintenance

- Review state files regularly
- Implement backup strategy for state files
- Keep Terraform and AWS provider updated
- Document any custom modifications
