# Módulo windows-vm: uma VM Windows + NIC (+ IIS opcional). Chamado com for_each na raiz.
# NIC = placa de rede virtual; é ela (não a VM) que entra no backend pool do LB.
resource "azurerm_network_interface" "this" {
  name                = var.nic_name
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
  }
}

# `count` como "if": 1 = cria, 0 = não cria. Aqui a associação com o LB só existe se attach_to_lb = true.
# Usa uma variável bool (conhecida no plan) em vez de testar o ID do pool, que ainda é "unknown"
# antes do apply - count não aceita valor desconhecido (foi o erro corrigido no commit 0809bfb).
resource "azurerm_network_interface_backend_address_pool_association" "this" {
  count                   = var.attach_to_lb ? 1 : 0
  network_interface_id    = azurerm_network_interface.this.id
  ip_configuration_name   = "ipconfig1"
  backend_address_pool_id = var.lb_backend_pool_id
}

# `zone` fixa a VM numa zona de disponibilidade (datacenter físico separado) -> alta disponibilidade.
# Disco Premium_LRS (SSD). A imagem "latest" do Windows Server 2022 é buscada na criação.
resource "azurerm_windows_virtual_machine" "this" {
  name                  = var.vm_name
  computer_name         = var.computer_name
  resource_group_name   = var.resource_group_name
  location              = var.location
  size                  = var.size
  zone                  = var.zone
  admin_username        = var.admin_username
  admin_password        = var.admin_password
  network_interface_ids = [azurerm_network_interface.this.id]
  tags                  = var.tags

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2022-datacenter-azure-edition"
    version   = "latest"
  }
}

# IIS com página que mostra o hostname -> valida o balanceamento entre zonas
resource "azurerm_virtual_machine_extension" "iis" {
  count                      = var.install_iis ? 1 : 0
  name                       = "iis"
  virtual_machine_id         = azurerm_windows_virtual_machine.this.id
  publisher                  = "Microsoft.Compute"
  type                       = "CustomScriptExtension"
  type_handler_version       = "1.10"
  auto_upgrade_minor_version = true

  settings = jsonencode({
    commandToExecute = "powershell -ExecutionPolicy Unrestricted -Command \"Install-WindowsFeature Web-Server; Set-Content C:\\inetpub\\wwwroot\\iisstart.htm ('<h1>' + $env:COMPUTERNAME + '</h1>')\""
  })
}
