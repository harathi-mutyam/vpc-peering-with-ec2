variable "primary" {
  type = string
  #default = "us-east-1"

}
variable "secondary" {
  type = string
  #default = "us-west-1"
  #default = "eu-central-1"
}
variable "my_ip" {
  description = "Your IP fror ssh"
  type        = string
  #default     = "87.154.160.239/32"

}

variable "primary_vpc_cidr" {
  description = "CIDR block for primary vpc"
  type        = string
  #default     = "10.0.0.0/16"
}

variable "secondary_vpc_cidr" {
  description = "CIDR block for secondary VPC"
  type        = string
  #default     = "192.168.0.0/16"
}
variable "publicsubnet_primary_cidr" {
  description = "public subnet CIDR block for primary vpc"
  type        = string
  # default     = "10.0.1.0/24"
}
variable "privatesubnet_primary_cidr" {
  description = "public subnet CIDR block for primary vpc"
  type        = string
  #default     = "10.0.2.0/24"
}


variable "publicsubnet_secondary_cidr" {
  description = "private subnet CIDR block for secondary vpc"
  type        = string
  #default     = "192.168.2.0/24"
}



variable "privatesubnet_secondary_cidr" {
  description = "private subnet CIDR block for secondary vpc"
  type        = string
  #default     = "192.168.3.0/24"
}
#subnet availability zones for primary vpc
variable "primary_vpc_azs" {
  description = "subnet availability zones for primary vpc"
  type        = list(string)
  #default     = ["us-east-1a", "us-east-1b"]
}

#subnet availability zones for secondary vpc

variable "secondary_vpc_azs" {
  description = "subnet availability zone for secondary vpc"
  type        = list(string)
  #default     = ["us-west-1a","us-west-1c"]
  #default = ["eu-central-1a", "eu-central-1b"]

}
/*variable "secondary_vpc_az_1" {
  description = "subnet availability zone for secondary vpc"
  type        = string
  default     = "us-west-1c"
}*/

variable "instance_type" {
  description = "EC2 instance Type"
  type        = string
  # default     = "t2.micro"
}
variable "primary_key_name" {
  description = "Name of SSh key pair for primary VPC instance"
  type        = string
  #default     = "primary_vpc_key"
}
variable "secondary_key_name" {
  description = "Name of SSh key pair for secondary VPC instance"
  type        = string
  #default     = "secondary_vpc_key"
}