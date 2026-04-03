terraform {
  # VaultBridge main workspace uses a remote backend in S3.
  # The S3 bucket and DynamoDB table must already exist (created by the bootstrap workspace).
  backend "s3" {
    # Name of the S3 bucket that stores Terraform state.
    bucket = "vaultbridge-s3-bucket"

    # Path within the bucket for this workspace's state file.
    key = "infra/terraform.tfstate"

    # Region where the bucket and DynamoDB lock table live.
    region = "eu-west-2"

    # DynamoDB table used for state locking.
    # dynamodb_table = "REPLACE_WITH_BOOTSTRAP_LOCK_TABLE_NAME"
    dynamodb_table = "vaultbridge-terraform-locks"

    # Encrypt the state object at rest in S3.
    encrypt = true
  }
}

