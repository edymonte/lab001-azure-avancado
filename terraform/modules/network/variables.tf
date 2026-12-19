variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "vnet_name" { type = string }
variable "subnet_name" { type = string }
variable "nsg_name" { type = string }
variable "vnet_cidr" { type = string }
variable "subnet_cidr" { type = string }
variable "tags" { type = map(string) }

variable "inbound_ports" {
  description = "Portas TCP liberadas da Internet"
  type        = list(number)
  default     = [80]
}
