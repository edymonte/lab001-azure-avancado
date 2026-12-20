locals {
  sfx = "${var.loc_short}-001"
}

resource "random_string" "suffix" {
  length  = 4
  upper   = false
  special = false
}

resource "random_password" "pg" {
  length           = 24
  special          = true
  override_special = "!#$%*-_"
}

resource "azurerm_resource_group" "this" {
  name     = "rg-app-sonar-${var.env}-001"
  location = var.location
  tags     = var.tags
}

resource "azurerm_log_analytics_workspace" "this" {
  name                = "law-sonar-${var.env}-${local.sfx}"
  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = var.tags
}

# --- PostgreSQL Flexible Server (banco do SonarQube) ---
resource "azurerm_postgresql_flexible_server" "this" {
  name                          = "psql-sonar-${var.env}-${var.loc_short}-${random_string.suffix.result}"
  resource_group_name           = azurerm_resource_group.this.name
  location                      = var.location
  version                       = "16"
  administrator_login           = "sonaradmin"
  administrator_password        = random_password.pg.result
  sku_name                      = var.pg_sku
  storage_mb                    = 32768
  backup_retention_days         = 7
  public_network_access_enabled = true
  tags                          = var.tags

  lifecycle {
    ignore_changes = [zone, high_availability[0].standby_availability_zone]
  }
}

resource "azurerm_postgresql_flexible_server_database" "sonar" {
  name      = "sonarqube"
  server_id = azurerm_postgresql_flexible_server.this.id
  charset   = "UTF8"
  collation = "en_US.utf8"
}

# 0.0.0.0 = permite serviços do Azure (Container Apps) acessarem o servidor
resource "azurerm_postgresql_flexible_server_firewall_rule" "azure" {
  name             = "allow-azure-services"
  server_id        = azurerm_postgresql_flexible_server.this.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "0.0.0.0"
}

# --- Container Apps ---
resource "azurerm_container_app_environment" "this" {
  name                       = "cae-sonar-${var.env}-${local.sfx}"
  resource_group_name        = azurerm_resource_group.this.name
  location                   = var.location
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id
  tags                       = var.tags
}

resource "azurerm_container_app" "sonar" {
  name                         = "ca-sonar-${var.env}-${local.sfx}"
  resource_group_name          = azurerm_resource_group.this.name
  container_app_environment_id = azurerm_container_app_environment.this.id
  revision_mode                = "Single"
  tags                         = var.tags

  secret {
    name  = "db-password"
    value = random_password.pg.result
  }

  ingress {
    external_enabled = true
    target_port      = 9000
    transport        = "auto"

    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }

  template {
    min_replicas = 1
    max_replicas = 1

    container {
      name   = "sonarqube"
      image  = var.sonar_image
      cpu    = var.sonar_cpu
      memory = var.sonar_memory

      env {
        name  = "SONAR_JDBC_URL"
        value = "jdbc:postgresql://${azurerm_postgresql_flexible_server.this.fqdn}:5432/${azurerm_postgresql_flexible_server_database.sonar.name}?sslmode=require"
      }
      env {
        name  = "SONAR_JDBC_USERNAME"
        value = azurerm_postgresql_flexible_server.this.administrator_login
      }
      env {
        name        = "SONAR_JDBC_PASSWORD"
        secret_name = "db-password"
      }
      # Container Apps não permite ajustar vm.max_map_count; o Elasticsearch embutido roda sem mmap
      env {
        name  = "SONAR_SEARCH_JAVAADDITIONALOPTS"
        value = "-Dnode.store.allow_mmap=false"
      }

      startup_probe {
        transport               = "HTTP"
        port                    = 9000
        path                    = "/api/system/status"
        initial_delay           = 30
        interval_seconds        = 10
        failure_count_threshold = 30
        timeout                 = 5
      }
    }
  }

  depends_on = [azurerm_postgresql_flexible_server_firewall_rule.azure]
}
