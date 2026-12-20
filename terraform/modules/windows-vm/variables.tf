# Variáveis do módulo windows-vm.
# sensitive = true em admin_password evita exibir a senha no plan/apply.
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "vm_name" { type = string }
variable "computer_name" { type = string }
variable "nic_name" { type = string }
variable "subnet_id" { type = string }
variable "zone" { type = string }
variable "size" { type = string }
variable "admin_username" { type = string }
variable "tags" { type = map(string) }

variable "admin_password" {
  type      = string
  sensitive = true
}

variable "attach_to_lb" {
  description = "Associa a NIC ao backend pool (valor conhecido no plan; o ID do pool pode ser unknown)"
  type        = bool
  default     = false
}

variable "lb_backend_pool_id" {
  description = "ID do backend pool (usado quando attach_to_lb = true)"
  type        = string
  default     = null
}

variable "install_iis" {
  type    = bool
  default = true
}
