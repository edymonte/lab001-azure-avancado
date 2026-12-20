# Variables of the network module (the root passes all of them in the `module "network"` block).
# `{ type = string }` on one line is the compact way to declare a variable without a description.
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "vnet_name" { type = string }
variable "subnet_name" { type = string }
variable "nsg_name" { type = string }
variable "vnet_cidr" { type = string }
variable "subnet_cidr" { type = string }
variable "tags" { type = map(string) }

variable "inbound_ports" {
  description = "TCP ports allowed from the Internet"
  type        = list(number)
  default     = [80]
}
