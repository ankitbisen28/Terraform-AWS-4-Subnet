#!/bin/bash
# Terraform destroy script
# WARNING: This will destroy all infrastructure
# Usage: ./destroy.sh [environment]

ENVIRONMENT=${1:-dev}
PROJECT_ROOT="$(dirname "$(dirname "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)")")"
ENV_DIR="$PROJECT_ROOT/environments/$ENVIRONMENT"

if [ ! -d "$ENV_DIR" ]; then
    echo "Error: Environment directory not found: $ENV_DIR"
    exit 1
fi

echo "⚠️  WARNING: This will destroy all infrastructure in $ENVIRONMENT environment"
read -p "Type 'destroy-$ENVIRONMENT' to continue: " confirm

if [ "$confirm" != "destroy-$ENVIRONMENT" ]; then
    echo "Cancelled"
    exit 0
fi

cd "$ENV_DIR"
terraform destroy

echo "✓ Destroy completed"
