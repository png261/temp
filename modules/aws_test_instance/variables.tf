variable "instance_type" {
  type        = string
  description = "The type of EC2 instance to launch. Defaults to ARM-based t4g.micro."
  default     = "t4g.micro"
  validation {
    condition     = can(regex("^[a-z][0-9]+\\.[a-z0-9]+", var.instance_type))
    error_message = "Must be a valid EC2 instance type."
  }
}

variable "key_name" {
  type        = string
  description = "The name of the EC2 Key Pair to use for SSH access."

  validation {
    condition     = var.key_name != null
    error_message = "Key pair must exist in the target AWS region."
  }
}

variable "aws_region" {
  type        = string
  description = "The AWS region to deploy the resources into."
  default     = "us-east-1"
  validation {
    condition     = can(regex("^[a-z]{2}-[a-z]+-[1-9]$", var.aws_region))
    error_message = "Must be a valid AWS region."
  }
}

variable "tags" {
  type        = map(string)
  description = "A map of tags to apply to all resources."
  default     = {
    Environment = "test"
    ManagedBy   = "Terraform"
  }
}
