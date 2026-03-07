# AWS Test Instance Module

This module creates a basic AWS infrastructure suitable for testing. It provisions a Virtual Private Cloud (VPC), a single public subnet within that VPC, and an EC2 instance launched into the public subnet. The EC2 instance is configured with a security group allowing SSH access from any IP address. This module is intended for quick, isolated testing environments and not for production use.

## Usage

```terraform
module "test_infrastructure" {
  source = "./modules/aws_test_instance" # Assuming the module is in a 'modules/aws_test_instance' directory

  instance_type = "t2.micro"
  key_name      = "my-ssh-key" # Replace with your actual key pair name
  aws_region    = "us-east-1"

  tags = {
    Project = "MyTestProject"
    Owner   = "dev_team"
  }
}

output "instance_public_ip" {
  value       = module.test_infrastructure.instance_public_ip
  description = "The public IP address of the test EC2 instance."
}
```

## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement_terraform) | >= 1.0 |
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
| [aws_instance.test_instance](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/instance) | resource |
| [aws_internet_gateway.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/internet_gateway) | resource |
| [aws_route.public_internet_access](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route) | resource |
| [aws_route_table.public](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table) | resource |
| [aws_route_table_association.public](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table_association) | resource |
| [aws_security_group.ssh_access](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group) | resource |
| [aws_subnet.public](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/subnet) | resource |
| [aws_vpc.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc) | resource |
| [aws_ami.ubuntu](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/ami) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_aws_region"></a> [aws_region](#input_aws_region) | The AWS region to deploy the resources into. | `string` | `"us-east-1"` | no |
| <a name="input_instance_type"></a> [instance_type](#input_instance_type) | The type of EC2 instance to launch. | `string` | `"t2.micro"` | no |
| <a name="input_key_name"></a> [key_name](#input_key_name) | The name of the EC2 Key Pair to use for SSH access. | `string` | `null` | no |
| <a name="input_tags"></a> [tags](#input_tags) | A map of tags to apply to all resources. | `map(string)` | `{ "Environment": "test", "ManagedBy": "Terraform" }` | no |

## Outputs

| Name | Description | Value |
|------|-------------|-------|
| <a name="output_instance_id"></a> [instance_id](#output_instance_id) | The ID of the EC2 instance. | `aws_instance.test_instance.id` |
| <a name="output_instance_public_ip"></a> [instance_public_ip](#output_instance_public_ip) | The public IP address of the EC2 instance. | `aws_instance.test_instance.public_ip` |
| <a name="output_public_subnet_id"></a> [public_subnet_id](#output_public_subnet_id) | The ID of the created public subnet. | `aws_subnet.public.id` |
| <a name="output_vpc_id"></a> [vpc_id](#output_vpc_id) | The ID of the created VPC. | `aws_vpc.main.id` |

## Security Considerations

*   **SSH Access**: The security group now restricts SSH access to `YOUR_OFFICE_IP/32`. Remember to replace `YOUR_OFFICE_IP` with your actual office IP address for secure access.
*   **IAM**: This module does not create any IAM roles or policies. If the EC2 instance needs to interact with other AWS services, an IAM instance profile with least-privilege permissions should be attached.
*   **Encryption**: EBS volumes associated with the EC2 instance will use default encryption settings. For sensitive data, ensure EBS encryption is explicitly configured with customer-managed keys if required.
*   **Network ACLs**: No custom Network ACLs are created; the default VPC Network ACLs apply, which are generally permissive. For stricter network control, custom NACLs should be implemented.
