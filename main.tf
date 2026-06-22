resource "azurerm_resource_group" "rg" {
  name = var.rg_name
  location = var.location
}

resource "azurerm_virtual_network" "vnet" {
  name = var.vnet_name
  resource_group_name = azurerm_resource_group.rg.name
  location = azurerm_resource_group.rg.location
  address_space = var.vnet_address_space

  depends_on = [ azurerm_resource_group.rg ]
}

resource "azurerm_subnet" "frontend_subnet" {
  name = var.frontend_subnet_name
  resource_group_name = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes = var.frontend_subnet_address_prefix

  depends_on = [ azurerm_virtual_network.vnet ]
}

resource "azurerm_network_security_group" "frontend_nsg" {
  name = var.frontend_nsg_name
  resource_group_name = azurerm_resource_group.rg.name
  location = azurerm_resource_group.rg.location

  security_rule{
    name                       = "Allow_SSH"
    priority                   = 200
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule{
    name                       = "Allow_HTTP"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }

  depends_on = [ azurerm_subnet.bastion_subnet ]
}

resource "azurerm_subnet_network_security_group_association" "frontend_nsg_asso" {
  subnet_id = azurerm_subnet.frontend_subnet.id
  network_security_group_id = azurerm_network_security_group.frontend_nsg.id
}

resource "azurerm_subnet" "bastion_subnet" {
  name = var.bastion_subnet_name
  resource_group_name = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes = var.bastion_subnet_address_prefix
}

resource "azurerm_public_ip" "bastion_public_ip" {
  name = var.bastion_public_ip_name
  resource_group_name = azurerm_resource_group.rg.name
  location = azurerm_resource_group.rg.location
  allocation_method = "Static"
  sku = "Standard"
}

resource "azurerm_bastion_host" "bastion_host" {
  name= var.bastion_host_name
  resource_group_name = azurerm_resource_group.rg.name
  location = azurerm_resource_group.rg.location

  ip_configuration {
    name = "Configuration"
    subnet_id = azurerm_subnet.bastion_subnet.id
    public_ip_address_id = azurerm_public_ip.bastion_public_ip.id
  }
}

resource "azurerm_network_interface" "nic1" {
  name                = var.nic1_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = var.nic1_ip_conf_name
    subnet_id                     = azurerm_subnet.frontend_subnet.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "vm1" {
  name                = var.vm1_name
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  size                = "Standard_A1_v2"
  admin_username      = var.username_vm1
  admin_password = var.vm1_password
  disable_password_authentication = false
  network_interface_ids = [
    azurerm_network_interface.nic1.id
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}

resource "azurerm_network_interface" "nic2" {
  name                = var.nic2_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = var.nic2_ip_conf_name
    subnet_id                     = azurerm_subnet.frontend_subnet.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "vm2" {
  name                = var.vm2_name
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  size                = "Standard_A1_v2"
  disable_password_authentication = false
  admin_username      = var.username_vm2
  admin_password = var.vm2_password
  network_interface_ids = [
    azurerm_network_interface.nic2.id
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}

resource "azurerm_nat_gateway" "nat" {
  name = var.nat_name
  resource_group_name = azurerm_resource_group.rg.name
  location = azurerm_resource_group.rg.location
}

resource "azurerm_public_ip" "nat_public_ip" {
  name = var.nat_public_ip_name
  resource_group_name = azurerm_resource_group.rg.name
  location = azurerm_resource_group.rg.location
  allocation_method = "Static"
  sku = "Standard"
}

resource "azurerm_nat_gateway_public_ip_association" "nat_public_ip_asso" {
  nat_gateway_id = azurerm_nat_gateway.nat.id
  public_ip_address_id = azurerm_public_ip.nat_public_ip.id
}

resource "azurerm_subnet_nat_gateway_association" "subnet_nat_asso" {
  subnet_id = azurerm_subnet.frontend_subnet.id
  nat_gateway_id = azurerm_nat_gateway.nat.id
}

resource "azurerm_public_ip" "lb_public_ip" {
  name = var.lb_public_ip_name
  resource_group_name = azurerm_resource_group.rg.name
  location = azurerm_resource_group.rg.location
  allocation_method = "Static"
  sku = "Standard"
}

resource "azurerm_lb" "load_balancer" {
  name=var.loadbalancer_name
  resource_group_name = azurerm_resource_group.rg.name
  location = azurerm_resource_group.rg.location

  frontend_ip_configuration {
    name= var.frontend_ip_conf_name
    public_ip_address_id = azurerm_public_ip.lb_public_ip.id
  }
}

resource "azurerm_lb_backend_address_pool" "bepool" {
  name = var.lb_backend_address_pool_name
  loadbalancer_id = azurerm_lb.load_balancer.id
}

resource "azurerm_lb_probe" "lb_probe" {
  name = var.lb_probe_name
  loadbalancer_id = azurerm_lb.load_balancer.id
  protocol = "Http"
  port = 80
  request_path = "/"
}

resource "azurerm_lb_rule" "lb_rule" {
  name = var.lb_rule_name
  protocol = "Tcp"
  frontend_port = 80
  backend_port = 80
  loadbalancer_id = azurerm_lb.load_balancer.id
  frontend_ip_configuration_name = var.frontend_ip_conf_name
  probe_id = azurerm_lb_probe.lb_probe.id
  backend_address_pool_ids = [ azurerm_lb_backend_address_pool.bepool.id ]
}

resource "azurerm_network_interface_backend_address_pool_association" "nic1backendpool" {
  network_interface_id    = azurerm_network_interface.nic1.id
  ip_configuration_name   = var.nic1_ip_conf_name
  backend_address_pool_id = azurerm_lb_backend_address_pool.bepool.id

  depends_on = [ azurerm_lb_backend_address_pool.bepool ]
}

resource "azurerm_network_interface_backend_address_pool_association" "nic2backendpool" {
  network_interface_id    = azurerm_network_interface.nic2.id
  ip_configuration_name   = var.nic2_ip_conf_name
  backend_address_pool_id = azurerm_lb_backend_address_pool.bepool.id

  depends_on = [ azurerm_lb_backend_address_pool.bepool ]
}