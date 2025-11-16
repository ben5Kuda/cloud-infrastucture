output "zone_name" {
  description = "DNS zone managed by this config"
  value       = azurerm_dns_zone.public.name
}

output "web_fqdn" {
  description = "FQDN for the web UI"
  value       = "web.${azurerm_dns_zone.public.name}"
}

output "api_fqdn" {
  description = "FQDN for the API"
  value       = "api.${azurerm_dns_zone.public.name}"
}

output "ingress_lb_ip" {
  description = "Load balancer IP used for A records"
  value       = var.load_balancer_ip
}

output "azure_dns_nameservers" {
  description = "Azure DNS nameservers for the public zone (set these at your registrar)"
  value       = azurerm_dns_zone.public.name_servers
}

output "apex_fqdn" {
  description = "Apex FQDN (if create_apex=true)"
  value       = var.create_apex ? azurerm_dns_zone.public.name : ""
}
