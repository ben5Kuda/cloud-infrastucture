output "aks_cluster_name" {
  value = azurerm_kubernetes_cluster.aks.name
}

output "aks_kube_admin_config_raw" {
  value     = azurerm_kubernetes_cluster.aks.kube_admin_config_raw
  sensitive = true
}

output "aks_kube_config" {
  value     = azurerm_kubernetes_cluster.aks.kube_config_raw
  sensitive = true
}

output "argo_loadbalancer_status" {
  value = helm_release.argocd.status
}

output "grafana_loadbalancer_status" {
  value = helm_release.kube_prometheus_stack.status
}
