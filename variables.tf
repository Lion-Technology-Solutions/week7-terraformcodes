variable "aws_region" {
  type        = string
  description = "AWS region"
  default     = "us-east-1"
}

variable "instance_count" {
  type        = number
  description = "Number of EC2 instances to create"
  default     = 10
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type"
  default     = "t2.micro"
}

variable "ubuntu_ami" {
  type        = string
  description = "Ubuntu AMI ID for us-east-1 region"
  default     = "ami-0ec10929233384c7f" # Ubuntu 20.04 LTS in us-east-1/update your ami
}

variable "instance_name" {
  type        = string
  description = "Base name for EC2 instances"
  default     = "mtn-cmr-dla-dev-ec2"
}
