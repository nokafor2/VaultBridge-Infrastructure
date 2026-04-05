# Making the subnets dynamic
# data "aws_subnets" "default_subnets" {
#     filter {
#         name = "vpc-id"
#         values = [aws_default_vpc.default_vpc.id]
#     }
# }

# Getting the AMI id
data "aws_ami" "aws_linux_latest" {
    most_recent = true
    owners = ["amazon"]
    
    # filter by name looking for values
    filter {
        name   = "name"
        values = ["al2023-ami-*-kernel-6.1-x86_64"]
    }
    filter {
        name   = "architecture"
        values = ["x86_64"]
    }
    filter {
        name   = "virtualization-type"
        values = ["hvm"]
    }
    filter {
        name   = "root-device-type"
        values = ["ebs"]
    }
}

# PostgreSQL 16.x version available in this region (avoids hard-coding minors AWS may drop).
data "aws_rds_engine_version" "postgres16" {
  engine                 = "postgres"
  parameter_group_family = "postgres16"
  version                = "16"
  latest                 = true
}

// Filter the available AWS AMIs with the IDs
# data "aws_ami_ids" "aws_linux_latest_ids" {
#     owners = ["amazon"]
# }