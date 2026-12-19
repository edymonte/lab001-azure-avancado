variable "location" {
  type    = string
  default = "uksouth"
}

variable "env" {
  type    = string
  default = "prd"
}

variable "loc_short" {
  type    = string
  default = "uks"
}

variable "app" {
  type    = string
  default = "movies"
}

variable "vnet_cidr" {
  type    = string
  default = "10.10.0.0/16"
}

variable "subnet_cidr" {
  type    = string
  default = "10.10.1.0/24"
}

variable "vm_size" {
  type    = string
  default = "Standard_D2s_v5"
}

variable "vm_zones" {
  description = "Uma VM por zona"
  type        = list(string)
  default     = ["1", "2"]
}

variable "admin_username" {
  type    = string
  default = "azureadmin"
}

variable "tags" {
  type = map(string)
  default = {
    lab     = "lab001"
    course  = "pos-azure-avancado"
    managed = "terraform"
  }
}
