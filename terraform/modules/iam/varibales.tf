variable "cluster_role_name" {
    type = string
    description = "Name of cluster IAM role"
}

variable "node_role_name" {
    type = string
    description = "Name of node IAM role"
}

variable "worker_irsa_name" {
    type = string
    description = "Name of worker irsa"
}

variable "iam_openid_connect_provider" {
    type = string
    description = "ARN for IAM openid connect provider"
}

variable "iam_openid_connect_provider_url" {
    type = string
    description = "url for IAM openid connect provider"
}

variable "sqs_arn" {
    type = string
    description = "Arn of SQS queue"
}