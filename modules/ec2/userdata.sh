#!/bin/bash
# User data script for EC2 instances

# Update system
yum update -y
yum install -y amazon-cloudwatch-agent
yum install -y amazon-ssm-agent
yum install -y git curl wget

# Enable SSM Session Manager for secure access
systemctl enable amazon-ssm-agent
systemctl start amazon-ssm-agent

# Install CloudWatch agent
systemctl enable amazon-cloudwatch-agent
systemctl start amazon-cloudwatch-agent

# Create log file
echo "Instance initialized in ${environment} environment" >> /var/log/user-data.log
