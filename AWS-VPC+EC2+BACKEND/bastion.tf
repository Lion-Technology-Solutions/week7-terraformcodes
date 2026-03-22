# Bastion Host Network Interface
resource "aws_network_interface" "bastion" {
  count           = var.enable_bastion ? 1 : 0
  subnet_id       = aws_subnet.public.id
  security_groups = [aws_security_group.bastion.id]

  tags = {
    Name = "${var.project_name}-bastion-eni"
  }
}

# Bastion Host Instance
resource "aws_instance" "bastion" {
  count                = var.enable_bastion ? 1 : 0
  ami                  = var.ami_id
  instance_type        = var.bastion_instance_type
  key_name             = var.key_pair_name
#   network_interface {
#     network_interface_id = aws_network_interface.bastion[0].id
#     device_index         = 0
#   }

  # User data script to install basic tools
  user_data = base64encode(<<-EOF
    #!/bin/bash
    set -e
    yum update -y
    yum install -y openssh-clients openssh-server
    systemctl enable sshd
    systemctl start sshd
    echo "Bastion host ready for use"
  EOF
  )

  tags = {
    Name = "${var.project_name}-bastion-host"
  }

  depends_on = [aws_internet_gateway.main]
}

# Output Bastion Public IP
output "bastion_public_ip" {
  description = "Public IP of bastion host"
  value       = var.enable_bastion ? aws_instance.bastion[0].public_ip : null
}

output "bastion_instance_id" {
  description = "Instance ID of bastion host"
  value       = var.enable_bastion ? aws_instance.bastion[0].id : null
}
