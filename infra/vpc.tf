data "aws_region" "current" {
  # Detect the current region for naming and future-proofing.
}

# VPC providing the network boundary for VaultBridge.
resource "aws_vpc" "vaultbridge" {
  # CIDR range for the VPC.
  cidr_block = var.vpc_cidr

  # Enable DNS resolution (required for many AWS services).
  enable_dns_support = true
  # Enable DNS hostnames (useful for instances and VPC endpoints).
  enable_dns_hostnames = true

  # Resource tags and naming.
  tags = {
    # Friendly name for the VPC.
    Name = "${var.project_name}-${var.environment}-vpc"
  }
}

# Internet Gateway provides internet connectivity to public subnets.
resource "aws_internet_gateway" "vaultbridge" {
  # Attach the IGW to the VPC.
  vpc_id = aws_vpc.vaultbridge.id

  tags = {
    # Friendly name for the IGW.
    Name = "${var.project_name}-${var.environment}-igw"
  }
}

# Public subnet in AZ 1 for internet-facing resources (e.g., EC2 with EIP).
resource "aws_subnet" "public_a" {
  # VPC this subnet belongs to.
  vpc_id = aws_vpc.vaultbridge.id
  # CIDR block for the subnet.
  cidr_block = var.public_subnet_cidrs[0]
  # Availability zone placement.
  availability_zone = var.azs[0]

  # Auto-assign public IPs for instances launched here.
  map_public_ip_on_launch = true

  tags = {
    # Friendly name for the subnet.
    Name = "${var.project_name}-${var.environment}-public-${var.azs[0]}"
    # Tier label used for clarity.
    Tier = "public"
  }
}

# Public subnet in AZ 2 for high availability.
resource "aws_subnet" "public_b" {
  vpc_id                  = aws_vpc.vaultbridge.id
  cidr_block              = var.public_subnet_cidrs[1]
  availability_zone       = var.azs[1]
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-${var.environment}-public-${var.azs[1]}"
    Tier = "public"
  }
}

# Private subnet in AZ 1 for internal-only resources (e.g., RDS).
resource "aws_subnet" "private_a" {
  # VPC this subnet belongs to.
  vpc_id = aws_vpc.vaultbridge.id
  # CIDR block for the subnet.
  cidr_block = var.private_subnet_cidrs[0]
  # Availability zone placement.
  availability_zone = var.azs[0]

  # Do not auto-assign public IPs in private tier.
  map_public_ip_on_launch = false

  tags = {
    # Friendly name for the subnet.
    Name = "${var.project_name}-${var.environment}-private-${var.azs[0]}"
    # Tier label used for clarity.
    Tier = "private"
  }
}

# Private subnet in AZ 2 for high availability.
resource "aws_subnet" "private_b" {
  vpc_id                  = aws_vpc.vaultbridge.id
  cidr_block              = var.private_subnet_cidrs[1]
  availability_zone       = var.azs[1]
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.project_name}-${var.environment}-private-${var.azs[1]}"
    Tier = "private"
  }
}

# Route table for public subnets: routes 0.0.0.0/0 to the Internet Gateway.
resource "aws_route_table" "public" {
  # VPC route table belongs to.
  vpc_id = aws_vpc.vaultbridge.id

  # Default route to the internet.
  route {
    # Any IPv4 destination.
    cidr_block = "0.0.0.0/0"
    # Target the Internet Gateway.
    gateway_id = aws_internet_gateway.vaultbridge.id
  }

  tags = {
    # Friendly name for the route table.
    Name = "${var.project_name}-${var.environment}-public-rt"
  }
}

# Associate public subnet AZ1 with public route table.
resource "aws_route_table_association" "public_a" {
  # Subnet to associate.
  subnet_id = aws_subnet.public_a.id
  # Route table to associate with.
  route_table_id = aws_route_table.public.id
}

# Associate public subnet AZ2 with public route table.
resource "aws_route_table_association" "public_b" {
  subnet_id      = aws_subnet.public_b.id
  route_table_id = aws_route_table.public.id
}

# Route table for private subnets: intentionally no internet route (no NAT in scope).
resource "aws_route_table" "private" {
  # VPC route table belongs to.
  vpc_id = aws_vpc.vaultbridge.id

  tags = {
    # Friendly name for the route table.
    Name = "${var.project_name}-${var.environment}-private-rt"
  }
}

# Associate private subnet AZ1 with private route table.
resource "aws_route_table_association" "private_a" {
  subnet_id      = aws_subnet.private_a.id
  route_table_id = aws_route_table.private.id
}

# Associate private subnet AZ2 with private route table.
resource "aws_route_table_association" "private_b" {
  subnet_id      = aws_subnet.private_b.id
  route_table_id = aws_route_table.private.id
}

