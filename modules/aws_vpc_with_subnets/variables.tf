variable "vpc_cidr" {
  type        = string
  description = "The CIDR block for the VPC."
  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "The vpc_cidr must be a valid CIDR block."
  }
}

variable "azs" {
  type        = list(string)
  description = "A list of Availability Zones to deploy subnets into (e.g., ['us-east-1a', 'us-east-1b', 'us-east-1c'])."
  validation {
    condition     = length(var.azs) == 3
    error_message = "Exactly 3 Availability Zones must be provided."
  }
}

variable "public_cidrs" {
  type        = list(string)
  description = "A list of CIDR blocks for the public subnets, one for each AZ."
  validation {
    condition     = length(var.public_cidrs) == 3
    error_message = "Exactly 3 public CIDR blocks must be provided."
  }
  validation {
    condition     = alltrue([for cidr in var.public_cidrs : can(cidrnetmask(cidr))])
    error_message = "All public_cidrs must be valid CIDR blocks."
  }
  validation {
    condition     = alltrue([for cidr in var.public_cidrs : cidrcontains(var.vpc_cidr, cidr)])
    error_message = "All public_cidrs must be within the VPC CIDR block."
  }
}

variable "private_cidrs" {
  type        = list(string)
  description = "A list of CIDR blocks for the private subnets, one for each AZ."
  validation {
    condition     = length(var.private_cidrs) == 3
    error_message = "Exactly 3 private CIDR blocks must be provided."
  }
  validation {
    condition     = alltrue([for cidr in var.private_cidrs : can(cidrnetmask(cidr))])
    error_message = "All private_cidrs must be valid CIDR blocks."
  }
  validation {
    condition     = alltrue([for cidr in var.private_cidrs : cidrcontains(var.vpc_cidr, cidr)])
    error_message = "All private_cidrs must be within the VPC CIDR block."
  }
}

variable "name" {
  type        = string
  description = "The name tag for the VPC and a prefix for other resources."
}

variable "environment" {
  type        = string
  description = "The environment name (e.g., 'production', 'staging', 'development')."
}

variable "tags" {
  type        = map(string)
  description = "A map of tags to apply to all resources."
  default     = {}
}
