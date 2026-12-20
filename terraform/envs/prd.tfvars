location = "eastus2"
env      = "prd"
app      = "movies"

vnet_cidr   = "10.10.0.0/16"
subnet_cidr = "10.10.1.0/24"

vm_size        = "Standard_D2s_v7"
vm_zones       = ["1", "2"] # prd: high availability across zones
admin_username = "azureadmin"

# TAGS: key/value pairs applied to EVERY resource (var.tags -> each module -> each resource).
# They are the basis of cost analysis: in Azure, Cost Management > Cost analysis > Group by "Tag"
# (e.g. lab = lab001) shows how much each lab/environment spent. Tags are NOT inherited from the
# Resource Group automatically; that is why Terraform passes them explicitly to every resource.
# Mandatory by the MFS policy: Owner, Environment, CostCenter. The others are ours.
# `ambiente` and `disciplina` follow the course taxonomy (same names used in the Azure portal lab).
# To add a new tag, just add a line here.
tags = {
  Owner       = "edymonte"
  Environment = "prd"
  CostCenter  = "lab"
  lab         = "lab001"
  managed     = "terraform"
  ambiente    = "prd"
  disciplina  = "azure-avancado"
}
