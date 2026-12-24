terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
    }
  }
}

resource "random_string" "sg_suffix" {
  length  = 4
  special = false
  upper   = false
}

resource "aws_security_group" "ec2_instance_sg" {
  name        = "ec2-instance-sg-${random_string.sg_suffix.result}"
  description = "Allow SSH and HTTP access"
  vpc_id      = var.vpc_id

  tags = {
    Name = "ec2-instance-sg-${random_string.sg_suffix.result}"
  }
}

resource "aws_vpc_security_group_egress_rule" "this" { 
  security_group_id = aws_security_group.ec2_instance_sg.id
  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"
}

resource "aws_vpc_security_group_ingress_rule" "this" {
  for_each = var.sg_ingress_rules

  security_group_id = aws_security_group.ec2_instance_sg.id
  cidr_ipv4   = lookup(each.value, "cidr_ipv4", null)
  from_port   = each.value.from_port
  ip_protocol = each.value.ip_protocol
  to_port     = each.value.to_port
  referenced_security_group_id = lookup(each.value, "referenced_security_group_id", null)
}

resource "aws_instance" "this" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [aws_security_group.ec2_instance_sg.id]
  key_name                    = var.key_name
  associate_public_ip_address = var.associate_public_ip_address
  iam_instance_profile        = var.iam_instance_profile
  user_data                   = var.user_data

  root_block_device {
    volume_size = var.root_volume_size
    volume_type = var.root_volume_type
    delete_on_termination = true
  }

  tags = {
    Name = var.instance_name
  }
  
}

resource "aws_eip" "lb" {
  count =  var.create_eip ? 1 : 0

  instance = aws_instance.this.id
  domain   = "vpc"
}
