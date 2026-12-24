# EC2 Instance
data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["099720109477"] # Canonical
}

data "aws_ami" "windows" {
  most_recent = true

  filter {
    name   = "name"
    values = ["Windows_Server-2025-English-Full-Base-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["801119661308"]
}

module "ubuntu-ec2" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "6.1.5"
  providers = {
    aws = aws.use1
  }

  ami                            = "ami-04b4f1a9cf54c11d0"
  name                           = "ubuntu-ec2"
  instance_type                  = "t2.2xlarge"
  subnet_id                      = element(module.dev-network.public_subnets, 1)
  associate_public_ip_address    = true
  create_eip                     = false
  create_security_group          = false
  disable_api_termination        = false
  iam_instance_profile           = data.aws_iam_role.ecsInstanceRole.name
  metadata_options               = {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    instance_metadata_tags      = "disabled"
    http_put_response_hop_limit = 2
  }
  root_block_device              = {
    delete_on_termination = true
    encrypted             = false
    size = 100
    type = "gp3"
  } 
  vpc_security_group_ids = [module.chymdy-webflow-sg.security_group_id]
}

module "windows-test-sg" {
  source = "../../modules/sg"
  providers = {
    aws = aws.use1
  }

  name = "windows-test"
  vpc_id = module.dev-network.vpc_id
  description = "windows-test allow public"

  sg_ingress_rules = {
    all = {
      ip_protocol = "-1"
      cidr_ipv4   = "0.0.0.0/0"
    }
  }
  
}

module "windows-test" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "6.1.5"
  providers = {
    aws = aws.use1
  }

  ami                            = "ami-0324a83b82023f0b3"
  name                           = "windows-test"
  instance_type                  = "t2.medium"
  subnet_id                      = element(module.dev-network.public_subnets, 1)
  associate_public_ip_address    = true
  create_eip                     = false
  create_security_group          = false
  disable_api_termination        = false
  metadata_options               = {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    instance_metadata_tags      = "disabled"
    http_put_response_hop_limit = 2
  }
  root_block_device              = {
    delete_on_termination = true
    encrypted             = false
    size = 60
    type = "gp2"
  } 
  vpc_security_group_ids = [module.windows-test-sg.security_group_id]
}
