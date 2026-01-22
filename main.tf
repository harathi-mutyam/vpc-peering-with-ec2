resource "aws_vpc" "primary_vpc" {
  provider             = aws.primary
  cidr_block           = var.primary_vpc_cidr #"10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {

    Name = "primary_vpc"
  }
}

resource "aws_internet_gateway" "igw_primaryvpc" {
  provider = aws.primary
  vpc_id   = aws_vpc.primary_vpc.id
  tags = {
    Name = "IGW-Primary_VPC"
  }
}

resource "aws_subnet" "public_subnet_primary" {
  provider          = aws.primary
  vpc_id            = aws_vpc.primary_vpc.id
  cidr_block        = var.publicsubnet_primary_cidr #"10.0.1.0/24"
  availability_zone = var.primary_vpc_azs[0]

  #availability_zone       = data.aws_availability_zones.primary.names[0]

  map_public_ip_on_launch = true

  tags = {
    Name = "Public subnet primary vpc"
  }

}


resource "aws_subnet" "private_subnet_primary" {
  provider          = aws.primary
  vpc_id            = aws_vpc.primary_vpc.id
  cidr_block        = var.privatesubnet_primary_cidr
  availability_zone = var.primary_vpc_azs[1]
  #data.aws_availability_zones.primary.names[1] 
  tags = {
    Name = "private subnet primary vpc"
  }

}

#create route table for primary vpc

resource "aws_route_table" "public_rt_primary" {
  provider = aws.primary
  vpc_id   = aws_vpc.primary_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw_primaryvpc.id
  }
  tags = {
    Name = "primary-vpc--public_rt"
  }
}
#create route table association for primary vpc
resource "aws_route_table_association" "associate-public-rt-primary" {
  provider       = aws.primary
  subnet_id      = aws_subnet.public_subnet_primary.id
  route_table_id = aws_route_table.public_rt_primary.id
}


resource "aws_route_table" "private_rt_primary" {
  provider = aws.primary
  vpc_id   = aws_vpc.primary_vpc.id

  tags = {
    Name = "primary-vpc--private_rt"
  }
}

resource "aws_route_table_association" "associate-private-rt-primary" {
  provider       = aws.primary
  subnet_id      = aws_subnet.private_subnet_primary.id
  route_table_id = aws_route_table.private_rt_primary.id
}

#secondary vpc

resource "aws_vpc" "secondary_vpc" {
  provider             = aws.secondary
  cidr_block           = var.secondary_vpc_cidr #"192.168.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {

    Name = "secondary-vpc"
  }
}

#resource for internetgateway secondary vpc
resource "aws_internet_gateway" "igw_secondaryvpc" {
  provider = aws.secondary
  vpc_id   = aws_vpc.secondary_vpc.id
  tags = {
    Name = "IGW-Secondary_VPC"
  }
}




resource "aws_subnet" "public_subnet_secondary" {
  provider = aws.secondary
  vpc_id   = aws_vpc.secondary_vpc.id

  cidr_block              = var.publicsubnet_secondary_cidr
  map_public_ip_on_launch = true
  availability_zone       = var.secondary_vpc_azs[0]
  #availability_zone = data.aws_availability_zones.secondary.names[0]

  tags = {
    Name = "public subnet secondary vpc"
  }
}
#create route table for primary vpc

resource "aws_route_table" "public_rt_secondary" {
  provider = aws.secondary
  vpc_id   = aws_vpc.secondary_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw_secondaryvpc.id
  }
  tags = {
    Name = "secondary-vpc--public_rt"
  }
}

#create route table association for secondary vpc

resource "aws_route_table_association" "associate-public-rt-secondary" {
  provider       = aws.secondary
  subnet_id      = aws_subnet.public_subnet_secondary.id
  route_table_id = aws_route_table.public_rt_secondary.id
}




#resource block for internetgateway secondary vpc

resource "aws_subnet" "private_subnet_secondary" {
  provider = aws.secondary
  vpc_id   = aws_vpc.secondary_vpc.id

  cidr_block = var.privatesubnet_secondary_cidr

  availability_zone = var.secondary_vpc_azs[1] #data.aws_availability_zones.secondary.names[1]

  tags = {
    Name = "private subnet prisecondarymary vpc"
  }
}
resource "aws_route_table" "private_rt_secondary" {
  provider = aws.secondary

  vpc_id = aws_vpc.secondary_vpc.id
  tags = {
    Name = "secondary-vpc--private_rt"
  }

}

resource "aws_route_table_association" "associate-private-rt-secondary" {
  provider       = aws.secondary
  subnet_id      = aws_subnet.private_subnet_secondary.id
  route_table_id = aws_route_table.private_rt_secondary.id
}



#VPC Peering Connection

