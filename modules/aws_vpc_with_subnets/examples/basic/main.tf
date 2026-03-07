module "my_production_vpc" {
  source = "../../../modules/aws_vpc_with_subnets" # Assuming the module is in ./modules/aws_vpc_with_subnets

  vpc_cidr      = "10.0.0.0/16"
  azs           = ["us-east-1a", "us-east-1b", "us-east-1c"]
  public_cidrs  = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  private_cidrs = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]
  name          = "my-production-vpc"

  tags = {
    Project     = "MyApplication"
    CostCenter  = "12345"
  }
}

output "vpc_id" {
  value       = module.my_production_vpc.vpc_id
  description = "The ID of the created VPC."
}

output "public_subnet_ids" {
  value       = module.my_production_vpc.public_subnet_ids
  description = "The IDs of the public subnets."
}

output "private_subnet_ids" {
  value       = module.my_production_vpc.private_subnet_ids
  description = "The IDs of the private subnets."
}
