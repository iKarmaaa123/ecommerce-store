output "cluster_name" {
    value = aws_eks_cluster.ecommerce_cluster.name
    description = "Name of EKS Cluster"
}

output "iam_oidc_provider_arn" {
  value = aws_iam_openid_connect_provider.eks.arn
  description = "ARN for OIDC Provider"
}

output "iam_oidc_provider_url" {
  value = aws_iam_openid_connect_provider.eks.url
  description = "OIDC provider url"
}