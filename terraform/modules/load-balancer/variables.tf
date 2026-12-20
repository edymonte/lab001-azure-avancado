# Variáveis do módulo load-balancer (`port` tem default, então é opcional na chamada).
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "lb_name" { type = string }
variable "pip_name" { type = string }
variable "tags" { type = map(string) }

variable "port" {
  description = "Porta frontend/backend/probe (TCP)"
  type        = number
  default     = 80
}
