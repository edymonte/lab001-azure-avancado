location = "eastus2"
env      = "prd"
app      = "movies"

vnet_cidr   = "10.10.0.0/16"
subnet_cidr = "10.10.1.0/24"

vm_size        = "Standard_D2s_v7"
vm_zones       = ["1", "2"] # prd: alta disponibilidade entre zonas
admin_username = "azureadmin"

# TAGS: pares chave/valor aplicados em TODOS os recursos (via var.tags -> cada módulo -> cada recurso).
# São a base da análise de custos: no Azure, Cost Management > Cost analysis > Group by "Tag"
# (ex: lab = lab001) mostra quanto cada lab/ambiente gastou. Tag NÃO é herdada do Resource Group
# automaticamente; por isso o Terraform repassa explicitamente a cada recurso.
# Obrigatórias pela policy MFS: Owner, Environment, CostCenter. As demais são nossas.
# Para incluir tag nova (ex: disciplina), basta adicionar uma linha aqui.
tags = {
  Owner       = "edymonte"
  Environment = "prd"
  CostCenter  = "lab"
  lab         = "lab001"
  managed     = "terraform"
}
