# Data source for latest Amazon Linux 2 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Bastion Host in Public Subnet
resource "aws_instance" "bastion" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.bastion_instance_type
  subnet_id              = var.public_subnet_id
  vpc_security_group_ids = [var.security_group_id]

  associate_public_ip_address = true

  user_data_base64 = base64encode(templatefile("${path.module}/userdata.sh", {
    environment = var.environment
  }))

  tags = merge(
    var.common_tags,
    {
      Name = "${var.environment}-bastion-host"
      Role = "Bastion"
    }
  )

  lifecycle {
    ignore_changes = [ami]
  }

  depends_on = [var.internet_gateway_id]
}

# Instances in Private Subnets
resource "aws_instance" "private" {
  count              = length(var.private_subnet_ids)
  ami                = data.aws_ami.amazon_linux.id
  instance_type      = var.private_instance_type
  subnet_id          = var.private_subnet_ids[count.index]
  vpc_security_group_ids = [var.security_group_id]

  user_data_base64 = base64encode(templatefile("${path.module}/userdata.sh", {
    environment = var.environment
  }))

  tags = merge(
    var.common_tags,
    {
      Name = "${var.environment}-private-instance-${count.index + 1}"
      Role = "Application"
    }
  )

  lifecycle {
    ignore_changes = [ami]
  }

  depends_on = [var.security_group_id]
}
