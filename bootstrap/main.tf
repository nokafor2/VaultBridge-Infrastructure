terraform {
  # VaultBridge bootstrap workspace: local state only.
  # This workspace must run first to create the remote backend resources.
  required_version = ">= 1.6.0"

  required_providers {
    # AWS provider used to create the S3 backend bucket and DynamoDB lock table.
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  # AWS region where the backend resources will live.
  region = var.aws_region
}

# S3 bucket used to store Terraform remote state for VaultBridge.
resource "aws_s3_bucket" "vaultbridge_tf_state" {
  # Globally unique S3 bucket name for state storage.
  bucket = var.state_bucket_name

  # Prevent accidental bucket deletion (recommended for state buckets).
  lifecycle {
    prevent_destroy = true
  }

  # Tags help VaultBridge identify ownership and purpose.
  tags = {
    # Human-friendly project identifier.
    Project = var.project_name

    # Clear purpose label.
    Purpose = "terraform-remote-state"

    # Company reference as requested.
    Company = "VaultBridge"
  }
}

# Enforces blocking all public access to the Terraform state bucket.
resource "aws_s3_bucket_public_access_block" "vaultbridge_tf_state" {
  # The bucket to apply public access blocking to.
  bucket = aws_s3_bucket.vaultbridge_tf_state.id

  # Block new public ACLs.
  block_public_acls = true

  # Block new public bucket policies.
  block_public_policy = true

  # Ignore any existing public ACLs.
  ignore_public_acls = true

  # Restrict the bucket from having public policies.
  restrict_public_buckets = true
}

# Enables versioning so state history is preserved (helps recovery from mistakes).
resource "aws_s3_bucket_versioning" "vaultbridge_tf_state" {
  # The bucket to enable versioning on.
  bucket = aws_s3_bucket.vaultbridge_tf_state.id

  versioning_configuration {
    # Keep multiple versions of objects (including tfstate).
    status = "Enabled"
  }
}

# Encrypts Terraform state at rest using SSE-S3 (AES256).
resource "aws_s3_bucket_server_side_encryption_configuration" "vaultbridge_tf_state" {
  # The bucket to configure encryption on.
  bucket = aws_s3_bucket.vaultbridge_tf_state.id

  rule {
    apply_server_side_encryption_by_default {
      # Use S3-managed keys for encryption at rest.
      sse_algorithm = "AES256"
    }
  }
}

# DynamoDB table used for state locking to prevent concurrent applies.
resource "aws_dynamodb_table" "vaultbridge_tf_lock" {
  # DynamoDB table name for Terraform locks.
  name = var.lock_table_name

  # On-demand billing is simplest for small teams / training projects.
  billing_mode = "PAY_PER_REQUEST"

  # Terraform expects a string partition key named "LockID".
  hash_key = "LockID"

  attribute {
    # Partition key attribute name.
    name = "LockID"
    
    # Attribute type string.
    type = "S"
  }

  # Prevent accidental table deletion (recommended for lock tables).
  lifecycle {
    prevent_destroy = true
  }

  # Tags help VaultBridge identify ownership and purpose.
  tags = {
    Project = var.project_name
    Purpose = "terraform-state-locking"
    Company = "VaultBridge"
  }
}

