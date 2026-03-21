# modules/vpc/variables.tf

variable "region" {
  description = "The AWS region"
  type = string
  default = "us-east-1"
}

variable "project_name" {
  description = "The Project name"
  type = string
  default = "terraform-eks-vpc"
}

variable "environment" {
  description = "Type of environment"
  type = string
  default = "prod"
}

variable "name" {
  description = "The name of VPC"
  type = string
  default = "prod"
}

variable "cidr" {
  description = "The default CIDR"
  type = string
  default = "10.0.0.0/16"
}

variable "public_subnets" {
  description = "The number of public subnets"
  type = number
  default = 2
}

variable "private_subnets" {
  description = "The number of private subnets"
  type = number
  default = 2
}

variable "map_public_ip_on_launch" {
  description = "Whether to assign a public IP address to the intance in the subnet"
  type = bool
  default = true
}

variable "enable_dns_hostnames" {
  description = "Enable DNS hostnames in the VPC"
  type = bool
  default = true
}

variable "enable_dns_support" {
  description = "Whether or not the VPC has DNS support"
  type = bool
  default = true
}

variable "vpc_tags" {
  description = "VPC additional tags"
  type = map(string)
  default = {}
}

