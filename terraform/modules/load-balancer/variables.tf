# Variables of the load-balancer module (`port` has a default, so it is optional in the call).
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "lb_name" { type = string }
variable "pip_name" { type = string }
variable "tags" { type = map(string) }

variable "port" {
  description = "Frontend/backend/probe port (TCP)"
  type        = number
  default     = 80
}
