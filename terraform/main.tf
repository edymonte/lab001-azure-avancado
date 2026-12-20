# =============================================================================
# main.tf (módulo raiz) - lab001
# Orquestra 3 módulos: network (VNet/NSG) -> lb (Load Balancer) -> vm (VMs).
#
# CONCEITOS PARA RELEMBRAR
# - Módulo: pasta com .tf reutilizável. A raiz "chama" o módulo (bloco `module`)
#   passando variáveis; o módulo devolve valores via `output`.
# - Um valor de um módulo é lido assim: module.<nome>.<output> (ex: module.lb.backend_pool_id).
#   Isso cria uma DEPENDÊNCIA IMPLÍCITA: o Terraform cria o lb antes das VMs sozinho.
# - Convenção de nomes (taxonomia): <tipo>-<app>-<env>-<região curta>-<seq>
#   ex: vm-movies-prd-eus2-001. A região curta é derivada de `location` (ver locals).
# - Os valores por ambiente ficam em envs/<env>.tfvars (passados com -var-file).
# =============================================================================

# `locals` = variáveis internas calculadas (não vêm de fora, não são outputs).
locals {
  # Sufixo curto derivado da região (nunca digitado à mão): o nome sempre bate com o location.
  # Mapa região -> sigla. Para suportar outra região, basta adicionar uma linha aqui
  # (e na validation de var.location em variables.tf).
  region_short = {
    eastus2     = "eus2"
    brazilsouth = "brs"
  }
  # Busca no mapa pela chave (location). Se a chave não existir, o plan falha: é proposital.
  loc_short = local.region_short[var.location]
  sfx       = "${local.loc_short}-001"
}

# Resource Group: contêiner lógico de todos os recursos do lab. Destruir o RG apaga tudo.
# O nome "this" é só o identificador local do recurso no Terraform (azurerm_resource_group.this).
resource "azurerm_resource_group" "this" {
  name     = "rg-app-${var.app}-${var.env}-001"
  location = var.location
  tags     = var.tags
}

# Rede: VNet + subnet + NSG (firewall de camada 4) liberando as portas de inbound_ports.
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

# Load Balancer Standard (camada 4, TCP): IP público + backend pool + probe + regra + outbound.
# Não faz HTTPS/camada 7; para isso seria Application Gateway ou Front Door.
module "lb" {
  source              = "./modules/load-balancer"
  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  lb_name             = "lb-${var.app}-${var.env}-${local.sfx}"
  pip_name            = "pip-lb-${var.app}-${var.env}-${local.sfx}"
  port                = 80
  tags                = var.tags
}

# Senha do admin gerada pelo Terraform (provider random). Fica no state e sai como output
# `sensitive` (não aparece no log, mas está no state: por isso o state é protegido/remoto).
resource "random_password" "vm" {
  length           = 24
  special          = true
  override_special = "!#$%*-_"
}

# VMs: `for_each` cria UMA instância do módulo por item do mapa.
# O mapa é montado por uma for-expression: { "001" = "1", "002" = "2" } (chave = sequência, valor = zona).
# Dentro do módulo, each.key = "001"/"002" e each.value = zona -> 1 VM por zona de disponibilidade.
# Para escalar, basta acrescentar zonas em vm_zones no tfvars.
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

  # depends_on explícito: além da dependência implícita (backend_pool_id), garante que a
  # outbound rule do LB exista antes das VMs, pois a extensão do IIS precisa de internet.
  # outbound rule precisa existir antes do IIS (extensão usa internet)
  depends_on = [module.lb]
}
