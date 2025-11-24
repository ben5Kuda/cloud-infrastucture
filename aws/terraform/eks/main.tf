
locals {
  project = var.cluster_name
  tags    = merge(var.tags, { Project = local.project, Env = "prod" })
}

# VPC + Subnets
resource "aws_vpc" "vpc" {
  cidr_block = var.vpc_cidr
  tags       = merge(local.tags, { Name = "${local.project}-vpc" })
}

data "aws_availability_zones" "azs" {
  state = "available"
}

locals {
  azs = slice(data.aws_availability_zones.azs.names, 0, var.az_count)
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.vpc.id
  tags   = merge(local.tags, { Name = "${local.project}-igw" })
}

resource "aws_subnet" "public" {
  for_each                = { for idx, az in local.azs : idx => az }
  vpc_id                  = aws_vpc.vpc.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, each.key)
  availability_zone       = each.value
  map_public_ip_on_launch = true
  tags                    = merge(local.tags, { Name = "${local.project}-public-${each.key}" })
}

resource "aws_subnet" "private" {
  for_each                = { for idx, az in local.azs : idx => az }
  vpc_id                  = aws_vpc.vpc.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, each.key + length(local.azs))
  availability_zone       = each.value
  map_public_ip_on_launch = false
  tags                    = merge(local.tags, { Name = "${local.project}-private-${each.key}" })
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.vpc.id
  tags   = merge(local.tags, { Name = "${local.project}-public-rt" })
}

resource "aws_route" "igw_route" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}

resource "aws_route_table_association" "public_assoc" {
  for_each       = aws_subnet.public
  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

# Security group for cluster
resource "aws_security_group" "cluster" {
  name        = "${local.project}-cluster-sg"
  description = "EKS cluster security group"
  vpc_id      = aws_vpc.vpc.id
  tags        = local.tags
}

resource "aws_security_group_rule" "allow_all_within_sg" {
  type                     = "ingress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  security_group_id        = aws_security_group.cluster.id
  source_security_group_id = aws_security_group.cluster.id
}

# IAM roles and attachments
data "aws_iam_policy_document" "eks_cluster_assume_role" {
  statement {
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["eks.amazonaws.com"]
    }
    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "eks_cluster_role" {
  name               = "${local.project}-eks-cluster-role"
  assume_role_policy = data.aws_iam_policy_document.eks_cluster_assume_role.json
  tags               = local.tags
}

resource "aws_iam_role_policy_attachment" "eks_cluster_AmazonEKSClusterPolicy" {
  role       = aws_iam_role.eks_cluster_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

resource "aws_iam_role_policy_attachment" "eks_cluster_AmazonEKSServicePolicy" {
  role       = aws_iam_role.eks_cluster_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSServicePolicy"
}

data "aws_iam_policy_document" "node_assume_role" {
  statement {
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "node_group_role" {
  name               = "${local.project}-eks-node-role"
  assume_role_policy = data.aws_iam_policy_document.node_assume_role.json
  tags               = local.tags
}

resource "aws_iam_role_policy_attachment" "node_EKSWorkerNodePolicy" {
  role       = aws_iam_role.node_group_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}
resource "aws_iam_role_policy_attachment" "node_ECRReadOnly" {
  role       = aws_iam_role.node_group_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}
resource "aws_iam_role_policy_attachment" "node_CniPolicy" {
  role       = aws_iam_role.node_group_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}

# EKS cluster
resource "aws_eks_node_group" "ng" {
  cluster_name    = var.cluster_name
  node_group_name = "${local.project}-node-group"
  node_role_arn   = aws_iam_role.node_group_role.arn

  subnet_ids = values(aws_subnet.private)[*].id

  scaling_config {
    desired_size = var.node_count
    min_size     = var.min_count
    max_size     = var.max_count
  }

  # Recommended: single, reliable x86 instance type
  instance_types = ["t3.small"]

  # x86 AMI
  ami_type = "AL2_x86_64"

  disk_size     = var.node_disk_size_gb
  capacity_type = var.capacity_type  # "ON_DEMAND" or "SPOT"

  tags = local.tags

  depends_on = [
    aws_iam_role_policy_attachment.node_EKSWorkerNodePolicy,
    aws_iam_role_policy_attachment.node_ECRReadOnly,
    aws_iam_role_policy_attachment.node_CniPolicy
  ]
}


# Data sources for kube config/auth
# data "aws_eks_cluster" "cluster" {
#   name = var.cluster_name
# }
#
# data "aws_eks_cluster_auth" "cluster" {
#   name = var.cluster_name
# }


# provider "kubernetes" {
#   host                   = data.aws_eks_cluster.cluster.endpoint
#   token                  = data.aws_eks_cluster_auth.cluster.token
#   cluster_ca_certificate = base64decode(data.aws_eks_cluster.cluster.certificate_authority[0].data)
# }
