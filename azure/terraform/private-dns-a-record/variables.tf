variable "subscription_id" {
  type        = string
  description = "Azure subscription id (used for clarity / optionally by external modules)."
  default     = ""
}

variable "resource_group_name" {
  type        = string
  description = "Resource group containing (or to contain) the DNS zone."
  default     = "dzs-dns-rg"
}

variable "create_zone" {
  type        = bool
  description = "Whether to create the DNS zone in Azure. If false, Terraform will assume the zone already exists."
  default     = false
}

variable "zone_name" {
  type        = string
  description = "DNS zone name (example.com)."
  default     = "dayzerosolutionsafrica.com"
}

variable "record_name" {
  type        = string
  description = "Subdomain name to create (e.g. 'api' for api.example.com). Use '@' or empty string for apex."
  default     = "api"
}

variable "ttl" {
  type        = number
  description = "TTL for DNS record"
  default     = 300
}

variable "lb_ip" {
  type        = string
  description = "LoadBalancer IP for A record. If set, an A-record will be created. Leave empty to use lb_hostname instead."
  default     = ""
}

variable "lb_hostname" {
  type        = string
  description = "LoadBalancer hostname for CNAME record (e.g. mylb.westeurope.cloudapp.azure.com). If set and lb_ip is empty, a CNAME will be created."
  default     = ""
}

# Optional: if you want terraform to read the ingress svc from the cluster, set these and use the commented block in main.tf
variable "kubeconfig_path" {
  type        = string
  description = "(Optional) Path to kubeconfig for the Kubernetes provider if you want TF to auto-discover the LB IP from a service."
  default     = ""
}

variable "kube_context" {
  type        = string
  description = "(Optional) Kubernetes context to use when reading service."
  default     = ""
}

# Optional: service discovery variables (if using kubernetes provider)
variable "ingress_namespace" {
  type        = string
  description = "Kubernetes namespace containing the ingress controller service (if using discovery)."
  default     = "ingress-nginx"
}

variable "ingress_service_name" {
  type        = string
  description = "Kubernetes service name of the ingress controller (if using discovery)."
  default     = "ingress-nginx-controller"
}
