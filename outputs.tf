output "instance_ids" {
  value       = aws_instance.ec2_instance[*].id
  description = "List of EC2 instance IDs"
}

output "instance_public_ips" {
  value       = aws_instance.ec2_instance[*].public_ip
  description = "List of public IP addresses of EC2 instances"
}

output "instance_private_ips" {
  value       = aws_instance.ec2_instance[*].private_ip
  description = "List of private IP addresses of EC2 instances"
}

output "instance_details" {
  value = {
    ids          = aws_instance.ec2_instance[*].id
    public_ips   = aws_instance.ec2_instance[*].public_ip
    private_ips  = aws_instance.ec2_instance[*].private_ip
    instance_type = var.instance_type
    region       = var.aws_region
    count        = var.instance_count
  }
  description = "Complete details of all EC2 instances"
}
