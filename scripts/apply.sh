#!/bin/bash
# Terraform apply script
# Usage: ./apply.sh [environment]

ENVIRONMENT=${1:-dev}
PROJECT_ROOT="$(dirname "$(dirname "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)")")"
ENV_DIR="$PROJECT_ROOT/environments/$ENVIRONMENT"

if [ ! -d "$ENV_DIR" ]; then
    echo "Error: Environment directory not found: $ENV_DIR"
    exit 1
fi

echo "WARNING: Applying changes to $ENVIRONMENT environment"
read -p "Type 'yes' to continue: " confirm

if [ "$confirm" != "yes" ]; then
    echo "Cancelled"
    exit 0
fi

cd "$ENV_DIR"

if [ -f tfplan ]; then
    terraform apply -refresh=false tfplan
    rm -f tfplan
else
    terraform apply -refresh=false
fi

if [ $? -eq 0 ]; then
    echo "✓ Apply completed successfully"
else
    echo "✗ Apply failed"
    exit 1
fi
