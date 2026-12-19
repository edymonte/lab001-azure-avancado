variable "location" {
  description = "Região (policy MFS permite apenas eastus2 e brazilsouth)"
  type        = string
}

variable "loc_short" {
  description = "Sufixo curto da região nos nomes (ex: eus2)"
  type        = string
}

variable "env" {
  type = string
}

variable "app" {
  type = string
}

variable "vnet_cidr" {
  type = string
}

variable "subnet_cidr" {
  type = string
}

variable "vm_size" {
  type = string
}

variable "vm_zones" {
  description = "Uma VM por zona"
  type        = list(string)
}

variable "admin_username" {
  type = string
}

variable "tags" {
  description = "Inclui as tags obrigatórias da policy: Owner, Environment, CostCenter"
  type        = map(string)
}
