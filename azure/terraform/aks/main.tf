// main.tf - AKS cluster + Helm releases (ArgoCD, kube-prometheus-stack)

locals {
  project = var.cluster_name
  tags = {
    Project = local.project
    Env     = "prod"
  }
}

# pick a supported AKS version for the target region
data "azurerm_kubernetes_service_versions" "available" {
  location = var.location
}

# Resource group
resource "azurerm_resource_group" "rg" {
  name     = var.rg_name
  location = var.location
  tags     = local.tags
}

# Virtual network + subnet for AKS
resource "azurerm_virtual_network" "vnet" {
  name                = "${local.project}-vnet"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  address_space       = [var.vnet_cidr]
  tags                = local.tags
}

resource "azurerm_subnet" "aks_subnet" {
  name                 = "${local.project}-subnet"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [var.subnet_cidr]
  service_endpoints    = ["Microsoft.ContainerRegistry"]
}

# AKS cluster (system-assigned managed identity)
resource "azurerm_kubernetes_cluster" "aks" {
  name                = var.cluster_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  dns_prefix          = "${var.cluster_name}-dns"

  # use a region-supported default version (safer than pinning to an unsupported patch)
  kubernetes_version = data.azurerm_kubernetes_service_versions.available.default_version

  default_node_pool {
    name               = "agentpool"
    vm_size            = var.node_vm_size
    vnet_subnet_id     = azurerm_subnet.aks_subnet.id
    os_disk_size_gb    = 50
    type               = "VirtualMachineScaleSets"

    # autoscaling: don't set node_count simultaneously with enable_auto_scaling
    enable_auto_scaling = true
    min_count           = var.min_count
    max_count           = var.max_count
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin    = "azure"
    load_balancer_sku = "standard"
    outbound_type     = "loadBalancer"
  }

  tags = local.tags
}

# read back cluster kubeconfig values after create/update
data "azurerm_kubernetes_cluster" "aks_data" {
  name                = azurerm_kubernetes_cluster.aks.name
  resource_group_name = azurerm_resource_group.rg.name
  depends_on          = [azurerm_kubernetes_cluster.aks]
}

# Kubernetes provider (explicit auth using AKS kube_config client cert/key)
provider "kubernetes" {
  host                   = data.azurerm_kubernetes_cluster.aks_data.kube_config[0].host
  client_certificate     = base64decode(data.azurerm_kubernetes_cluster.aks_data.kube_config[0].client_certificate)
  client_key             = base64decode(data.azurerm_kubernetes_cluster.aks_data.kube_config[0].client_key)
  cluster_ca_certificate = base64decode(data.azurerm_kubernetes_cluster.aks_data.kube_config[0].cluster_ca_certificate)
}

provider "helm" {
  kubernetes {
    host                   = data.azurerm_kubernetes_cluster.aks_data.kube_config[0].host
    client_certificate     = base64decode(data.azurerm_kubernetes_cluster.aks_data.kube_config[0].client_certificate)
    client_key             = base64decode(data.azurerm_kubernetes_cluster.aks_data.kube_config[0].client_key)
    cluster_ca_certificate = base64decode(data.azurerm_kubernetes_cluster.aks_data.kube_config[0].cluster_ca_certificate)
  }
}

# ----------------------------
# Helm Releases
# ----------------------------

# ArgoCD — let Helm create the namespace if missing
resource "helm_release" "argocd" {
  name             = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  namespace        = "argocd"
  create_namespace = true

  values = [
    yamlencode({
      server = {
        service = { type = "LoadBalancer" } # for quick access; in prod use ingress + TLS
      }
    })
  ]

  depends_on = [azurerm_kubernetes_cluster.aks]
}

# Prometheus + Grafana (kube-prometheus-stack)
resource "helm_release" "kube_prometheus_stack" {
  name             = "kube-prom-stack"
  repository       = "https://prometheus-community.github.io/helm-charts"
  chart            = "kube-prometheus-stack"
  namespace        = "monitoring"
  create_namespace = true

  values = [
    yamlencode({
      grafana = {
        # replace this with a Secret/KeyVault/KeyVault-backed value in prod
        adminPassword = "CHANGEME-Use-Secret-Manager"
        service       = { type = "LoadBalancer" }
      }
      prometheus = {
        prometheusSpec = { retention = "15d" }
      }
    })
  ]

  depends_on = [azurerm_kubernetes_cluster.aks]
}
