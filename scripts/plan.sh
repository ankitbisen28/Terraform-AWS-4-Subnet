#!/bin/bash
# Terraform plan script
# Usage: ./plan.sh [environment]

ENVIRONMENT=${1:-dev}
PROJECT_ROOT="$(dirname "$(dirname "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)")")"
ENV_DIR="$PROJECT_ROOT/environments/$ENVIRONMENT"

if [ ! -d "$ENV_DIR" ]; then
    echo "Error: Environment directory not found: $ENV_DIR"
    exit 1
fi

echo "Running terraform plan for $ENVIRONMENT environment..."
cd "$ENV_DIR"

# Use -refresh=false to skip state refresh (faster)
# Remove -refresh=false if you need to detect manual AWS changes
terraform plan -refresh=false -out=tfplan

if [ $? -eq 0 ]; then
    echo "✓ Plan completed successfully"
    echo "Review the plan above and run './apply.sh $ENVIRONMENT' to apply changes"
else
    echo "✗ Plan failed"
    exit 1
fi
