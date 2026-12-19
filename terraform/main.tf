locals {
  sfx = "${var.loc_short}-001"
}

resource "azurerm_resource_group" "this" {
  name     = "rg-app-${var.app}-001"
  location = var.location
  tags     = var.tags
}

# ---------- Rede ----------
resource "azurerm_virtual_network" "this" {
  name                = "vnet-${var.env}-${local.sfx}"
  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  address_space       = [var.vnet_cidr]
  tags                = var.tags
}

resource "azurerm_subnet" "this" {
  name                 = "snet-${var.env}-${local.sfx}"
  resource_group_name  = azurerm_resource_group.this.name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = [var.subnet_cidr]
}

resource "azurerm_network_security_group" "this" {
  name                = "nsg-${local.sfx}"
  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  tags                = var.tags

  security_rule {
    name                       = "allow-http-internet"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }
  # AzureLoadBalancer (probe) já é permitido pela regra default 65001.
  # Sem RDP exposto: acesso administrativo seria via Bastion (ampliação futura).
}

resource "azurerm_subnet_network_security_group_association" "this" {
  subnet_id                 = azurerm_subnet.this.id
  network_security_group_id = azurerm_network_security_group.this.id
}

# ---------- Load Balancer público ----------
resource "azurerm_public_ip" "lb" {
  name                = "pip-lb-${var.app}-${local.sfx}"
  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1", "2", "3"]
  tags                = var.tags
}

resource "azurerm_lb" "this" {
  name                = "lb-${var.app}-${local.sfx}"
  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  sku                 = "Standard"
  tags                = var.tags

  frontend_ip_configuration {
    name                 = "fe-public"
    public_ip_address_id = azurerm_public_ip.lb.id
  }
}

resource "azurerm_lb_backend_address_pool" "this" {
  name            = "be-vms"
  loadbalancer_id = azurerm_lb.this.id
}

resource "azurerm_lb_probe" "http" {
  name            = "probe-http"
  loadbalancer_id = azurerm_lb.this.id
  protocol        = "Http"
  port            = 80
  request_path    = "/"
}

resource "azurerm_lb_rule" "http" {
  name                           = "rule-http"
  loadbalancer_id                = azurerm_lb.this.id
  protocol                       = "Tcp"
  frontend_port                  = 80
  backend_port                   = 80
  frontend_ip_configuration_name = "fe-public"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.this.id]
  probe_id                       = azurerm_lb_probe.http.id
  disable_outbound_snat          = true
}

# Standard LB nega outbound implícito; regra explícita para as VMs.
resource "azurerm_lb_outbound_rule" "this" {
  name                    = "outbound"
  loadbalancer_id         = azurerm_lb.this.id
  protocol                = "All"
  backend_address_pool_id = azurerm_lb_backend_address_pool.this.id

  frontend_ip_configuration {
    name = "fe-public"
  }
}

# ---------- VMs Windows (1 por zona) ----------
resource "random_password" "vm" {
  length           = 24
  special          = true
  override_special = "!#$%*-_"
}

resource "azurerm_network_interface" "vm" {
  count               = length(var.vm_zones)
  name                = "nic-vm-${var.app}-${var.loc_short}-${format("%03d", count.index + 1)}"
  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  tags                = var.tags

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.this.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_network_interface_backend_address_pool_association" "vm" {
  count                   = length(var.vm_zones)
  network_interface_id    = azurerm_network_interface.vm[count.index].id
  ip_configuration_name   = "ipconfig1"
  backend_address_pool_id = azurerm_lb_backend_address_pool.this.id
}

resource "azurerm_windows_virtual_machine" "vm" {
  count               = length(var.vm_zones)
  name                = "vm-${var.app}-${var.loc_short}-${format("%03d", count.index + 1)}"
  computer_name       = "vmmovies${format("%03d", count.index + 1)}"
  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  size                = var.vm_size
  zone                = var.vm_zones[count.index]
  admin_username      = var.admin_username
  admin_password      = random_password.vm.result
  network_interface_ids = [
    azurerm_network_interface.vm[count.index].id
  ]
  tags = var.tags

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2022-datacenter-azure-edition"
    version   = "latest"
  }
}

# IIS com página que mostra o hostname -> valida o balanceamento entre zonas
resource "azurerm_virtual_machine_extension" "iis" {
  count                      = length(var.vm_zones)
  name                       = "iis"
  virtual_machine_id         = azurerm_windows_virtual_machine.vm[count.index].id
  publisher                  = "Microsoft.Compute"
  type                       = "CustomScriptExtension"
  type_handler_version       = "1.10"
  auto_upgrade_minor_version = true

  settings = jsonencode({
    commandToExecute = "powershell -ExecutionPolicy Unrestricted -Command \"Install-WindowsFeature Web-Server; Set-Content C:\\inetpub\\wwwroot\\iisstart.htm ('<h1>' + $env:COMPUTERNAME + '</h1>')\""
  })

  depends_on = [azurerm_lb_outbound_rule.this]
}
