# Outputs
output "aks_endpoint" {
  value = data.azurerm_kubernetes_cluster.aks.kube_config[0].host
  sensitive = true
}

output "ingress_lb_ip" {
  value = var.lb_ip
}

output "ingress_namespace" {
  value = kubernetes_namespace.ingress_ns.metadata[0].name
}

output "cert_manager_namespace" {
  value = kubernetes_namespace.certmgr_ns.metadata[0].name
}