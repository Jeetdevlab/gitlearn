# Declare Variables--
variable "varfix" {
  default = "aircraft"
}
# Resource Group Name----

resource "azurerm_resource_group" "air" {
  name     = "${var.varfix}-resources"
  location = "central india"
}
# Create Virtual Network ------
resource "azurerm_virtual_network" "main" {
  name                = "${var.varfix}-network"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.air.location
  resource_group_name = azurerm_resource_group.air.name
}
# create Subnet----
resource "azurerm_subnet" "frontend" {
  name                 = "frontend_Subnet"
  resource_group_name  = azurerm_resource_group.air.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_subnet" "backend" {
  name                 = "backend_Subnet"
  resource_group_name  = azurerm_resource_group.air.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["10.0.2.0/24"]
}
# create NIC------
resource "azurerm_network_interface" "frontendintf" {
  name                = "${var.varfix}-nic"
  location            = azurerm_resource_group.air.location
  resource_group_name = azurerm_resource_group.air.name

  ip_configuration {
    name                          = "testconfiguration"
    subnet_id                     = azurerm_subnet.frontend.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_network_interface" "backendintf" {
  name                = "${var.varfix}-nic"
  location            = azurerm_resource_group.air.location
  resource_group_name = azurerm_resource_group.air.name

  ip_configuration {
    name                          = "testconfiguration"
    subnet_id                     = azurerm_subnet.backend.id
    private_ip_address_allocation = "Dynamic"
  }
}


#create Virtual Machine

resource "azurerm_virtual_machine" "mainfrontend" {
  name                  = "aircraft-frontend-vm"
  location              = azurerm_resource_group.air.location
  resource_group_name   = azurerm_resource_group.air.name
  network_interface_ids = [azurerm_network_interface.frontendintf.id]
  vm_size               = "Standard_DC1ds_v3"

  # Uncomment this line to delete the OS disk automatically when deleting the VM
  delete_os_disk_on_termination = true

  # Uncomment this line to delete the data disks automatically when deleting the VM
  delete_data_disks_on_termination = true

  storage_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
  storage_os_disk {
    name              = "myosdisk1"
    caching           = "ReadWrite"
    create_option     = "FromImage"
    managed_disk_type = "Standard_LRS"
  }
  os_profile {
    computer_name  = "hostname"
    admin_username = "testadmin"
    admin_password = "Password1234!"
  }
  os_profile_linux_config {
    disable_password_authentication = false
  }
  tags = {
    environment = "staging"
  }
}

resource "azurerm_virtual_machine" "mainbackend" {
  name                  = "aircraft-backend-vm"
  location              = azurerm_resource_group.air.location
  resource_group_name   = azurerm_resource_group.air.name
  network_interface_ids = [azurerm_network_interface.backendintf.id]
  vm_size               = "Standard_DC1ds_v3"

  # Uncomment this line to delete the OS disk automatically when deleting the VM
   delete_os_disk_on_termination = true

  # Uncomment this line to delete the data disks automatically when deleting the VM
  delete_data_disks_on_termination = true

  storage_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
  storage_os_disk {
    name              = "myosdisk1"
    caching           = "ReadWrite"
    create_option     = "FromImage"
    managed_disk_type = "Standard_LRS"
  }
  os_profile {
    computer_name  = "hostname"
    admin_username = "testadmin"
    admin_password = "Password1234!"
  }
  os_profile_linux_config {
    disable_password_authentication = false
  }
  tags = {
    environment = "staging"
  }
}
