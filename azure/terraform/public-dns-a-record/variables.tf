variable "subscription_id" {
  description = "Optional: Azure subscription id (leave empty to use az login / env)."
  type        = string
  default     = ""
}

variable "tenant_id" {
  description = "Optional: Azure tenant id (leave empty to use az login / env)."
  type        = string
  default     = ""
}

variable "create_resource_group" {
  description = "Create a resource group for the DNS zone. If false, the RG must already exist and be specified in resource_group_name."
  type        = bool
  default     = true
}

variable "resource_group_name" {
  description = "Name of the resource group to create or use for the DNS zone."
  type        = string
  default     = "rg-dns-dayzerosolutions"
}

variable "resource_group_location" {
  description = "Location for resource group. DNS zones are global, but RG needs a location."
  type        = string
  default     = "eastus"
}

variable "zone_name" {
  description = "DNS zone (domain) to create / manage (example: dayzerosolutionsafrica.co.za)."
  type        = string
  default     = "dayzerosolutionsafrica.co.za"
}

variable "ttl" {
  description = "TTL for DNS records."
  type        = number
  default     = 300
}

variable "load_balancer_ip" {
  description = "Load balancer IP used for A records (web/api)."
  type        = string
  default     = "20.50.60.70"
}

variable "create_apex" {
  description = "Create apex A record for the zone (true/false)."
  type        = bool
  default     = false
}

variable "apex_ip" {
  description = "IP address for apex A record if create_apex = true."
  type        = string
  default     = ""
}

variable "record_name" {
  description = "(optional) Generic record name used by the flexible A/CNAME resource. Set to \"@\" for apex or blank for none."
  type        = string
  default     = ""
}
