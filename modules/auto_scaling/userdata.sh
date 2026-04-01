#!/bin/bash
# User data script for Auto Scaling Group instances

# Update system
yum update -y
yum install -y amazon-cloudwatch-agent
yum install -y amazon-ssm-agent
yum install -y git curl wget httpd

# Enable SSM Session Manager for secure access
systemctl enable amazon-ssm-agent
systemctl start amazon-ssm-agent

# Enable and start Apache for health checks
systemctl enable httpd
systemctl start httpd

# Create a simple health check page
cat > /var/www/html/index.html <<EOF
<!DOCTYPE html>
<html>
<head><title>Health Check</title></head>
<body>
  <h1>Instance is running in ${environment} environment</h1>
  <p>Hostname: $(hostname)</p>
  <p>IP Address: $(hostname -I)</p>
</body>
</html>
EOF

# Enable CloudWatch agent
systemctl enable amazon-cloudwatch-agent
systemctl start amazon-cloudwatch-agent

# Create log file
echo "Auto Scaled instance initialized in ${environment} environment" >> /var/log/user-data.log
