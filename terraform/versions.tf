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

  # Valores do backend vêm de -backend-config (ver workflows / scripts/bootstrap.ps1)
  backend "azurerm" {
    use_oidc         = true
    use_azuread_auth = true
    key              = "lab001.tfstate"
  }
}

provider "azurerm" {
  features {}
  use_oidc = true
  # subscription_id/tenant_id/client_id via ARM_* (env)
}
