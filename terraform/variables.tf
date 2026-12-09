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
  type        = string
  description = "The cidr block for the VPC"
}

variable "vpc_name" {
  type        = string
  description = "Name of vpc"
}

variable "security_group_name" {
  type        = string
  description = "Name of security group"
}

variable "public_subnet_name" {
  type        = string
  description = "Name of public subnet"
}

variable "private_subnet_name" {
  type        = string
  description = "Name of private subnet"
}

variable "private_route_table_name" {
    type = string
    description = "Name of the private route table"
}

variable "internet_gateway_name" {
  type        = string
  description = "Name of internet gateway"
}

variable "cluster_role_name" {
  type        = string
  description = "Name of cluster IAM role"
}

variable "node_role_name" {
  type        = string
  description = "Name of node IAM role"
}

variable "worker_irsa_name" {
  type        = string
  description = "Name of worker irsa"
}

variable "queue_name" {
  type        = string
  description = "Name of the main SQS queue"
}

variable "dlq_name" {
  type        = string
  description = "Name of the dead-letter queue"
}

variable "message_retention_seconds" {
  type        = number
  description = "Seconds SQS retains a message"
}

variable "receive_wait_time_seconds" {
  type        = number
  description = "Long polling wait time in seconds"
}

variable "visibility_timeout_seconds" {
  type        = number
  description = "Visibility timeout of the queue in seconds"
}

variable "max_receive_count" {
  type        = number
  description = "Receives before a message is moved to the dead-letter queue"
}

variable "cluster_name" {
  type        = string
  description = "Name of EKS cluster"
}

variable "node_group_name" {
    type = string
    description = "Name of Node group"
}

variable "authentication_mode" {
  type        = string
  description = "Mode in which to authenticate to EKS cluster"
}

variable "kubernetes_version" {
  type        = string
  description = "Version of kubernetes to use within the EKS cluster"
}

variable "bootstrap_self_managed_addons" {
    type = string
    description = "Whether to enable self_managed addons to be provisioned as part of EKS cluster creation"
}

variable "node_pool_desired_size" {
  type        = number
  description = "Desired size of node pool"
}

variable "node_pool_max_size" {
  type        = number
  description = "Maximum size of node pool"
}

variable "node_pool_min_size" {
  type        = number
  description = "Minimum size of node pool"
}

variable "enable_endpoint_private_access" {
  type        = bool
  description = "Whether to enable endpoint private access for EKS cluster"
}

variable "enable_endpoint_public_access" {
  type        = bool
  description = "Whether to enable endpoint public access for EKS cluster"
}

variable "access_entry_type" {
  type        = string
  description = "Type of access entry"
}

variable "service_account_role_arn" {
    type = string
    description = "IAM role to associate with service account"
}

variable "sqs_arn" {
    type = string
    description = "Arn of SQS queue"
}