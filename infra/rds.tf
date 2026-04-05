# DB subnet group defining which private subnets RDS may use.
resource "aws_db_subnet_group" "vaultbridge" {
  # Name of the DB subnet group.
  name = "${var.project_name}-${var.environment}-db-subnet-group"
  # Description of the subnet group purpose.
  description = "VaultBridge RDS subnet group in private subnets"
  # List of subnet IDs used by the DB (private tier).
  subnet_ids = [aws_subnet.private_a.id, aws_subnet.private_b.id]

  tags = {
    # Friendly name tag.
    Name = "${var.project_name}-${var.environment}-db-subnet-group"
  }
}

# Parameter group for PostgreSQL (kept default-like, but explicit for extension later).
resource "aws_db_parameter_group" "vaultbridge_postgres" {
  # Name of the parameter group.
  name = "${var.project_name}-${var.environment}-postgres-params"
  # DB engine family (must match chosen engine major version).
  family = "postgres16"
  # Description of intent.
  description = "VaultBridge PostgreSQL parameter group"

  tags = {
    Name = "${var.project_name}-${var.environment}-postgres-params"
  }
}

# RDS PostgreSQL instance for VaultBridge data tier.
resource "aws_db_instance" "vaultbridge" {
  # Unique identifier for the DB instance.
  identifier = "${var.project_name}-${var.environment}-postgres"

  # Database engine selection (version from data source: latest available 16.x in region).
  engine         = data.aws_rds_engine_version.postgres16.engine
  engine_version = data.aws_rds_engine_version.postgres16.version

  # Instance size per project scope (db.t3.micro).
  instance_class = var.db_instance_class

  # Database name to create.
  db_name = var.db_name
  # Master username.
  username = var.db_username
  # Master password (sensitive; keep only in terraform.tfvars and never commit).
  password = var.db_password

  # Storage allocation in GB.
  allocated_storage = var.db_allocated_storage
  # Storage type (gp3 is modern default).
  storage_type = "gp3"

  # Network placement: private subnets only.
  db_subnet_group_name = aws_db_subnet_group.vaultbridge.name
  # Security group restricting access to EC2 only.
  vpc_security_group_ids = [aws_security_group.rds_postgres.id]
  # Ensure the DB is not publicly reachable.
  publicly_accessible = false

  # Parameter group attached to the instance.
  parameter_group_name = aws_db_parameter_group.vaultbridge_postgres.name

  # Backup retention (minimal for training; increase for production).
  backup_retention_period = 7
  # Preferred backup window to reduce disruption.
  backup_window = "03:00-04:00"

  # Prefer minor version upgrades automatically for security patches.
  auto_minor_version_upgrade = true

  # Create a final snapshot on destroy in real environments; set false for labs to avoid orphaned snapshots.
  skip_final_snapshot = true

  # Apply changes during the next maintenance window for stability.
  apply_immediately = false

  tags = {
    Name = "${var.project_name}-${var.environment}-postgres"
    Tier = "database"
  }
}

