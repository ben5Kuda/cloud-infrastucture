output "cluster_name" {
  value = var.cluster_name
}

# output "cluster_endpoint" {
#   value = data.aws_eks_cluster.cluster.endpoint
# }
#
# output "cluster_ca_certificate" {
#   value     = data.aws_eks_cluster.cluster.certificate_authority[0].data
#   sensitive = true
# }

output "vpc_id" {
  value = aws_vpc.vpc.id
}

output "public_subnet_ids" {
  value = [for s in aws_subnet.public : s.id]
}

output "private_subnet_ids" {
  value = [for s in aws_subnet.private : s.id]
}

output "node_group_arn" {
  value = aws_eks_node_group.ng.arn
}
