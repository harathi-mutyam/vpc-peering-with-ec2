# Declare the data source to get AZs in primary region
data "aws_availability_zones" "primary" {
  provider = aws.primary
  state    = "available"
}
# Declare the data source to get AZs in secondary region

data "aws_availability_zones" "secondary" {
  provider = aws.secondary
  state    = "available"
}

#fetches Latest Ubuntu 24.04 AMI (per primary region)
data "aws_ami" "primary_ami" {
  provider    = aws.primary
  most_recent = true

  owners = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}
#ami for secondary vpc
data "aws_ami" "secondary_ami" {
  provider    = aws.secondary
  most_recent = true

  owners = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}