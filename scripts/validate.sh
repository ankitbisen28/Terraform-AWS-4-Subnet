#!/bin/bash
# Validate Terraform configuration
# Usage: ./validate.sh

PROJECT_ROOT="$(dirname "$(dirname "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)")")"

echo "Validating Terraform configuration..."

# Validate all module directories
for dir in "$PROJECT_ROOT"/modules/*/; do
    echo "Validating $(basename "$dir")..."
    cd "$dir"
    terraform init -backend=false >/dev/null 2>&1
    terraform validate
    if [ $? -ne 0 ]; then
        echo "✗ Validation failed in $(basename "$dir")"
        exit 1
    fi
done

# Validate all environment directories
for dir in "$PROJECT_ROOT"/environments/*/; do
    echo "Validating $(basename "$dir")..."
    cd "$dir"
    terraform init -backend=false >/dev/null 2>&1
    terraform validate
    if [ $? -ne 0 ]; then
        echo "✗ Validation failed in $(basename "$dir")"
        exit 1
    fi
done

echo "✓ All configurations are valid"
