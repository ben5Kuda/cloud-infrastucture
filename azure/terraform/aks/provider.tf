terraform {
  required_version = ">= 1.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.0, < 4.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.10, < 3.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = ">= 2.0, < 3.0"
    }
  }
}

# ---------- Azure provider ----------
provider "azurerm" {
  features {}
}

# ---------- Kubernetes provider (uses AKS resource kube_config) ----------
# This provider reads the kubeconfig values directly from the azurerm_kubernetes_cluster resource.
# It will only be usable once azurerm_kubernetes_cluster.aks has values available (use depends_on in helm_release)
provider "kubernetes" {
  host = azurerm_kubernetes_cluster.aks.kube_config[0].host

  client_certificate     = base64decode(azurerm_kubernetes_cluster.aks.kube_config[0].client_certificate)
  client_key             = base64decode(azurerm_kubernetes_cluster.aks.kube_config[0].client_key)
  cluster_ca_certificate = base64decode(azurerm_kubernetes_cluster.aks.kube_config[0].cluster_ca_certificate)

  # Ensure the provider does not try to load ~/.kube/config
  load_config_file = false
}

# ---------- Helm provider (uses same kubeconfig values) ----------
provider "helm" {
  kubernetes {
    host = azurerm_kubernetes_cluster.aks.kube_config[0].host

    client_certificate     = base64decode(azurerm_kubernetes_cluster.aks.kube_config[0].client_certificate)
    client_key             = base64decode(azurerm_kubernetes_cluster.aks.kube_config[0].client_key)
    cluster_ca_certificate = base64decode(azurerm_kubernetes_cluster.aks.kube_config[0].cluster_ca_certificate)
  }

  # Optional: tweak timeout, render settings or repo credentials here if needed
}

# -------------------------
# Optional alternative: use a data source (uncomment to use)
# This approach fetches the AKS cluster kube_config via data source and is helpful in CI/upgrades.
#
# data "azurerm_kubernetes_cluster" "aks_data" {
#   name                = azurerm_kubernetes_cluster.aks.name
#   resource_group_name = azurerm_kubernetes_cluster.aks.resource_group_name
#   depends_on          = [azurerm_kubernetes_cluster.aks]
# #}
#
#provider "kubernetes" {
#  host = data.azurerm_kubernetes_cluster.aks_data.kube_config[0].host
#
#  client_certificate     = base64decode(data.azurerm_kubernetes_cluster.aks_data.kube_config[0].client_certificate)
#  client_key             = base64decode(data.azurerm_kubernetes_cluster.aks_data.kube_config[0].client_key)
#  cluster_ca_certificate = base64decode(data.azurerm_kubernetes_cluster.aks_data.kube_config[0].cluster_ca_certificate)
#  load_config_file       = false
#}
#
#provider "helm" {
#  kubernetes {
#    host = data.azurerm_kubernetes_cluster.aks_data.kube_config[0].host
#
#    client_certificate     = base64decode(data.azurerm_kubernetes_cluster.aks_data.kube_config[0].client_certificate)
#    client_key             = base64decode(data.azurerm_kubernetes_cluster.aks_data.kube_config[0].client_key)
#    cluster_ca_certificate = base64decode(data.azurerm_kubernetes_cluster.aks_data.kube_config[0].cluster_ca_certificate)
#  }
#}
#
# -------------------------
# Notes:
# - If you run Terraform locally and want to use your local kubeconfig instead, you can configure
#   a separate provider alias that sets load_config_file = true and no host/certs (not shown above).
# - Always add `depends_on = [azurerm_kubernetes_cluster.aks]` to your helm_release resources to avoid
#   races where Helm tries to connect before AKS kubeconfig is available.
# - After editing this file run: terraform init
