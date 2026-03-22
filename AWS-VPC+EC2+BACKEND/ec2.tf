# Public Subnet EC2 Instances
resource "aws_instance" "public" {
  count                = var.public_instance_count
  ami                  = var.ami_id
  instance_type        = var.instance_type
  key_name             = var.key_pair_name
  subnet_id            = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.public_instances.id]

  # Assign public IP address
  associate_public_ip_address = true

  # User data script
  user_data = base64encode(<<-EOF
    #!/bin/bash
    set -e
    yum update -y
    yum install -y openssh-clients openssh-server httpd
    systemctl enable sshd
    systemctl start sshd
    systemctl enable httpd
    systemctl start httpd
    echo "<h1>Public Instance $(hostname -f)</h1>" > /var/www/html/index.html
  EOF
  )

  tags = {
    Name = "${var.project_name}-public-instance-${count.index + 1}"
  }

  depends_on = [aws_internet_gateway.main]
}

# Private Subnet EC2 Instances
resource "aws_instance" "private" {
  count                = var.private_instance_count
  ami                  = var.ami_id
  instance_type        = var.instance_type
  key_name             = var.key_pair_name
  subnet_id            = aws_subnet.private.id
  vpc_security_group_ids = [aws_security_group.private_instances.id]

  # User data script
  user_data = base64encode(<<-EOF
    #!/bin/bash
    set -e
    yum update -y
    yum install -y openssh-clients openssh-server
    systemctl enable sshd
    systemctl start sshd
    echo "Private instance ready"
  EOF
  )

  tags = {
    Name = "${var.project_name}-private-instance-${count.index + 1}"
  }

  depends_on = [aws_nat_gateway.main]
}

# Outputs for Public Instances
output "public_instance_ids" {
  description = "Instance IDs of public instances"
  value       = aws_instance.public[*].id
}

output "public_instance_private_ips" {
  description = "Private IPs of public instances"
  value       = aws_instance.public[*].private_ip
}

output "public_instance_public_ips" {
  description = "Public IPs of public instances"
  value       = aws_instance.public[*].public_ip
}

# Outputs for Private Instances
output "private_instance_ids" {
  description = "Instance IDs of private instances"
  value       = aws_instance.private[*].id
}

output "private_instance_private_ips" {
  description = "Private IPs of private instances"
  value       = aws_instance.private[*].private_ip
}
