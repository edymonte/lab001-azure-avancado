# network module: private network + firewall.
# VNet = virtual network (address space); Subnet = slice of the VNet where the NICs live;
# NSG = list of allow/deny traffic rules, applied to the subnet (association at the end).
resource "azurerm_virtual_network" "this" {
  name                = var.vnet_name
  resource_group_name = var.resource_group_name
  location            = var.location
  address_space       = [var.vnet_cidr]
  tags                = var.tags
}

resource "azurerm_subnet" "this" {
  name                 = var.subnet_name
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = [var.subnet_cidr]
}

resource "azurerm_network_security_group" "this" {
  name                = var.nsg_name
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags
}

# One inbound rule per port. `for_each` needs a set/map of strings, so the list of numbers
# becomes a set of strings (toset + tostring). each.key = the port.
# priority: lower number = evaluated first (100, 101, ...). index() gives the port position in the list.
resource "azurerm_network_security_rule" "inbound" {
  for_each                    = toset([for p in var.inbound_ports : tostring(p)])
  name                        = "allow-tcp-${each.key}-internet"
  priority                    = 100 + index(var.inbound_ports, tonumber(each.key))
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = each.key
  source_address_prefix       = "Internet"
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.this.name
}

# Attaches the NSG to the subnet: without this association the rules do nothing.
resource "azurerm_subnet_network_security_group_association" "this" {
  subnet_id                 = azurerm_subnet.this.id
  network_security_group_id = azurerm_network_security_group.this.id
}
