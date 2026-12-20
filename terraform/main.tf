locals {
  # Sufixo curto derivado da região (nunca digitado à mão): o nome sempre bate com o location.
  region_short = {
    eastus2     = "eus2"
    brazilsouth = "brs"
  }
  loc_short = local.region_short[var.location]
  sfx       = "${local.loc_short}-001"
}

resource "azurerm_resource_group" "this" {
  name     = "rg-app-${var.app}-${var.env}-001"
  location = var.location
  tags     = var.tags
}

module "network" {
  source              = "./modules/network"
  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  vnet_name           = "vnet-${var.env}-${local.sfx}"
  subnet_name         = "snet-${var.env}-${local.sfx}"
  nsg_name            = "nsg-${var.env}-${local.sfx}"
  vnet_cidr           = var.vnet_cidr
  subnet_cidr         = var.subnet_cidr
  inbound_ports       = [80]
  tags                = var.tags
}

module "lb" {
  source              = "./modules/load-balancer"
  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  lb_name             = "lb-${var.app}-${var.env}-${local.sfx}"
  pip_name            = "pip-lb-${var.app}-${var.env}-${local.sfx}"
  port                = 80
  tags                = var.tags
}

resource "random_password" "vm" {
  length           = 24
  special          = true
  override_special = "!#$%*-_"
}

module "vm" {
  source   = "./modules/windows-vm"
  for_each = { for i, z in var.vm_zones : format("%03d", i + 1) => z }

  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  vm_name             = "vm-${var.app}-${var.env}-${local.loc_short}-${each.key}"
  computer_name       = "vm${var.app}${var.env}${each.key}"
  nic_name            = "nic-vm-${var.app}-${var.env}-${local.loc_short}-${each.key}"
  subnet_id           = module.network.subnet_id
  zone                = each.value
  size                = var.vm_size
  admin_username      = var.admin_username
  admin_password      = random_password.vm.result
  attach_to_lb        = true
  lb_backend_pool_id  = module.lb.backend_pool_id
  tags                = var.tags

  # outbound rule precisa existir antes do IIS (extensão usa internet)
  depends_on = [module.lb]
}
