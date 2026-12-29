variable "aws_region" {
  description = "AWS region"
  type        = string
}
variable "availability_zone" {
  description = "Subnet AZ"
  type        = string
}
variable "ami_id" {
  description = "Amazon Linux 2023 x86-64 AMI"
  type        = string
}
variable "vpc_cidr_block" {
  description = "VPC CIDR"
  type        = string
  validation {
    condition     = can(cidrnetmask(var.vpc_cidr_block))
    error_message = "Invalid VPC CIDR."
  }
}
variable "subnet_cidr_block" {
  description = "Subnet CIDR, inside the VPC CIDR"
  type        = string
  validation {
    condition     = can(cidrnetmask(var.subnet_cidr_block))
    error_message = "Invalid subnet CIDR."
  }
}
variable "env_prefix" {
  description = "Name prefix"
  type        = string
}
variable "instance_type" {
  description = "EC2 type"
  type        = string
}
variable "public_key" {
  description = "Path to SSH public key"
  type        = string
}
variable "backend_servers" {
  description = "Apache backends"
  type = list(object({
    name        = string
    suffix      = string
    script_path = string
  }))
  validation {
    condition     = length(var.backend_servers) == 3 && toset([for s in var.backend_servers : s.name]) == toset(["web-1", "web-2", "web-3"])
    error_message = "Names must be web-1, web-2, web-3."
  }
}
