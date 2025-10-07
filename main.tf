resource "azurerm_resource_group" "sahil" {
  name     = "sahil-resources"
  location = "West Europe"
}

resource "azurerm_virtual_network" "sahil" {
  name                = "sahil-network"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.sahil.location
  resource_group_name = azurerm_resource_group.sahil.name
}

resource "azurerm_subnet" "sahil" {
  name                 = "internal"
  resource_group_name  = azurerm_resource_group.sahil.name
  virtual_network_name = azurerm_virtual_network.sahil.name
  address_prefixes     = ["10.0.2.0/24"]
}

resource "azurerm_network_interface" "sahil" {
  name                = "sahil-nic"
  location            = azurerm_resource_group.sahil.location
  resource_group_name = azurerm_resource_group.sahil.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.sahil.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "sahil" {
  name                = "sahil-machine"
  resource_group_name = azurerm_resource_group.sahil.name
  location            = azurerm_resource_group.sahil.location
  size                = "Standard_F2"
  admin_username      = "adminuser"
  network_interface_ids = [
    azurerm_network_interface.sahil.id,
  ]

  admin_ssh_key {
    username   = "adminuser"
    public_key = file("~/.ssh/id_rsa.pub")
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}