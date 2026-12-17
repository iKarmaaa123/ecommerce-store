variable "region" {
    type = string
    description = "The AWS region we are creating the resource in"
}

variable "enable_dns_hostnames" {
  type = bool
  description = "Whether to enable dns hostnames"
}

variable "enable_dns_support" {
  type = bool
  description = "Whether to enable dns support"
}

variable "vpc_cidr_block" {
    type = string
    description = "The cidr block for the VPC"
}

variable "vpc_name" {
    type = string
    description = "Name of vpc"
}

variable "public_subnet_name" {
    type = string
    description = "Name of public subnet"
}

variable "private_subnet_name" {
    type = string
    description = "Name of private subnet"
}

variable "internet_gateway_name" {
    type = string
    description = "Name of internet gateway"
}

variable "private_route_table_name" {
    type = string
    description = "Name of the private route table"
}

variable "cluster_name" {
    type = string
    description = "Name of EKS cluster"
}

variable "eks_cluster_security_group_id" {
    type = string
    description = "Resource ID for EKS Cluster security group"
}