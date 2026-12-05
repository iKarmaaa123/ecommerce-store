output "cluster_role" {
    value = aws_iam_role.cluster.arn
    description = "Arn for EKS cluster IAM role"
}

output "node_role" {
    value = aws_iam_role.node.arn
    description = "Arn for node pools IAM role"
}

output "ebs_csi_driver_role" {
    value = aws_iam_role.ebs_csi_driver.arn
    description = "Arn for EBS Csi Driver IAM role"
}