resource "aws_vpc_peering_connection" "primary_to_secondary_peering" {
  provider    = aws.primary
  vpc_id      = aws_vpc.primary_vpc.id
  peer_vpc_id = aws_vpc.secondary_vpc.id
  peer_region = var.secondary
  auto_accept = false
  tags = {
    Name = "Primary-vpc-Secondary-vpc-peering"
  }

}

#Accept Peering in Secondary VPC

resource "aws_vpc_peering_connection_accepter" "secondary_vpc_accepter" {
  provider                  = aws.secondary
  vpc_peering_connection_id = aws_vpc_peering_connection.primary_to_secondary_peering.id

  auto_accept = true
  tags = {
    Name = "Secondary-VPC-Primary-VPC-Peering-Accept"
  }
}

#Update public Route Tables for Peering

resource "aws_route" "PrimaryVPC_to_SecondaryVPC" {
  provider = aws.primary
  #route_table_id            = aws_route_table.private_rt_primary.id
  route_table_id            = aws_route_table.public_rt_primary.id
  destination_cidr_block    = var.secondary_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.primary_to_secondary_peering.id
  depends_on                = [aws_vpc_peering_connection_accepter.secondary_vpc_accepter]
}

resource "aws_route" "secondaryVPC_to_PrimaryVPC" {
  provider = aws.secondary
  #route_table_id            = aws_route_table.private_rt_secondary.id
  route_table_id            = aws_route_table.public_rt_secondary.id
  destination_cidr_block    = var.primary_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.primary_to_secondary_peering.id
  depends_on                = [aws_vpc_peering_connection_accepter.secondary_vpc_accepter]
  #Terraform should wait until the VPC peering is accepted before creating this resource.
}

/*#Update Private Route Tables for Peering
resource "aws_route" "PrimaryVPC_to_SecondaryVPC" {
  provider                  = aws.primary
  route_table_id            = aws_route_table.private_rt_primary.id
  destination_cidr_block    = var.secondary_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.primary_to_secondary_peering.id
}

resource "aws_route" "secondaryVPC_to_PrimaryVPC" {
  provider                  = aws.secondary
  route_table_id            = aws_route_table.private_rt_secondary.id
  destination_cidr_block    = var.primary_vpc_cidr  
  vpc_peering_connection_id = aws_vpc_peering_connection.primary_to_secondary_peering.id
}*/

#security group for primary VPC EC2 instance
resource "aws_security_group" "primary_sg" {
  provider    = aws.primary
  name        = "primary-vpc-sg"
  description = "security group for primary vpc ec2 instance"
  vpc_id      = aws_vpc.primary_vpc.id
  ingress {
    description = "ssh from anywhere" #"ssh from my IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description = "HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description = "ICMP from secondary VPC"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = [var.secondary_vpc_cidr]

  }
  ingress {
    description = "All traffic from Secondary VPC"
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    cidr_blocks = [var.secondary_vpc_cidr]

  }
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "Primary-VPC-SG"
    # Environment = "Demo"
  }

}

#security group for secondary VPC EC2 instance

resource "aws_security_group" "secondary_sg" {
  provider    = aws.secondary
  name        = "secondary-vpc-sg"
  description = "security group for secondary vpc ec2 instance"
  vpc_id      = aws_vpc.secondary_vpc.id
  ingress {
    description = "ssh from anywhere" #"ssh from my IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description = "HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description = "ICMP from primary VPC"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = [var.primary_vpc_cidr]

  }
  ingress {
    description = "All traffic from primary VPC"
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    cidr_blocks = [var.primary_vpc_cidr]

  }
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "Secondary-VPC-SG"
    # Environment = "Demo"
  }

}

#EC2 Instance for Primary_VPC
resource "aws_instance" "primary_instance" {
  provider               = aws.primary
  ami                    = data.aws_ami.primary_ami.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public_subnet_primary.id
  vpc_security_group_ids = [aws_security_group.primary_sg.id]
  key_name               = aws_key_pair.primary_vpckey.key_name #var.primary_key_name
  user_data              = local.primary_user_data
  tags = {
    Name = "Primary-VPC-Ec2"
    #Region = var.primary
    #Environment = "Demo"
  }
  depends_on = [aws_vpc_peering_connection_accepter.secondary_vpc_accepter, aws_key_pair.primary_vpckey]
}
#EC2 Instance for Secondary_VPC
resource "aws_instance" "secondary_instance" {
  provider               = aws.secondary
  ami                    = data.aws_ami.secondary_ami.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public_subnet_secondary.id
  vpc_security_group_ids = [aws_security_group.secondary_sg.id]
  key_name               = aws_key_pair.secondary_vpckey.key_name #var.secondary_key_name
  user_data              = local.secondary_user_data
  tags = {
    Name = "Secondary-VPC-Ec2"
    #Region = var.primary
    #Environment = "Demo"
  }
  depends_on = [aws_vpc_peering_connection_accepter.secondary_vpc_accepter, aws_key_pair.secondary_vpckey]
}
