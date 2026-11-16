module "vpc" {
  source                    = "./modules/vpc"
  region                    = var.region
  enable_dns_hostnames      = var.enable_dns_hostnames
  enable_dns_support        = var.enable_dns_support 
  vpc_cidr_block            = var.vpc_cidr_block
  vpc_name                  = var.vpc_name
  public_subnet_name        = var.public_subnet_name
  private_subnet_name       = var.private_subnet_name
  private_route_table_name  = var.private_route_table_name
  internet_gateway_name     = var.internet_gateway_name
  cluster_name              = var.cluster_name
}

module "iam" {
  source            = "./modules/iam"
  cluster_role_name = var.cluster_role_name
  node_role_name    = var.node_role_name
  worker_irsa_name  = var.worker_irsa_name
  iam_openid_connect_provider = module.eks.iam_oidc_provider_arn
  iam_openid_connect_provider_url =  module.eks.iam_oidc_provider_url
}

module "eks" {
  source                          = "./modules/eks"
  cluster_name                    = var.cluster_name
  node_group_name                 = var.node_group_name 
  authentication_mode             = var.authentication_mode
  cluster_role                    = module.iam.cluster_role
  kubernetes_version              = var.kubernetes_version
  bootstrap_self_managed_addons   = var.bootstrap_self_managed_addons
  node_role                       = module.iam.node_role
  node_pool_desired_size          = var.node_pool_desired_size
  node_pool_max_size              = var.node_pool_max_size
  node_pool_min_size              = var.node_pool_min_size
  enable_endpoint_private_access  = var.enable_endpoint_private_access
  enable_endpoint_public_access   = var.enable_endpoint_public_access
  subnet_ids                      = module.vpc.private_subnet_ids
  access_entry_type               = var.access_entry_type
}

module "karpenter" {
  source               = "terraform-aws-modules/eks/aws//modules/karpenter"
  version              = "~> 21.29.0"
  cluster_name         = module.eks.cluster_name
  iam_role_name        = "karpenter-controller"
  node_iam_role_name   = "karpenter-node-role-ecommerce"
  depends_on           = [module.eks]
}