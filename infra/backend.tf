terraform {
  # VaultBridge main workspace uses a remote backend in S3.
  # The S3 bucket and DynamoDB lock table must already exist (created by the bootstrap workspace).
  backend "s3" {
    bucket         = "vaultbridge-s3-bucket"
    key            = "infra/terraform.tfstate"
    region         = "eu-west-2"
    dynamodb_table = "vaultbridge-terraform-locks"
    encrypt        = true
  }
}
