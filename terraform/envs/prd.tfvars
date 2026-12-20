location  = "eastus2"
loc_short = "eus2"
env       = "prd"
app       = "movies"

vnet_cidr   = "10.10.0.0/16"
subnet_cidr = "10.10.1.0/24"

vm_size        = "Standard_D2s_v5"
vm_zones       = ["1", "2"] # prd: alta disponibilidade entre zonas
admin_username = "azureadmin"

tags = {
  Owner       = "edymonte"
  Environment = "prd"
  CostCenter  = "lab"
  lab         = "lab001"
  managed     = "terraform"
}
