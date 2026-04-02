variable "project_name" {
  # VaultBridge project name used for tagging resources.
  type        = string
  description = "Project name for tagging."
  default     = "vaultbridge"
}

variable "aws_region" {
  # AWS region to create the backend resources in.
  type        = string
  description = "AWS region."
  default     = "eu-west-2"
}

variable "state_bucket_name" {
  # S3 bucket name must be globally unique across all AWS accounts.
  type        = string
  description = "S3 bucket name for Terraform state."
}

variable "lock_table_name" {
  # DynamoDB table name for Terraform state locking.
  type        = string
  description = "DynamoDB table name for Terraform lock."
  default     = "vaultbridge-terraform-locks"
}

