variable "project_name" {
  # Base name used to prefix/tag VaultBridge resources.
  type        = string
  description = "Project name for tagging and naming."
  default     = "vaultbridge"
}

variable "environment" {
  # Environment name to separate deployments (e.g., dev, staging, prod).
  type        = string
  description = "Environment name."
  default     = "dev"
}

variable "aws_region" {
  # AWS region where VaultBridge infrastructure is deployed.
  type        = string
  description = "AWS region."
  default     = "eu-west-2"
}

variable "vpc_cidr" {
  # RFC1918 CIDR range for the VPC.
  type        = string
  description = "VPC CIDR block."
  default     = "10.10.0.0/16"
}

variable "public_subnet_cidrs" {
  # Two public subnet CIDR blocks (one per AZ).
  type        = list(string)
  description = "Public subnet CIDR blocks (2)."
  default     = ["10.10.1.0/24", "10.10.2.0/24"]
}

variable "private_subnet_cidrs" {
  # Two private subnet CIDR blocks (one per AZ).
  type        = list(string)
  description = "Private subnet CIDR blocks (2)."
  default     = ["10.10.101.0/24", "10.10.102.0/24"]
}

variable "azs" {
  # Two availability zones to distribute subnets across.
  type        = list(string)
  description = "Availability zones (2)."
  default     = ["eu-west-2a", "eu-west-2b"]
}

variable "allowed_ssh_cidr" {
  # CIDR allowed to SSH into the EC2 instance (set this to your public IP /32).
  type        = string
  description = "CIDR block allowed to SSH to EC2."
}

variable "ec2_instance_type" {
  # Instance size for the application server.
  type        = string
  description = "EC2 instance type."
  default     = "t3.micro"
}

variable "ec2_ami_id" {
  # AMI ID for the EC2 instance (region-specific).
  type        = string
  description = "AMI ID for EC2."
}

variable "ec2_key_pair_name" {
  # Name of the EC2 key pair to create/use for SSH access.
  type        = string
  description = "EC2 key pair name."
  default     = "vaultbridge-ayua-key"
}

variable "ec2_public_key" {
  # Public key material (OpenSSH format) for creating the key pair.
  type        = string
  description = "Public key material for EC2 key pair."
  sensitive   = true
}

variable "db_name" {
  # Initial database name created inside PostgreSQL.
  type        = string
  description = "RDS database name."
  default     = "vaultbridge"
}

variable "db_username" {
  # Master username for the PostgreSQL instance.
  type        = string
  description = "RDS master username."
  default     = "vaultbridge_admin"
}

variable "db_password" {
  # Master password for the PostgreSQL instance (store only in terraform.tfvars, never commit).
  type        = string
  description = "RDS master password."
  sensitive   = true
}

variable "db_instance_class" {
  # RDS instance size for PostgreSQL.
  type        = string
  description = "RDS instance class."
  default     = "db.t3.micro"
}

variable "db_allocated_storage" {
  # Storage in GB for the RDS instance.
  type        = number
  description = "RDS allocated storage (GB)."
  default     = 20
}

variable "iam_user_name" {
  # IAM user to create for the company (as requested).
  type        = string
  description = "IAM username to create."
  default     = "Nna-ayua"
}

