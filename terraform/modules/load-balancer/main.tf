# Módulo load-balancer. Fluxo do tráfego:
#   Internet -> IP público -> frontend (fe-public) -> regra (rule) -> backend pool (VMs)
#   O probe (health check) tira do rodízio a VM que não responder na porta.
# IP público Standard: sempre estático e zone-redundant (zones 1,2,3).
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

# Backend pool: grupo de destino. As NICs das VMs se associam a ele (módulo windows-vm).
resource "azurerm_lb_backend_address_pool" "this" {
  name            = "be-vms"
  loadbalancer_id = azurerm_lb.this.id
}

# Probe TCP: o LB tenta abrir conexão na porta; sem resposta, a VM sai do balanceamento
# (é isso que valida o failover quando uma VM é desligada).
resource "azurerm_lb_probe" "this" {
  name            = "probe-tcp-${var.port}"
  loadbalancer_id = azurerm_lb.this.id
  protocol        = "Tcp"
  port            = var.port
}

# Regra: o que chega no frontend na porta X é distribuído ao backend pool na porta X.
# disable_outbound_snat = true: a saída para a internet é tratada pela outbound rule abaixo.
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

# Standard LB não dá saída implícita; regra explícita para o backend.
resource "azurerm_lb_outbound_rule" "this" {
  name                    = "outbound"
  loadbalancer_id         = azurerm_lb.this.id
  protocol                = "All"
  backend_address_pool_id = azurerm_lb_backend_address_pool.this.id

  frontend_ip_configuration {
    name = "fe-public"
  }
}
