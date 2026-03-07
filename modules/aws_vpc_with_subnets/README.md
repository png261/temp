# AWS VPC with Public and Private Subnets

This module creates a production-ready AWS Virtual Private Cloud (VPC) with public and private subnets across multiple Availability Zones (AZs). It includes an Internet Gateway (IGW), NAT Gateways (one per AZ), route tables for both public and private subnets, and enables VPC Flow Logs for network traffic monitoring.

## Features

*   Configurable VPC CIDR block
*   Creation of public and private subnets in specified Availability Zones
*   Internet Gateway for public subnet internet access
*   NAT Gateways for private subnet outbound internet access
*   Custom route tables for public and private subnets
*   VPC Flow Logs enabled for network traffic monitoring
*   Comprehensive tagging for all resources

## Security Considerations

*   **IAM Least Privilege**: The IAM role for VPC Flow Logs is granted only the necessary permissions (`logs:CreateLogGroup`, `logs:CreateLogStream`, `logs:PutLogEvents`, `logs:DescribeLogGroups`, `logs:DescribeLogStreams`) to publish logs to CloudWatch.
*   **Network ACLs**: While not explicitly created by this module, it is assumed that Network ACLs will be configured at the subnet level as needed by the consuming infrastructure to provide an additional layer of security.
*   **Security Groups**: Security Groups will be managed by the consuming infrastructure for granular control over instance-level traffic.
*   **VPC Flow Logs**: Enabled by default to capture information about the IP traffic going to and from network interfaces in the VPC. This aids in monitoring, troubleshooting, and security analysis.
*   **NAT Gateway**: NAT Gateways ensure that instances in private subnets can initiate outbound connections to the internet for updates and patches, without being directly exposed to inbound internet traffic.

## Usage Example

```terraform
module "my_production_vpc" {
  source = "./modules/aws_vpc_with_subnets" # Assuming the module is in ./modules/aws_vpc_with_subnets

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
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_aws"></a> [aws](#requirement_aws) | ~> 5.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider_aws) | ~> 5.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_cloudwatch_log_group.flow_log_group](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_log_group) | resource |
| [aws_eip.nat_gw](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eip) | resource |
| [aws_iam_role.flow_log_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy.flow_log_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_internet_gateway.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/internet_gateway) | resource |
| [aws_nat_gateway.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/nat_gateway) | resource |
| [aws_route.private_to_nat_gw](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route) | resource |
| [aws_route.public_to_igw](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route) | resource |
| [aws_route_table.private](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table) | resource |
| [aws_route_table.public](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table) | resource |
| [aws_route_table_association.private](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table_association) | resource |
| [aws_route_table_association.public](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table_association) | resource |
| [aws_subnet.private](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/subnet) | resource |
| [aws_subnet.public](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/subnet) | resource |
| [aws_vpc.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc) | resource |
| [aws_vpc_flow_log.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_flow_log) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_azs"></a> [azs](#input_azs) | A list of Availability Zones to deploy subnets into (e.g., ['us-east-1a', 'us-east-1b', 'us-east-1c']). | `list(string)` | n/a | yes |
| <a name="input_name"></a> [name](#input_name) | The name tag for the VPC and a prefix for other resources. | `string` | n/a | yes |
| <a name="input_private_cidrs"></a> [private_cidrs](#input_private_cidrs) | A list of CIDR blocks for the private subnets, one for each AZ. | `list(string)` | n/a | yes |
| <a name="input_public_cidrs"></a> [public_cidrs](#input_public_cidrs) | A list of CIDR blocks for the public subnets, one for each AZ. | `list(string)` | n/a | yes |
| <a name="input_tags"></a> [tags](#input_tags) | A map of tags to apply to all resources. | `map(string)` | `{}` | no |
| <a name="input_vpc_cidr"></a> [vpc_cidr](#input_vpc_cidr) | The CIDR block for the VPC. | `string` | n/a | yes |

## Outputs

| Name | Description | sensitive |
|------|-------------|:---------:|
| <a name="output_internet_gateway_id"></a> [internet_gateway_id](#output_internet_gateway_id) | The ID of the Internet Gateway. | no |
| <a name="output_nat_gateway_ids"></a> [nat_gateway_ids](#output_nat_gateway_ids) | A list of IDs of the NAT Gateways. | no |
| <a name="output_private_route_table_ids"></a> [private_route_table_ids](#output_private_route_table_ids) | A list of IDs of the private route tables. | no |
| <a name="output_private_subnet_ids"></a> [private_subnet_ids](#output_private_subnet_ids) | A list of IDs of the private subnets. | no |
| <a name="output_public_route_table_ids"></a> [public_route_table_ids](#output_public_route_table_ids) | A list of IDs of the public route tables. | no |
| <a name="output_public_subnet_ids"></a> [public_subnet_ids](#output_public_subnet_ids) | A list of IDs of the public subnets. | no |
| <a name="output_vpc_arn"></a> [vpc_arn](#output_vpc_arn) | The ARN of the VPC. | no |
| <a name="output_vpc_id"></a> [vpc_id](#output_vpc_id) | The ID of the VPC. | no |
<!-- END_TF_DOCS -->
