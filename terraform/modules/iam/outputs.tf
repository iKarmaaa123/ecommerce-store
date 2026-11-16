output "cluster_role" {
    value = aws_iam_role.cluster.arn
    description = "IAM role for EKS cluster"
}

output "node_role" {
    value = aws_iam_role.node.arn
    description = "IAM role for node pools"
}