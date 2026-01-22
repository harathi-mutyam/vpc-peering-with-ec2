resource "aws_key_pair" "primary_vpckey" {
  provider   = aws.primary
  key_name   = "primary_vpc_key"
  public_key = file("primary_vpc_key.pub")
}
resource "aws_key_pair" "secondary_vpckey" {
  provider   = aws.secondary
  key_name   = "secondary_vpc_key"
  public_key = file("secondary_vpc_key.pub")
}

#in git bash terminal generate keys using ssh-keygen press enter provide name enter enter keypair will created in project folder