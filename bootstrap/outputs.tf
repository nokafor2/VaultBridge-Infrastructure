output "state_bucket_name" {
  # Output the bucket name so it can be copied into `infra/backend.tf`.
  value       = aws_s3_bucket.vaultbridge_tf_state.bucket
  description = "Name of the S3 bucket used for Terraform remote state."
}

output "lock_table_name" {
  # Output the DynamoDB table name so it can be copied into `infra/backend.tf`.
  value       = aws_dynamodb_table.vaultbridge_tf_lock.name
  description = "Name of the DynamoDB table used for Terraform state locking."
}

