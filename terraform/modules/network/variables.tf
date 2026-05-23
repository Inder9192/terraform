variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "public_subnet_cidrs" {
  description = "List of CIDR blocks for public subnets"
  type        = list(string)
}

variable "availability_zones" {
  description = "List of AZs for the subnets"
  type        = list(string)
}

variable "project" {
  description = "Project tag value"
  type        = string
}

variable "environment" {
  description = "Environment tag value"
  type        = string
}

variable "owner" {
  description = "Owner tag value"
  type        = string
}

variable "ssh_ingress_cidr" {
  description = "CIDR permitted to SSH into instances on port 22"
  type        = string
}