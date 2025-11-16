variable "aws_region" {
  type    = string
  default = "eu-west-1"
}

variable "cluster_name" {
  type    = string
  default = "my-eks-cluster"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "az_count" {
  type    = number
  default = 2
}

variable "node_count" {
  type    = number
  default = 2
}

variable "min_count" {
  type    = number
  default = 1
}

variable "max_count" {
  type    = number
  default = 3
}

variable "node_instance_type" {
  type    = string
  default = "t3.small"
}

variable "node_disk_size_gb" {
  type    = number
  default = 50
}

variable "capacity_type" {
  type    = string
  default = "ON_DEMAND"
}

variable "kubernetes_version" {
  type    = string
  default = "1.29"
}

variable "endpoint_private_access" {
  type    = bool
  default = false
}

variable "endpoint_public_access" {
  type    = bool
  default = true
}

variable "enabled_cluster_log_types" {
  type    = list(string)
  default = []
}

variable "tags" {
  type    = map(string)
  default = {}
}
