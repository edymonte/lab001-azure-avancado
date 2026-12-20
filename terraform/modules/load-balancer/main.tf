# load-balancer module. Traffic flow:
#   Internet -> public IP -> frontend (fe-public) -> rule -> backend pool (VMs)
#   The probe (health check) takes a VM out of rotation when it does not answer on the port.
# Standard public IP: always static and zone-redundant (zones 1,2,3).
resource "azurerm_public_ip" "this" {
  name                = var.pip_name
  resource_group_name = var.resource_group_name
  location            = var.location
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1", "2", "3"]
  tags                = var.tags
}

resource "azurerm_lb" "this" {
  name                = var.lb_name
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = "Standard"
  tags                = var.tags

  frontend_ip_configuration {
    name                 = "fe-public"
    public_ip_address_id = azurerm_public_ip.this.id
  }
}

# Backend pool: the target group. The VM NICs attach to it (windows-vm module).
resource "azurerm_lb_backend_address_pool" "this" {
  name            = "be-vms"
  loadbalancer_id = azurerm_lb.this.id
}

# TCP probe: the LB tries to open a connection on the port; with no answer the VM leaves the rotation
# (this is what makes failover work when a VM is shut down).
resource "azurerm_lb_probe" "this" {
  name            = "probe-tcp-${var.port}"
  loadbalancer_id = azurerm_lb.this.id
  protocol        = "Tcp"
  port            = var.port
}

# Rule: what arrives at the frontend on port X is distributed to the backend pool on port X.
# disable_outbound_snat = true: internet egress is handled by the outbound rule below.
resource "azurerm_lb_rule" "this" {
  name                           = "rule-tcp-${var.port}"
  loadbalancer_id                = azurerm_lb.this.id
  protocol                       = "Tcp"
  frontend_port                  = var.port
  backend_port                   = var.port
  frontend_ip_configuration_name = "fe-public"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.this.id]
  probe_id                       = azurerm_lb_probe.this.id
  disable_outbound_snat          = true
}

# A Standard LB gives no implicit egress; this explicit rule provides it for the backend.
resource "azurerm_lb_outbound_rule" "this" {
  name                    = "outbound"
  loadbalancer_id         = azurerm_lb.this.id
  protocol                = "All"
  backend_address_pool_id = azurerm_lb_backend_address_pool.this.id

  frontend_ip_configuration {
    name = "fe-public"
  }
}
