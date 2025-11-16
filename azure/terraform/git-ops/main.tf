data "azurerm_kubernetes_cluster" "aks" {
  name                = var.aks_cluster_name
  resource_group_name = var.aks_resource_group
}

# Kubernetes provider configured from AKS data (no load_config_file)
provider "kubernetes" {
  host                   = data.azurerm_kubernetes_cluster.aks.kube_config[0].host
  client_certificate     = base64decode(data.azurerm_kubernetes_cluster.aks.kube_config[0].client_certificate)
  client_key             = base64decode(data.azurerm_kubernetes_cluster.aks.kube_config[0].client_key)
  cluster_ca_certificate = base64decode(data.azurerm_kubernetes_cluster.aks.kube_config[0].cluster_ca_certificate)
  # no load_config_file here
}

# Helm provider: pass kubernetes connection as an argument object (note the '=')
provider "helm" {
  kubernetes = {
    host                   = data.azurerm_kubernetes_cluster.aks.kube_config[0].host
    client_certificate     = base64decode(data.azurerm_kubernetes_cluster.aks.kube_config[0].client_certificate)
    client_key             = base64decode(data.azurerm_kubernetes_cluster.aks.kube_config[0].client_key)
    cluster_ca_certificate = base64decode(data.azurerm_kubernetes_cluster.aks.kube_config[0].cluster_ca_certificate)
  }
}

# Create namespaces (if missing)
resource "kubernetes_namespace" "ingress_ns" {
  metadata {
    name = var.ingress_namespace
  }
}

resource "kubernetes_namespace" "certmgr_ns" {
  metadata {
    name = var.cert_manager_namespace
  }
}

resource "kubernetes_namespace" "argocd_ns" {
  metadata {
    name = var.argocd_namespace
  }
}

# Install cert-manager via Helm
resource "helm_release" "cert_manager" {
  name       = "cert-manager"
  repository = "https://charts.jetstack.io"
  chart      = "cert-manager"
  namespace  = kubernetes_namespace.certmgr_ns.metadata[0].name
  create_namespace = false
  version    = "v1.12.0" # pick a stable release available for your cluster

  values = [
    yamlencode({
      installCRDs = true
    })
  ]

  depends_on = [kubernetes_namespace.certmgr_ns]
}

# Install ingress-nginx via Helm and bind to the static LB IP
resource "helm_release" "ingress_nginx" {
  name             = "ingress-nginx"
  repository       = "https://kubernetes.github.io/ingress-nginx"
  chart            = "ingress-nginx"
  namespace        = kubernetes_namespace.ingress_ns.metadata[0].name
  create_namespace = false

  values = [
    yamlencode({
      controller = {
        service = {
          loadBalancerIP = var.load_balancer_ip
        }
      }
    })
  ]

  timeout = 600
  wait    = true

  depends_on = [
    kubernetes_namespace.ingress_ns,
    helm_release.cert_manager,    # if cert-manager must exist first
  ]
}


# (Optional) create a placeholder ServiceAccount and RoleBinding for ArgoCD (ArgoCD cluster install often done separately)
resource "kubernetes_service_account" "argocd_sa" {
  metadata {
    name      = "argocd-manager"
    namespace = kubernetes_namespace.argocd_ns.metadata[0].name
  }
}


