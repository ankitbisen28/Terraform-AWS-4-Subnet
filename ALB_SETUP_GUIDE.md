# Application Load Balancer (ALB) Setup Guide

## Quick Start

### For Development & Staging
Your ALB is automatically configured with HTTP on port 80. No additional setup required!

```bash
# Get ALB URL
cd environments/dev
terraform output alb_http_url

# Test ALB
curl http://<ALB_DNS_NAME>
```

### For Production
Production requires HTTPS/TLS certificates. Follow the steps below.

---

## Production HTTPS Setup (Step-by-Step)

### Step 1: Create or Import SSL Certificate

#### Option A: Request New Certificate (Recommended)
```bash
# Request a public certificate from AWS Certificate Manager
aws acm request-certificate \
  --domain-name example.com \
  --subject-alternative-names www.example.com *.example.com \
  --validation-method DNS \
  --region us-east-1

# Returns: CertificateArn value - copy this
```

You'll need to validate the certificate by adding DNS records. AWS ACM will provide instructions in the console.

#### Option B: Import Existing Certificate
```bash
# If you have an existing certificate from another provider
aws acm import-certificate \
  --certificate fileb:///path/to/certificate.pem \
  --certificate-chain fileb:///path/to/chain.pem \
  --private-key fileb:///path/to/private-key.pem \
  --region us-east-1
```

### Step 2: Get Certificate ARN

```bash
# List all certificates
aws acm list-certificates --region us-east-1 --query 'CertificateSummaryList[*].[CertificateArn,DomainName]' --output table

# Get details of a specific certificate
aws acm describe-certificate \
  --certificate-arn arn:aws:acm:us-east-1:123456789012:certificate/12345678-1234-1234-1234-123456789012
```

### Step 3: Update Production Terraform Configuration

Edit `environments/prod/terraform.tfvars`:

```hcl
# Required: Your ACM certificate ARN
alb_certificate_arn = "arn:aws:acm:us-east-1:123456789012:certificate/12345678-1234-1234-1234-123456789012"

# Optional: Enable SNS alarms for monitoring
alb_alarm_actions = ["arn:aws:sns:us-east-1:123456789012:your-topic-name"]

# Optional: Customize health checks
alb_health_check_path = "/health"
alb_health_check_matcher = "200,301"

# Optional: Enable sticky sessions for stateful apps
alb_enable_stickiness = true
alb_stickiness_cookie_duration = 86400  # 1 day
```

### Step 4: Deploy to Production

```bash
cd environments/prod

# Review changes
terraform plan

# Apply infrastructure
terraform apply
```

### Step 5: Configure DNS (Route53)

```bash
# Get ALB information from outputs
cd environments/prod
terraform output alb_dns_name
terraform output alb_zone_id

# Create Route53 alias record (choose one method):
```

**Option A: AWS Console**
1. Go to Route53 → Hosted Zones
2. Select your domain
3. Create Record → Alias
4. Name: `app.example.com` (or your subdomain)
5. Type: A
6. Alias to Network Load Balancer
7. Region: us-east-1
8. ALB: Select your ALB from dropdown
9. Evaluate Target Health: Yes
10. Create Records

**Option B: AWS CLI**
```bash
# Get zone ID (your hosted zone, not ALB zone ID)
ZONE_ID="Z1234567890ABC"  # Your Route53 hosted zone ID

# Get ALB details from Terraform
ALB_DNS=$(terraform output -raw alb_dns_name)
ALB_ZONE_ID=$(terraform output -raw alb_zone_id)

# Create alias record
aws route53 change-resource-record-sets \
  --hosted-zone-id $ZONE_ID \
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

### Step 6: Verify HTTPS

```bash
# Test HTTPS endpoint
curl -v https://app.example.com

# Check certificate details
echo | openssl s_client -servername app.example.com -connect app.example.com:443 2>/dev/null | openssl x509 -noout -text

# Verify certificate chain
curl -vI https://app.example.com
```

---

## ALB Health Check Configuration

### Default Health Check
- **Path**: / (root)
- **Matcher**: 200 (HTTP 200 OK)
- **Interval**: 30 seconds
- **Timeout**: 5 seconds
- **Healthy Threshold**: 2 successful checks
- **Unhealthy Threshold**: 2 failed checks

### Customize for Your Application

Edit `environments/{env}/terraform.tfvars`:

```hcl
# Application-specific health check path
alb_health_check_path = "/api/health"

# Accept multiple status codes
alb_health_check_matcher = "200,201,204"

# Faster health checks (risky - app must respond quickly)
alb_health_check_interval = 15  # Every 15 seconds
alb_health_check_timeout = 3    # 3 second timeout

# More lenient health checks (slower failure detection)
alb_health_check_healthy_threshold = 3    # 3 successes before healthy
alb_health_check_unhealthy_threshold = 3  # 3 failures before unhealthy
```

### Implement Health Check Endpoint

Example in your application:

**Node.js (Express.js)**
```javascript
app.get('/api/health', (req, res) => {
  res.status(200).json({ status: 'OK', timestamp: new Date() });
});
```

**Python (Flask)**
```python
@app.route('/api/health')
def health():
    return jsonify({'status': 'OK', 'timestamp': datetime.now()})
