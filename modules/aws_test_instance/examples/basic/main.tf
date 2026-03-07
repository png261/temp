module "test_infrastructure" {
  source = "../../aws_test_instance" # Assuming the module is in a 'modules/aws_test_instance' directory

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
