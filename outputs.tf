output "primary_vpc_id" {
  value = aws_vpc.primary_vpc.id

}
output "secondary_vpc_id" {
  value = aws_vpc.secondary_vpc.id

}
output "vpc_peering_id" {
  value = aws_vpc_peering_connection.primary_to_secondary_peering.id


}
#The output block is mainly used to display important values (like IDs or IPs) after Terraform creates resources.
#Outputs from one module can be used as inputs to another module.
#You can fetch outputs anytime