```

**Go (Gin)**
```go
router.GET("/api/health", func(c *gin.Context) {
    c.JSON(200, gin.H{"status": "OK"})
})
```

---

## Sticky Sessions

For stateful applications that require users to connect to the same instance:

```hcl
# Enable sticky sessions
alb_enable_stickiness = true

# Cookie duration (default: 1 day)
alb_stickiness_cookie_duration = 86400

# Common durations:
# 3600 = 1 hour
# 86400 = 1 day (24 hours)
# 604800 = 1 week
```

---

## Connection Draining (Graceful Shutdown)

When instances are removed from the ALB, in-flight requests continue until timeout:

```hcl
# Wait up to 30 seconds for requests to complete
alb_deregistration_delay = 30  # seconds

# For long-running requests, increase this:
# alb_deregistration_delay = 300  # 5 minutes
```

---

## Monitoring & Troubleshooting

### View ALB Metrics Dashboard
```bash
cd environments/prod
DASHBOARD=$(terraform output cloudwatch_dashboard_name)
echo "Visit AWS CloudWatch → Dashboards → $DASHBOARD"
```

### Check Target Health
```bash
# Get target health status
TARGET_GROUP=$(terraform output -raw target_group_arn)
aws elbv2 describe-target-health \
  --target-group-arn $TARGET_GROUP \
  --query 'TargetHealthDescriptions[*].[Target.Id,TargetHealth.State,TargetHealth.Description]' \
  --output table
```

### View ALB Access Logs
```bash
# List logs in S3
S3_BUCKET=$(terraform output -raw s3_alb_logs_bucket)
aws s3 ls s3://$S3_BUCKET/alb-logs/

# Download logs
aws s3 sync s3://$S3_BUCKET/alb-logs/ ./local-logs/

# Logs are gzipped, decompress:
gunzip ./local-logs/*.gz

# View log contents
cat ./local-logs/* | head -20
```

### Common Issues and Fixes

**Targets showing UNHEALTHY:**
1. Check health check path returns correct status code
2. Verify application is running on target port
3. Review security group rules allow ALB traffic
4. Check application logs on instance: `tail -f /var/log/httpd/access_log`

**Cannot connect via HTTPS:**
1. Verify certificate ARN is correct and valid
2. Check certificate domain matches your DNS
3. Wait 1-2 minutes for certificate to propagate
4. Verify Route53 alias record points to correct Hosted Zone ID

**ALB returns 502/504 errors:**
1. Check target health status
2. Verify health check path and matcher
3. Check application logs on instances
4. Increase deregistration_delay if requests are slow
5. Check CloudWatch logs for details

---

## Environment Variables & Secrets

### Pass Secrets to Instances

For credentials or sensitive configuration:

**Option 1: Environment Variables (Development only)**
```bash
# In EC2 instance user data script
export DB_PASSWORD=$(aws secretsmanager get-secret-value --secret-id prod/db/password --query SecretString --output text)
```

**Option 2: AWS Secrets Manager (Production)**
```bash
# Store secrets
aws secretsmanager create-secret --name prod/db/password --secret-string "mypassword"

# Retrieve in application
aws secretsmanager get-secret-value --secret-id prod/db/password
```

**Option 3: Parameter Store**
```bash
# Store parameter
aws ssm put-parameter --name /prod/db/host --value "mydb.rds.amazonaws.com"

# Retrieve in application  
aws ssm get-parameter --name /prod/db/host --query 'Parameter.Value'
```

---

## Advanced Configurations

### Restrict ALB Access by IP

```hcl
# Only allow specific IPs/CIDR blocks
alb_allowed_cidr_blocks = [
  "203.0.113.0/24",      # Office network
  "198.51.100.0/24",     # VPN network
  "10.0.0.0/8"           # Internal network (other VPCs via VPN)
]
```

### Custom SSL Policy

```hcl
# For highest compatibility
alb_ssl_policy = "ELBSecurityPolicy-2016-08"

# For maximum security (TLS 1.2+ only)
alb_ssl_policy = "ELBSecurityPolicy-TLS-1-2-2017-01"

# Custom modern policy
alb_ssl_policy = "ELBSecurityPolicy-TLS-1-2-Ext-2018-06"
```

### SNS Alarms

Set up notifications when ALB health issues occur:

```bash
# Create SNS topic
aws sns create-topic --name alb-alerts --region us-east-1
# Returns: TopicArn

# Subscribe to alerts
aws sns subscribe \
  --topic-arn arn:aws:sns:us-east-1:123456789012:alb-alerts \
  --protocol email \
  --notification-endpoint your-email@example.com

# Update terraform.tfvars
alb_alarm_actions = ["arn:aws:sns:us-east-1:123456789012:alb-alerts"]
```

---

## Next Steps

1. **Verify Deployment**: Check all instances are healthy in ALB
2. **Load Testing**: Use tools like Apache JMeter or LoadRunner
3. **Set Up Backups**: Implement automated database backups
4. **Enable WAF**: Add AWS WAF rules to ALB (optional)
5. **Monitor Costs**: Set up AWS Cost Explorer budgets
6. **Document**: Add runbooks for incident response

---

## Support

For issues or questions:
1. Check CloudWatch Logs and Dashboards
2. Review Terraform outputs: `terraform output`
3. Test health check endpoint manually
4. Review AWS documentation:
   - https://docs.aws.amazon.com/elasticloadbalancing/
   - https://docs.aws.amazon.com/acm/
