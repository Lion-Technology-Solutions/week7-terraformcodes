# AWS VPC + EC2 Infrastructure with Terraform
# This configuration deploys:
# - 1 VPC with CIDR block for 216 devices
# - 1 Public Subnet
# - 1 Private Subnet
# - Internet Gateway for public subnet
# - NAT Gateway for private subnet
# - Bastion Host for SSH access
# - 10 EC2 instances in public subnet
# - 5 EC2 instances in private subnet

# Local variables for consistent naming and tagging
locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    CreatedBy   = "Terraform"
  }
}
