variable "subscription_id" {
  type        = string
  default     = "" # set by env or CLI if you want
  description = "Azure subscription id (optional if your az CLI already logged in)"
}

variable "location" {
  type    = string
  default = "westeurope"
}

variable "resource_group_name" {
  type    = string
  default = "dzs-virtual-machines-rg"
}

variable "vm_name" {
  type    = string
  default = "cheap-vm"
}

variable "vm_size" {
  type    = string
  default = "Standard_B1s" # small / low cost
}

variable "admin_username" {
  type    = string
  default = "azureuser"
}

variable "ssh_public_key_path" {
  type    = string
  default = "/home/ben5kuda/.ssh/terraform_key.pub"
}
