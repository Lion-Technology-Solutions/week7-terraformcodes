resource "aws_instance" "ec2_instance" {
  count                = var.instance_count
  ami                  = var.ubuntu_ami
  instance_type        = var.instance_type
  availability_zone    = "${var.aws_region}a"

  tags = {
    Name = "${var.instance_name}-${count.index + 1}"
  }
}
