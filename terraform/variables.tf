# variables.tf - entradas do módulo raiz. Os valores vêm de envs/<env>.tfvars.
# Variável sem `default` é OBRIGATÓRIA: se faltar no tfvars, o plan falha.
# `validation` barra valor inválido ANTES de criar qualquer recurso.

variable "location" {
  description = "Região (policy MFS permite apenas eastus2 e brazilsouth). O sufixo curto dos nomes (eus2/brs) é derivado em locals no main.tf."
  type        = string

  validation {
    condition     = contains(["eastus2", "brazilsouth"], var.location)
    error_message = "location deve ser eastus2 ou brazilsouth (policy MFS)."
  }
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
