variable "location" {
  type    = string
  default = "northeurope"
}

variable "resource_group_name" {
  type    = string
  default = "dzs-salt-stack-rg"
}

variable "admin_username" {
  type    = string
  default = "azureuser"
}

variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/id_rsa_az_salt.pub"
}

variable "master_vm_size" {
  type    = string
  default = "Standard_B1ms"
}

variable "minion_vm_size" {
  type    = string
  default = "Standard_B2s"
}

variable "minion_count" {
  type    = number
  default = 10
}
variable "BASE" {
  type        = string
  description = "Base environment / base image / base value used by cloud-init template"
  default     = "default"
}
