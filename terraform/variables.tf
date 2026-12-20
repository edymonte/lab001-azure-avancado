# variables.tf - inputs of the root module. Values come from envs/<env>.tfvars.
# A variable without a `default` is REQUIRED: if it is missing from the tfvars, the plan fails.
# `validation` rejects an invalid value BEFORE any resource is created.

variable "location" {
  description = "Region (the MFS policy only allows eastus2 and brazilsouth). The short name suffix (eus2/brs) is derived in locals in main.tf."
  type        = string

  validation {
    condition     = contains(["eastus2", "brazilsouth"], var.location)
    error_message = "location must be eastus2 or brazilsouth (MFS policy)."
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
  description = "One VM per zone"
  type        = list(string)
}

variable "admin_username" {
  type = string
}

variable "tags" {
  description = "Includes the policy-mandatory tags: Owner, Environment, CostCenter"
  type        = map(string)
}
