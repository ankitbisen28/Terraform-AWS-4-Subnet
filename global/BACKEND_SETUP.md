# Terraform Backend Configuration Guide

## S3 Backend Setup

Before running terraform init, ensure the following AWS resources exist:

### 1. Create S3 Buckets (one per environment)
```bash
aws s3api create-bucket --bucket terraform-state-dev --region us-east-1
aws s3api create-bucket --bucket terraform-state-staging --region us-east-1
aws s3api create-bucket --bucket terraform-state-prod --region us-east-1
```

### 2. Enable Versioning
```bash
aws s3api put-bucket-versioning --bucket terraform-state-dev --versioning-configuration Status=Enabled
aws s3api put-bucket-versioning --bucket terraform-state-staging --versioning-configuration Status=Enabled
aws s3api put-bucket-versioning --bucket terraform-state-prod --versioning-configuration Status=Enabled
```

### 3. Enable Encryption
```bash
aws s3api put-bucket-encryption --bucket terraform-state-dev \
  --server-side-encryption-configuration '{"Rules": [{"ApplyServerSideEncryptionByDefault": {"SSEAlgorithm": "AES256"}}]}'
```

### 4. Block Public Access
```bash
aws s3api put-public-access-block --bucket terraform-state-dev \
  --public-access-block-configuration "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"
```

### 5. Create DynamoDB Table for State Locking
```bash
aws dynamodb create-table \
  --table-name terraform-locks \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5 \
  --region us-east-1
```

## Usage

For each environment, navigate to the environment directory and run:

```bash
cd environments/dev
terraform init
terraform plan
terraform apply
```
