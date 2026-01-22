# Regions
primary   = "us-east-1"
secondary = "eu-central-1"

# Your public IP for SSH
my_ip = "87.154.160.239/32"

# VPC CIDR blocks
primary_vpc_cidr   = "10.0.0.0/16"
secondary_vpc_cidr = "192.168.0.0/16"

# Subnet CIDR blocks
publicsubnet_primary_cidr    = "10.0.1.0/24"
privatesubnet_primary_cidr   = "10.0.2.0/24"
publicsubnet_secondary_cidr  = "192.168.2.0/24"
privatesubnet_secondary_cidr = "192.168.3.0/24"

# Availability Zones
primary_vpc_azs   = ["us-east-1a", "us-east-1b"]
secondary_vpc_azs = ["eu-central-1a", "eu-central-1b"]

# EC2 instance type
instance_type = "t2.micro"

# Key pair names
primary_key_name   = "primary_vpc_key"
secondary_key_name = "secondary_vpc_key"
