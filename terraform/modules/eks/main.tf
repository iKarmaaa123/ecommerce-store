data "aws_caller_identity" "project" {}

data "tls_certificate" "eks_oidc" {
  url = aws_eks_cluster.ecommerce_cluster.identity[0].oidc[0].issuer
}

resource "aws_iam_openid_connect_provider" "eks" {
  url = aws_eks_cluster.ecommerce_cluster.identity[0].oidc[0].issuer
  client_id_list = ["sts.amazonaws.com"]
  thumbprint_list = [data.tls_certificate.eks_oidc.certificates[0].sha1_fingerprint]
}

resource "aws_eks_cluster" "ecommerce_cluster" {
  name = var.cluster_name

  access_config {
    authentication_mode = var.authentication_mode
  }

  role_arn = var.cluster_role
  version  = var.kubernetes_version

  bootstrap_self_managed_addons = var.bootstrap_self_managed_addons

  vpc_config { 
    endpoint_private_access = var.enable_endpoint_private_access
    endpoint_public_access  = var.enable_endpoint_public_access

    subnet_ids = var.subnet_ids
  }
}

resource "aws_eks_node_group" "ecommerce_node_group" {
  cluster_name    = aws_eks_cluster.ecommerce_cluster.name
  node_group_name = var.node_group_name
  node_role_arn   = var.node_role
  subnet_ids      = var.subnet_ids

  scaling_config {
    desired_size = var.node_pool_desired_size
    max_size     = var.node_pool_max_size
    min_size     = var.node_pool_min_size
  }

  update_config {
    max_unavailable = 1
  }
}

resource "aws_eks_addon" "eks_pod_identity_agent" {
  cluster_name = aws_eks_cluster.ecommerce_cluster.name
  addon_name   = "eks-pod-identity-agent"
}

resource "aws_eks_addon" "aws_ebs_csi_driver" {
  cluster_name = aws_eks_cluster.ecommerce_cluster.name
  addon_name   = "aws-ebs-csi-driver"
  service_account_role_arn = var.service_account_role_arn
}

resource "aws_eks_addon" "snapshot_controller" {
  cluster_name = aws_eks_cluster.ecommerce_cluster.name
  addon_name   = "snapshot-controller"
}

resource "aws_eks_access_entry" "cluster_admin" {
  cluster_name      = aws_eks_cluster.ecommerce_cluster.name
  principal_arn     = data.aws_caller_identity.project.arn
  type              = var.access_entry_type
}

resource "aws_eks_access_policy_association" "cluster_admin" {
  cluster_name  = aws_eks_cluster.ecommerce_cluster.name
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
  principal_arn = data.aws_caller_identity.project.arn

  access_scope {
    type       = "cluster"
  }

  depends_on = [aws_eks_access_entry.cluster_admin]
}