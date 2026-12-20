# Variables of the windows-vm module.
# sensitive = true on admin_password avoids showing the password in plan/apply.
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
  description = "Attaches the NIC to the backend pool (known at plan time; the pool ID may be unknown)"
  type        = bool
  default     = false
}

variable "lb_backend_pool_id" {
  description = "Backend pool ID (used when attach_to_lb = true)"
  type        = string
  default     = null
}

variable "install_iis" {
  type    = bool
  default = true
}
