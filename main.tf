# ---------------------------------------------------------------
# TechUStart: servidor de desarrollo Linux con Apache en Azure
# ---------------------------------------------------------------

# 1. Configuración de Terraform: se fija la versión del proveedor para que
#    una actualización futura no rompa el código.
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

# 2. Proveedor de Azure. El bloque features {} es obligatorio.
#    El id de suscripción se toma de la variable de entorno ARM_SUBSCRIPTION_ID.
provider "azurerm" {
  features {}
}

# 3. Grupo de recursos: contenedor lógico de todo lo demás.
resource "azurerm_resource_group" "rg" {
  name     = "rg-techustart-dev"
  location = var.azure_region
}

# 4. Red básica: red virtual, subred e IP pública.
resource "azurerm_virtual_network" "vnet" {
  name                = "vnet-techustart"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_subnet" "subnet" {
  name                 = "snet-techustart"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_public_ip" "ip" {
  name                = "pip-techustart"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

# 5. Grupo de seguridad de red: solo se permite el puerto 80 (HTTP) de entrada.
resource "azurerm_network_security_group" "nsg" {
  name                = "nsg-techustart"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  security_rule {
    name                       = "permitir-http-80"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

# 6. Interfaz de red: se conecta a la subred y a la IP pública.
resource "azurerm_network_interface" "nic" {
  name                = "nic-techustart"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "ipconfig-techustart"
    subnet_id                     = azurerm_subnet.subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.ip.id
  }
}

# Se asocia el grupo de seguridad a la interfaz de red.
resource "azurerm_network_interface_security_group_association" "nic_nsg" {
  network_interface_id      = azurerm_network_interface.nic.id
  network_security_group_id = azurerm_network_security_group.nsg.id
}

# 7. Máquina virtual Linux con Ubuntu Server 22.04 de Canonical.
resource "azurerm_linux_virtual_machine" "vm" {
  name                = "vm-techustart"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  size                = var.tamano_vm
  admin_username      = "azureuser"

  network_interface_ids = [azurerm_network_interface.nic.id]

  # Acceso solo por clave SSH (sin contraseña).
  disable_password_authentication = true

  admin_ssh_key {
    username   = "azureuser"
    public_key = file(pathexpand("~/.ssh/id_rsa.pub"))
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  # 8. Automatización: script Bash en Base64 que instala Apache al iniciar.
  custom_data = base64encode(<<-EOF
    #!/bin/bash
    sudo apt update && sudo apt install apache2 -y
    echo "<h1>TechUStart: servidor desplegado con Terraform</h1>" | sudo tee /var/www/html/index.html
    sudo systemctl enable --now apache2
  EOF
  )
}

# 9. Salida: dirección IP pública de la VM.
output "ip_publica_vm" {
  description = "Dirección IP pública asignada a la máquina virtual"
  value       = azurerm_public_ip.ip.ip_address
}
