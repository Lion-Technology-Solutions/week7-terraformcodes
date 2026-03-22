# VPC Outputs
output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "vpc_cidr_block" {
  description = "VPC CIDR block"
  value       = aws_vpc.main.cidr_block
}

# Public Subnet Outputs
output "public_subnet_id" {
  description = "Public subnet ID"
  value       = aws_subnet.public.id
}

output "public_subnet_cidr" {
  description = "Public subnet CIDR block"
  value       = aws_subnet.public.cidr_block
}

# Private Subnet Outputs
output "private_subnet_id" {
  description = "Private subnet ID"
  value       = aws_subnet.private.id
}

output "private_subnet_cidr" {
  description = "Private subnet CIDR block"
  value       = aws_subnet.private.cidr_block
}

# IGW Outputs
output "internet_gateway_id" {
  description = "Internet Gateway ID"
  value       = aws_internet_gateway.main.id
}

# NAT Gateway Outputs
output "nat_gateway_id" {
  description = "NAT Gateway ID"
  value       = aws_nat_gateway.main.id
}

output "nat_gateway_eip" {
  description = "NAT Gateway Elastic IP"
  value       = aws_eip.nat.public_ip
}

# Security Groups Outputs
output "bastion_security_group_id" {
  description = "Bastion security group ID"
  value       = aws_security_group.bastion.id
}

output "public_instances_security_group_id" {
  description = "Public instances security group ID"
  value       = aws_security_group.public_instances.id
}

output "private_instances_security_group_id" {
  description = "Private instances security group ID"
  value       = aws_security_group.private_instances.id
}

# Summary Outputs
output "infrastructure_summary" {
  description = "Infrastructure summary"
  value = {
    region              = var.aws_region
    vpc_cidr            = aws_vpc.main.cidr_block
    public_subnet_cidr  = aws_subnet.public.cidr_block
    private_subnet_cidr = aws_subnet.private.cidr_block
    bastion_host_ip    = var.enable_bastion ? aws_instance.bastion[0].public_ip : null
    public_instances   = length(aws_instance.public)
    private_instances  = length(aws_instance.private)
    key_pair_name      = var.key_pair_name
    ami_id             = var.ami_id
  }
}
