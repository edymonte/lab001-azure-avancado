location  = "eastus2"
loc_short = "eus2"
env       = "hml"
app       = "movies"

vnet_cidr   = "10.20.0.0/16" # faixa distinta de prd (permite peering futuro)
subnet_cidr = "10.20.1.0/24"

vm_size        = "Standard_D2s_v5"
vm_zones       = ["1"] # hml: 1 VM para reduzir custo
admin_username = "azureadmin"

tags = {
  Owner       = "edymonte"
  Environment = "hml"
  CostCenter  = "lab"
  lab         = "lab001"
  managed     = "terraform"
}
