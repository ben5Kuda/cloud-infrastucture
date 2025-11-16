variable "subscription_id" {
   type = string
   default = ""
}

variable "tenant_id" {
   type = string
   default = "" 
}

variable "aks_resource_group" {
  description = "Resource group containing the AKS cluster"
  type        = string
  default     = "aks-rg"
}

variable "aks_cluster_name" {
  description = "AKS cluster name"
  type        = string
  default     = "prod-aks"
}

variable "lb_ip" {
  description = "Static Load Balancer IP used for the ingress controller (must already exist and match DNS)"
  type        = string
  default     = "20.50.60.70"
}

variable "ingress_namespace" {
  description = "Namespace for ingress-nginx controller"
  type        = string
  default     = "ingress-nginx"
}

variable "cert_manager_namespace" {
  description = "Namespace for cert-manager"
  type        = string
  default     = "cert-manager"
}

variable "argocd_namespace" {
  description = "Namespace where ArgoCD lives"
  type        = string
  default     = "argocd"
}

variable "load_balancer_ip" {
  description = "Static Load Balancer IP used by ingress-nginx (A records point here)."
  type        = string
  default     = "20.50.60.70"
}

