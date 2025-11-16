variable "region" {
  type        = string
  default     = "us-east-1"
  description = "AWS region to deploy into"
}


variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "subnet_cidr" {
  type    = string
  default = "10.0.1.0/24"
}

variable "instance_type" {
  type        = string
  default     = "t3.micro"
  description = "EC2 instance type"
}

variable "ssh_public_key_path" {
  type        = string
  default     = "/home/ben5kuda/.ssh/terraform_key.pub"
  description = "Full path to your public SSH key file (do NOT use ~ here)"
}

variable "admin_username" {
  type        = string
  default     = "ubuntu"
  description = "Default user to SSH as (Ubuntu AMIs use 'ubuntu')"
}

variable "aws_profile" {
  type        = string
  default     = "default"
  description = "Optional AWS CLI profile name; set provider.profile = var.aws_profile if used"
}
