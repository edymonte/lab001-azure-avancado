variable "location" {
  description = "Região (policy MFS permite apenas eastus2 e brazilsouth)"
  type        = string
}

variable "loc_short" {
  description = "Sufixo curto da região nos nomes (ex: eus2)"
  type        = string
}

variable "env" {
  type    = string
  default = "prd"
}

variable "sonar_image" {
  description = "Imagem do SonarQube Community Build"
  type        = string
  default     = "sonarqube:community"
}

variable "sonar_cpu" {
  type    = number
  default = 2
}

variable "sonar_memory" {
  description = "Consumption suporta 2 vCPU / 4Gi por container"
  type        = string
  default     = "4Gi"
}

variable "pg_sku" {
  type    = string
  default = "B_Standard_B1ms"
}

variable "tags" {
  description = "Inclui as tags obrigatórias da policy: Owner, Environment, CostCenter"
  type        = map(string)
}
