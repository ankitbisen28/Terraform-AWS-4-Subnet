# Global variables and common configurations
# These values can be used across all environments

# Tagging standards
tags_managed_by    = "Terraform"
tags_cost_center   = "Engineering"
tags_owner         = "DevOps Team"
tags_backup_policy = "daily"

# AWS regions
primary_region   = "us-east-1"
fallback_regions = ["us-west-2", "eu-west-1"]

# Naming conventions
naming_prefix = "4-subnet"
naming_pattern = "${naming_prefix}-${environment}"
