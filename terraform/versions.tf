# versions.tf - Terraform/provider versions and backend configuration (remote state).
# `~> 4.0` = any 4.x (>= 4.0 and < 5.0). The .terraform.lock.hcl file pins the exact version.
terraform {
  required_version = ">= 1.9"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }

  # BACKEND: where the state (tfstate) lives. The state is the "map" between the code and what exists in Azure.
  # Remote state in a Storage Account lets the pipeline and the team share it without losing it, and the
  # container uses a lock (blob lease) to prevent two simultaneous applies.
  # use_oidc = secret-less login (GitHub Actions OIDC); use_azuread_auth = access the blob through Entra ID.
  # Partial config: resource_group/storage/container/key via -backend-config (key = lab001-<env>.tfstate)
  backend "azurerm" {
    use_oidc         = true
    use_azuread_auth = true
  }
}

# azurerm provider: the plugin that talks to the Azure API. `features {}` is mandatory (it can be empty).
provider "azurerm" {
  features {}
  use_oidc = true
  # subscription_id/tenant_id/client_id via ARM_* (env)
}
