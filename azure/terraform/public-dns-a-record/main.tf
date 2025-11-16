# locals first
locals {
  # normalized record name (not used for explicit web/api)
  record_name = trimspace(var.record_name) == "" || trimspace(var.record_name) == "@" ? "@" : trimspace(var.record_name)
}

# optionally create a resource group
resource "azurerm_resource_group" "rg" {
  count    = var.create_resource_group ? 1 : 0
  name     = var.resource_group_name
  location = var.resource_group_location
  tags = {
    managed_by = "terraform"
    project    = "dns-zone"
  }
}

# if not creating RG, reference an existing resource group
data "azurerm_resource_group" "existing" {
  count = var.create_resource_group ? 0 : 1
  name  = var.resource_group_name
}

# DNS zone (public)
resource "azurerm_dns_zone" "public" {
  name                = var.zone_name
  resource_group_name = var.create_resource_group ? azurerm_resource_group.rg[0].name : data.azurerm_resource_group.existing[0].name
  tags = {
    managed_by = "terraform"
    project    = "dns-zone"
  }
}

# Web UI A record
resource "azurerm_dns_a_record" "web" {
  name                = "web"
  zone_name           = azurerm_dns_zone.public.name
  resource_group_name = azurerm_dns_zone.public.resource_group_name
  ttl                 = var.ttl
  records             = [var.load_balancer_ip]
}

# API A record
resource "azurerm_dns_a_record" "api" {
  name                = "api"
  zone_name           = azurerm_dns_zone.public.name
  resource_group_name = azurerm_dns_zone.public.resource_group_name
  ttl                 = var.ttl
  records             = [var.load_balancer_ip]
}

# Optional: apex A record (create only if enabled)
resource "azurerm_dns_a_record" "apex" {
  count               = var.create_apex ? 1 : 0
  name                = "@" # apex
  zone_name           = azurerm_dns_zone.public.name
  resource_group_name = azurerm_dns_zone.public.resource_group_name
  ttl                 = var.ttl
  records             = [var.apex_ip]
}
