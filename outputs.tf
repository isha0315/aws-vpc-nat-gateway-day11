output "vpc_id" {
  description = "ID of the custom VPC"
  value       = aws_vpc.my_vpc.id
}

output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = aws_subnet.public.id
}

output "private_subnet_id" {
  description = "ID of the private subnet"
  value       = aws_subnet.private.id
}

output "nat_gateway_id" {
  description = "ID of the NAT Gateway"
  value       = aws_nat_gateway.nat.id
}

output "private_ec2_id" {
  description = "ID of the private EC2 instance"
  value       = aws_instance.private_ec2.id
}

output "private_ec2_private_ip" {
  description = "Private IP address of the EC2 instance"
  value       = aws_instance.private_ec2.private_ip
}
