resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr_block
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = var.vpc_name
  }
}

resource "aws_subnet" "public" {
  count      = length(local.availability_zones)
  vpc_id     = aws_vpc.main.id
  cidr_block = local.public_subnet_cidrs[count.index]
  availability_zone = local.availability_zones[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name                                        = "${var.public_subnet_name}-${substr(local.availability_zones[count.index], -2, -1)}"
    "kubernetes.io/role/elb"                    = "1"
  }
}

resource "aws_subnet" "private" {
  count      = length(local.availability_zones)
  vpc_id     = aws_vpc.main.id
  cidr_block = local.private_subnet_cidrs[count.index]
  availability_zone = local.availability_zones[count.index]

  tags = {
    Name                     = "${var.private_subnet_name}-${substr(local.availability_zones[count.index], -2, -1)}"
    "karpenter.sh/discovery" = var.cluster_name
  }
}

resource "aws_ec2_tag" "karpenter_discovery" {
  resource_id = var.eks_cluster_security_group_id
  key         = "karpenter.sh/discovery"
  value       = var.cluster_name
}

resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = var.internet_gateway_name
  }
}

resource "aws_nat_gateway" "ngw" {
  vpc_id            = aws_vpc.main.id
  availability_mode = "regional"
  tags = {
    Name = "ecommerce-ngw"
  }

  depends_on = [aws_internet_gateway.gw]
}

resource "aws_route_table" "private_route_table" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.ngw.id
  }

  tags = {
    Name = "${var.private_route_table_name}"
  }
}

resource "aws_route_table_association" "private_route_table_associations" {
  count          = length(aws_subnet.private)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private_route_table.id
}

resource "aws_route_table" "public_route_table" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }

  tags = {
    Name = "${var.public_subnet_name}-rt"
  }
}

resource "aws_route_table_association" "public_route_table_associations" {
  count          = length(aws_subnet.public)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public_route_table.id
}