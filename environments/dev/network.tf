# Provision networking resources
# module "network" {
#   source = "../../modules/network"
#   vpc_cidr           = "10.0.0.0/16"
#   public_subnets     = ["10.0.1.0/24", "10.0.2.0/24"]
#   private_subnets    = ["10.0.11.0/24", "10.0.12.0/24"]
#   availability_zones = ["us-west-1a", "us-west-1c"]
# }


module "dev-network" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.5.0"
  providers = {
    aws = aws.use1
  }

  azs                     = ["us-east-1a", "us-east-1b"]
  cidr                    = "10.0.0.0/16"
  enable_nat_gateway      = true
  name                    = "chymdy-dev"
  map_public_ip_on_launch = true
  vpc_tags = {
    Name = "chymdy-dev-vpc"
  }
  igw_tags = {
    Name = "chymdy-dev-igw"
  }

  one_nat_gateway_per_az = true
  private_subnet_names   = ["chymdy-dev-subnet-private1-us-east-1a", "chymdy-dev-subnet-private2-us-east-1b"]
  private_subnets = [
    "10.0.50.0/24",
    "10.0.55.0/24"
  ]
  public_subnet_names = ["chymdy-dev-subnet-public1-us-east-1a", "chymdy-dev-subnet-public2-us-east-1b"]
  public_subnets = [
    "10.0.11.0/24",
    "10.0.21.0/24"
  ]
  public_route_table_tags = {
    Name = "chymdy-dev-rtb-public"
  }

  manage_default_network_acl = false
  manage_default_route_table = false


  manage_default_security_group = false
  default_security_group_name   = "default"
}

