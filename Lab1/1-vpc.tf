module "vpc" {
  source = "git::https://github.com/daneboy036/bmc-cloud-tf-modules.git//vpc-basic"

  region              = var.region
  vpc_name            = "basic-vpc"
  name_prefix         = var.name_prefix
  vpc_cidr            = "10.32.0.0/16"
  public_subnets      = ["10.32.1.0/24", "10.32.2.0/24", "10.32.3.0/24"]
  private_subnets     = ["10.32.11.0/24", "10.32.12.0/24", "10.32.13.0/24"]
  availability_zones  = ["us-east-1a", "us-east-1b", "us-east-1c"]
  include_nat_gateway = true
  #my_ip               = var.my_ip
}
