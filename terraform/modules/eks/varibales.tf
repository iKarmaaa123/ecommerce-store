variable "cluster_name" {
    type = string
    description = "Name of EKS cluster"
}

variable "node_group_name" {
    type = string
    description = "Name of Node group"
}

variable "authentication_mode" {
    type = string
    description = "Mode in which to authenticate to EKS cluster"
}

variable "cluster_role" {
    type = string
    description = "IAM role for EKS cluster"
}

variable "kubernetes_version" {
    type = string
    description = "Version of kubernetes to use within the EKS cluster"
}

variable "bootstrap_self_managed_addons" {
    type = string
    description = "Whether to enable self_managed addons to be provisioned as part of EKS cluster creation"
}

variable "node_role" {
    type = string
    description = "IAM role for node"
}

variable "node_pool_desired_size" {
    type = number
    description = "Desired size of node pool"
}

variable "node_pool_max_size" {
    type = number
    description = "Maximum size of node pool"
}

variable "node_pool_min_size" {
    type = number
    description = "Minimum size of node pool"
}

variable "enable_endpoint_private_access" {
    type = bool
    description = "Whether to enable endpoint private access for EKS cluster" 
}

variable "enable_endpoint_public_access" {
    type = bool
    description = "Whether to endpoint public access for EKS cluster" 
}

variable "subnet_ids" {
    type = list(string)
    description = "List of subnet ids"
}

variable "access_entry_type" {
    type = string
    description = "Type of access entry"
}

variable "service_account_role_arn" {
    type = string
    description = "IAM role to associate with service account"
}