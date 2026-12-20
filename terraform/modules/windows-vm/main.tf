# windows-vm module: one Windows VM + NIC (+ optional IIS). Called with for_each from the root.
# NIC = virtual network card; it is the NIC (not the VM) that joins the LB backend pool.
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

# `count` as an "if": 1 = create, 0 = do not create. Here the LB association only exists if attach_to_lb = true.
# It uses a bool variable (known at plan time) instead of testing the pool ID, which is still "unknown"
# before apply - count does not accept an unknown value (this was the error fixed in commit 0809bfb).
resource "azurerm_network_interface_backend_address_pool_association" "this" {
  count                   = var.attach_to_lb ? 1 : 0
  network_interface_id    = azurerm_network_interface.this.id
  ip_configuration_name   = "ipconfig1"
  backend_address_pool_id = var.lb_backend_pool_id
}

# `zone` pins the VM to an availability zone (separate physical datacenter) -> high availability.
# Premium_LRS disk (SSD). The "latest" Windows Server 2025 image is resolved at creation time.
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
    sku       = "2025-datacenter-azure-edition"
    version   = "latest"
  }
}

# Per-VM bootstrap (CustomScriptExtension runs a PowerShell command on the VM after creation):
#   1) IIS (Web-Server) + management tools (IIS Manager console)
#   2) IIS URL Rewrite module (MSI downloaded from Microsoft; internet access comes from the LB outbound rule)
#   3) a page that shows the hostname -> validates the balancing across zones
# TODO: step 3 of the course (deploy the application) is still pending.
resource "azurerm_virtual_machine_extension" "iis" {
  count                      = var.install_iis ? 1 : 0
  name                       = "iis"
  virtual_machine_id         = azurerm_windows_virtual_machine.this.id
  publisher                  = "Microsoft.Compute"
  type                       = "CustomScriptExtension"
  type_handler_version       = "1.10"
  auto_upgrade_minor_version = true

  settings = jsonencode({
    commandToExecute = "powershell -ExecutionPolicy Unrestricted -Command \"$ErrorActionPreference='Stop'; Install-WindowsFeature -Name Web-Server -IncludeManagementTools; $m='C:\\Windows\\Temp\\rewrite.msi'; Invoke-WebRequest -UseBasicParsing -Uri 'https://download.microsoft.com/download/1/2/8/128E2E22-C1B9-44A4-BE2A-5859ED1D4592/rewrite_amd64_en-US.msi' -OutFile $m; Start-Process msiexec.exe -ArgumentList '/i',$m,'/qn','/norestart' -Wait; Set-Content C:\\inetpub\\wwwroot\\iisstart.htm ('<h1>' + $env:COMPUTERNAME + '</h1>')\""
  })
}
