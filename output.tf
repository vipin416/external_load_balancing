output "lb_public_ip" {
  value = azurerm_public_ip.lb_public_ip.ip_address
}

output "lb_public_ip_fqdn" {
  value = azurerm_public_ip.lb_public_ip.fqdn
}

output "nat_public_ip" {
  value = azurerm_public_ip.nat_public_ip.ip_address
}

output "nat_public_ip_fqdn" {
  value = azurerm_public_ip.nat_public_ip.fqdn
}