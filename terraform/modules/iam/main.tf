resource "aws_iam_role" "cluster" {
  name = "ecommerce-cluster"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "sts:AssumeRole",
          "sts:TagSession"
        ]
        Effect = "Allow"
        Principal = {
          Service = "eks.amazonaws.com"
        }
      },
    ]
  })
}

resource "aws_iam_role" "node" {
  name = "ecommerce-node"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = ["sts:AssumeRole"]
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      },
    ]
  })
}

resource "aws_iam_role" "cert_manager" {
  name = "cert-manager"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = var.iam_openid_connect_provider
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "${replace(var.iam_openid_connect_provider_url, "https://", "")}:sub" = "system:serviceaccount:cert-manager:cert-manager"
            "${replace(var.iam_openid_connect_provider_url, "https://", "")}:aud" = "sts.amazonaws.com"
          }
        }
      },
    ]
  })
}

resource "aws_iam_role" "external_dns" {
  name = "external-dns"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = var.iam_openid_connect_provider
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "${replace(var.iam_openid_connect_provider_url, "https://", "")}:sub" = "system:serviceaccount:external-dns:external-dns"
            "${replace(var.iam_openid_connect_provider_url, "https://", "")}:aud" = "sts.amazonaws.com"
          }
        }
      },
    ]
  })
}

resource "aws_iam_role" "worker" {
  name = "worker"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = var.iam_openid_connect_provider
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "${replace(var.iam_openid_connect_provider_url, "https://", "")}:sub" = ["system:serviceaccount:dev:worker", "system:serviceaccount:prod:worker"]
            "${replace(var.iam_openid_connect_provider_url, "https://", "")}:aud" = "sts.amazonaws.com"
          }
        }
      },
    ]
  })
}

resource "aws_iam_role" "order_service" {
  name = "order-service"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = var.iam_openid_connect_provider
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "${replace(var.iam_openid_connect_provider_url, "https://", "")}:sub" = ["system:serviceaccount:dev:order-service", "system:serviceaccount:prod:order-service"]
            "${replace(var.iam_openid_connect_provider_url, "https://", "")}:aud" = "sts.amazonaws.com"
          }
        }
      },
    ]
  })
}

resource "aws_iam_role" "payment_service" {
  name = "payment-service"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = var.iam_openid_connect_provider
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "${replace(var.iam_openid_connect_provider_url, "https://", "")}:sub" = ["system:serviceaccount:dev:payment-service", "system:serviceaccount:prod:payment-service"]
            "${replace(var.iam_openid_connect_provider_url, "https://", "")}:aud" = "sts.amazonaws.com"
          }
        }
      },
    ]
  })
}

resource "aws_iam_role" "shipping_service" {
  name = "shipping-service"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = var.iam_openid_connect_provider
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "${replace(var.iam_openid_connect_provider_url, "https://", "")}:sub" = ["system:serviceaccount:dev:shipping-service", "system:serviceaccount:prod:shipping-service"]
            "${replace(var.iam_openid_connect_provider_url, "https://", "")}:aud" = "sts.amazonaws.com"
          }
        }
      },
    ]
  })
}

resource "aws_iam_role" "external_secrets" {
  name = "external-secrets"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = var.iam_openid_connect_provider
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "${replace(var.iam_openid_connect_provider_url, "https://", "")}:sub" = "system:serviceaccount:external-secrets:external-secrets"
            "${replace(var.iam_openid_connect_provider_url, "https://", "")}:aud" = "sts.amazonaws.com"
          }
        }
      },
    ]
  })
}

resource "aws_iam_role" "ebs_csi_driver" {
  name = "ebs-csi-driver"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = var.iam_openid_connect_provider
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "${replace(var.iam_openid_connect_provider_url, "https://", "")}:sub" = "system:serviceaccount:kube-system:ebs-csi-controller-sa"
            "${replace(var.iam_openid_connect_provider_url, "https://", "")}:aud" = "sts.amazonaws.com"
          }
        }
      },
    ]
  })
}

resource "aws_iam_policy" "route_53" {
  name = "route53"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "route53:GetChange",
          "route53:ChangeResourceRecordSets",
          "route53:ListResourceRecordSets",
          "route53:ListHostedZonesByName",
          "route53:ListHostedZones"
        ]
        Effect   = "Allow"
        Resource = "*"
      },
    ]
  })
}

resource "aws_iam_policy" "secrets_manager_postgresql_credentials" {
  name = "postgresql-credentials"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret",
        ]
        Effect   = "Allow"
        Resource = "arn:aws:secretsmanager:us-east-1:648767092427:secret:postgresql-credentials-*"
      },
    ]
  })
}

resource "aws_iam_policy" "secrets_manager_redis_password" {
  name = "redis-password"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret",
        ]
        Effect   = "Allow"
        Resource = "arn:aws:secretsmanager:us-east-1:648767092427:secret:redis-password-*"
      },
    ]
  })
}

resource "aws_iam_policy" "sqs" {
  name = "sqs"

  policy = jsonencode ({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage"
        ]
        Effect = "Allow"
        Resource = var.sqs_arn
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "cert_manager" {
  policy_arn = aws_iam_policy.route_53.arn
  role       = aws_iam_role.cert_manager.name
}

resource "aws_iam_role_policy_attachment" "external_dns" {
  policy_arn = aws_iam_policy.route_53.arn
  role       = aws_iam_role.external_dns.name
}

resource "aws_iam_role_policy_attachment" "secrets_manager" {
  for_each = toset([
    aws_iam_policy.secrets_manager_postgresql_credentials, 
    aws_iam_policy.secrets_manager_redis_password
  ])
  policy_arn = each.value.arn
  role       = aws_iam_role.external_secrets.name
}

resource "aws_iam_role_policy_attachment" "sqs" {
  for_each = toset([
    aws_iam_role.order_service.name, 
    aws_iam_role.payment_service.name, 
    aws_iam_role.shipping_service.name, 
    aws_iam_role.worker.name
  ])
  policy_arn = aws_iam_policy.sqs.arn
  role = each.key
}

resource "aws_iam_role_policy_attachment" "cluster" {
  for_each = toset([
    "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy",
    "arn:aws:iam::aws:policy/AmazonEKSBlockStoragePolicy",
    "arn:aws:iam::aws:policy/AmazonEKSLoadBalancingPolicy"
  ])
  policy_arn = each.key
  role       = aws_iam_role.cluster.name
}

resource "aws_iam_role_policy_attachment" "node" {
  for_each = toset([
    "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy",
    "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy",
    "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
  ])
  policy_arn = each.key
  role       = aws_iam_role.node.name
}

resource "aws_iam_role_policy_attachment" "ebs_csi_driver" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEBSCSIDriverPolicy"
  role       = aws_iam_role.ebs_csi_driver.name
}