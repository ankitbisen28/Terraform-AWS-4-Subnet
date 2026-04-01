#!/bin/bash
# Terraform initialization script
# Usage: ./init.sh [environment]

ENVIRONMENT=${1:-dev}
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
ENV_DIR="$PROJECT_ROOT/environments/$ENVIRONMENT"

if [ ! -d "$ENV_DIR" ]; then
    echo "Error: Environment directory not found: $ENV_DIR"
    exit 1
fi

echo "Initializing Terraform for $ENVIRONMENT environment..."
cd "$ENV_DIR"

terraform init -upgrade

if [ $? -eq 0 ]; then
    echo "✓ Terraform initialized successfully for $ENVIRONMENT"
    terraform fmt -recursive "$PROJECT_ROOT"
else
    echo "✗ Terraform initialization failed"
    exit 1
fi
