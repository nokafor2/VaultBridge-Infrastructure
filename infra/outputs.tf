output "vpc_id" {
  # VPC ID for reference and integration.
  value       = aws_vpc.vaultbridge.id
  description = "VaultBridge VPC ID."
}

output "ec2_public_ip" {
  # Public IP address of the EC2 instance (Elastic IP).
  value       = aws_eip.app.public_ip
  description = "VaultBridge EC2 public IP (Elastic IP)."
}

output "rds_endpoint" {
  # RDS endpoint address (hostname:port) used by applications to connect.
  value       = aws_db_instance.vaultbridge.endpoint
  description = "VaultBridge RDS PostgreSQL endpoint."
}

