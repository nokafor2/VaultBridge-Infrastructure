# Key pair used to SSH into the VaultBridge EC2 instance.
resource "aws_key_pair" "ayua" {
  # Name of the key pair in AWS.
  key_name = var.ec2_key_pair_name

  # Public half from tls_private_key (no var.ec2_public_key needed).
  public_key = tls_private_key.rsa-ayua-key.public_key_openssh

  tags = {
    # Resource name tag.
    Name = "${var.project_name}-${var.environment}-keypair"
    # Owner reference.
    Owner = var.iam_user_name
  }
}

resource "tls_private_key" "rsa-ayua-key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Store the private key in a file
resource "local_file" "private_key" {
  content = tls_private_key.rsa-ayua-key.private_key_pem
  filename = "ayua-key.pem"
}

# EC2 instance acting as the VaultBridge application server.
resource "aws_instance" "app" {
  # AMI used for the instance (region-specific).
  # ami = var.ec2_ami_id
  ami = data.aws_ami.aws_linux_latest.id

  # Instance type per project scope (t3.micro).
  instance_type = var.ec2_instance_type

  # Place the instance in a public subnet for internet reachability (paired with EIP).
  subnet_id = aws_subnet.public_a.id

  # Attach the security group enforcing least-privilege ingress/egress.
  vpc_security_group_ids = [aws_security_group.ec2_app.id]

  # Attach the created key pair so SSH works.
  key_name = aws_key_pair.ayua.key_name

  # Basic instance metadata settings for security.
  metadata_options {
    # Require IMDSv2 tokens (recommended).
    http_tokens = "required"
    # Enable metadata endpoint.
    http_endpoint = "enabled"
  }

  # Install and start httpd on first boot (no SSH provisioner; avoids null provider and lock-file drift).
  user_data = <<-EOF
    #!/bin/bash
    set -eux
    yum update -y
    yum install -y postgresql15
    dnf install -y httpd
    systemctl enable --now httpd
    META="http://169.254.169.254/latest"
    TOKEN=$(curl -fsS -X PUT "$META/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
    PUB_DNS=$(curl -fsS -H "X-aws-ec2-metadata-token: $TOKEN" "$META/meta-data/public-hostname")
    echo "Welcome to VaultBridge server - Virtual Server is at $PUB_DNS" > /var/www/html/index.html
  EOF

  tags = {
    # Friendly name for the instance.
    Name = "${var.project_name}-${var.environment}-app-ec2"

    # Tier label.
    Tier = "compute"
  }
}

# Elastic IP for a stable public IPv4 address for the app server.
resource "aws_eip" "app" {
  # Allocate the EIP for use in the VPC.
  domain = "vpc"

  tags = {
    # Friendly name for the EIP.
    Name = "${var.project_name}-${var.environment}-app-eip"
  }
}

# Associates the Elastic IP to the VaultBridge app EC2 instance.
resource "aws_eip_association" "app" {
  # Instance to associate the EIP with.
  instance_id = aws_instance.app.id

  # Allocation ID of the EIP to attach.
  allocation_id = aws_eip.app.id
}

