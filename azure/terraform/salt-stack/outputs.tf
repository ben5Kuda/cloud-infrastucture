output "master_public_ip" {
  value = azurerm_public_ip.master_pip.ip_address
}

output "minion_host_public_ip" {
  value = azurerm_public_ip.minion_pip.ip_address
}

output "master_private_ip" {
  value = azurerm_network_interface.master_nic.ip_configuration[0].private_ip_address
}

output "minion_host_private_ip" {
  value = azurerm_network_interface.minion_nic.ip_configuration[0].private_ip_address
}

output "master2_private_ip" {
  value = azurerm_network_interface.master2_nic.ip_configuration[0].private_ip_address
}

output "master2_public_ip" {
  value = azurerm_public_ip.master2_pip.ip_address
}
