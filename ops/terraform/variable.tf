# AWS region
variable "aws_region" {
  description = "AWS region where the EC2 instance will be created"
  type        = string
  default     = "ap-south-1"
}

# Project name
variable "project_name" {
  description = "Name of the DevOps learning project"
  type        = string
  default     = "student-vps"
}

# EC2 instance type
variable "instance_type" {
  description = "EC2 instance type; verify account eligibility"
  type        = string
  default     = "t3.micro"
}

# Existing EC2 key pair name
variable "key_pair_name" {
  description = "Name of the existing AWS EC2 key pair"
  type        = string
}

# Your public IP in CIDR notation
variable "my_ip_cidr" {
  description = "Your public IPv4 address with /32"
  type        = string

  validation {
    condition = (
      can(cidrhost(var.my_ip_cidr, 0)) &&
      can(regex("/32$", var.my_ip_cidr))
    )

    error_message = "Enter your public IPv4 address followed by /32, for example 203.0.113.10/32."
  }
}
