terraform {
  required_version = ">= 1.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.0"
    }
    # optional: kubernetes provider if you want Terraform to read the Ingress service directly
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.10"
    }
  }
}

provider "azurerm" {
  features {}
}

# Optional kubernetes provider (only needed if you want TF to read the service to auto-discover LB IP).
# Configure this provider if you have a kubeconfig file and want to use the data below.
#
# provider "kubernetes" {
#   config_path = var.kubeconfig_path
#   config_context = var.kube_context
# }
