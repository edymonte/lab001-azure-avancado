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

variable "lb_backend_pool_id" {
  description = "Se informado, associa a NIC ao backend pool"
  type        = string
  default     = null
}

variable "install_iis" {
  type    = bool
  default = true
}
