terraform {
  # VaultBridge infrastructure workspace: provider versions and Terraform version.
  required_version = ">= 1.6.0"

  required_providers {
    # AWS provider used to provision all VaultBridge AWS infrastructure resources.
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  # Region used for all resources in this workspace (unless overridden).
  region = var.aws_region

  default_tags {
    # Default tags applied to every supported AWS resource for consistent inventory.
    tags = {
      # Company reference as requested.
      Company = "VaultBridge"

      # Project name for grouping.
      Project = var.project_name

      # Environment label (e.g., dev, test, prod).
      Environment = var.environment
      
      # Managed-by marker for ops clarity.
      ManagedBy = "Terraform"
    }
  }
}

