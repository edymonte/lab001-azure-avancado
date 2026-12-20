# versions.tf - versões do Terraform/providers e configuração do backend (state remoto).
# `~> 4.0` = qualquer 4.x (>= 4.0 e < 5.0). O .terraform.lock.hcl trava a versão exata.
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

  # BACKEND: onde fica o state (tfstate), que é o "mapa" entre o código e o que existe no Azure.
  # State remoto no Storage Account permite pipeline + equipe sem perder o estado, e o container
  # usa lock (lease do blob) para evitar dois applies simultâneos.
  # use_oidc = login sem segredo (OIDC do GitHub Actions); use_azuread_auth = acessa o blob via Entra ID.
  # Partial config: resource_group/storage/container/key via -backend-config (key = lab001-<env>.tfstate)
  backend "azurerm" {
    use_oidc         = true
    use_azuread_auth = true
  }
}

# Provider azurerm: plugin que fala com a API do Azure. `features {}` é obrigatório (pode ser vazio).
provider "azurerm" {
  features {}
  use_oidc = true
  # subscription_id/tenant_id/client_id via ARM_* (env)
}
