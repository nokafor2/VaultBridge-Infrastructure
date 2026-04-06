# Security group for the VaultBridge EC2 application server.
resource "aws_security_group" "ec2_app" {
  # Friendly name for the security group.
  name = "${var.project_name}-${var.environment}-ec2-sg"
  # Human-readable description of intent.
  description = "VaultBridge EC2 security group: SSH from trusted CIDR, HTTP from internet, full egress."
  # VPC scope for the security group.
  vpc_id = aws_vpc.vaultbridge.id

  # Inbound rule: allow SSH from the trusted CIDR only.
  ingress {
    # From port 22 for SSH.
    from_port = 22
    # To port 22 for SSH.
    to_port = 22
    # TCP protocol for SSH.
    protocol = "tcp"
    # Source CIDR allowed to SSH (should be your public IP /32).
    cidr_blocks = [var.allowed_ssh_cidr]
    # Rule description visible in AWS console.
    description = "SSH from trusted CIDR"
  }

  # Inbound: HTTP so the Apache page from user_data is reachable in a browser.
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTP from internet (restrict in production if needed)"
  }

  # Outbound rule: allow all egress (common default for app servers).
  egress {
    # All ports.
    from_port = 0
    # All ports.
    to_port = 0
    # All protocols.
    protocol = "-1"
    # Any IPv4 destination.
    cidr_blocks = ["0.0.0.0/0"]
    # Rule description visible in AWS console.
    description = "Allow all outbound traffic"
  }

  tags = {
    # Resource name tag.
    Name = "${var.project_name}-${var.environment}-ec2-sg"
  }
}

# Security group for the VaultBridge PostgreSQL database (RDS).
resource "aws_security_group" "rds_postgres" {
  # Friendly name for the security group.
  name = "${var.project_name}-${var.environment}-rds-sg"
  # Human-readable description of intent.
  description = "VaultBridge RDS security group: allow Postgres only from the EC2 security group."
  # VPC scope for the security group.
  vpc_id = aws_vpc.vaultbridge.id

  # Inbound rule: allow PostgreSQL from EC2 only (least privilege).
  ingress {
    # PostgreSQL port.
    from_port = 5432
    # PostgreSQL port.
    to_port = 5432
    # TCP protocol for PostgreSQL.
    protocol = "tcp"
    # Source is the EC2 security group (not a CIDR).
    security_groups = [aws_security_group.ec2_app.id]
    # Rule description visible in AWS console.
    description = "PostgreSQL from EC2 app server only"
  }

  # Outbound rule: allow all egress (RDS may need this for AWS-managed operations).
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-rds-sg"
  }
}

# IAM user for VaultBridge (requested username: ayua).
resource "aws_iam_user" "ayua" {
  # IAM username.
  name = var.iam_user_name
  # Path used for grouping IAM identities.
  path = "/"
  # Tags for ownership and audit.
  tags = {
    Name    = var.iam_user_name
    Purpose = "vaultbridge-intern-user"
  }
}

