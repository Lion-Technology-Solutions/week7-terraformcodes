variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ca-central-1"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "MTN-CMR-DLA"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC (supports 216 devices)"
  type        = string
  default     = "10.0.0.0/24"
}

variable "public_subnet_cidr" {
  description = "CIDR block for public subnet"
  type        = string
  default     = "10.0.0.0/25"
}

variable "private_subnet_cidr" {
  description = "CIDR block for private subnet"
  type        = string
  default     = "10.0.0.128/25"
}

variable "public_subnet_az" {
  description = "Availability Zone for public subnet"
  type        = string
  default     = "ca-central-1a"
}

variable "private_subnet_az" {
  description = "Availability Zone for private subnet"
  type        = string
  default     = "ca-central-1b"
}

variable "key_pair_name" {
  description = "Keypair name for SSH access"
  type        = string
  default     = "march22"
}

variable "ami_id" {
  description = "AMI ID for EC2 instances"
  type        = string
  default     = "ami-0559468e9990e58d5"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "public_instance_count" {
  description = "Number of instances in public subnet"
  type        = number
  default     = 10
}

variable "private_instance_count" {
  description = "Number of instances in private subnet"
  type        = number
  default     = 5
}

variable "bastion_instance_type" {
  description = "Instance type for bastion host"
  type        = string
  default     = "t2.micro"
}

variable "enable_bastion" {
  description = "Enable bastion host"
  type        = bool
  default     = true
}

variable "ssh_port" {
  description = "SSH port for bastion"
  type        = number
  default     = 22
}
