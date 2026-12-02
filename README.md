# TechUStart: servidor de desarrollo en Azure con Terraform

Código de infraestructura como código que crea en Azure una máquina virtual Linux (Ubuntu Server 22.04) con Apache instalado automáticamente y acceso web por el puerto 80.

## Recursos que crea

| Recurso | Nombre |
|---|---|
| Grupo de recursos | `rg-techustart-dev` |
| Red virtual / Subred | `vnet-techustart` / `snet-techustart` |
| IP pública (estática, SKU Standard) | `pip-techustart` |
| Grupo de seguridad (solo puerto 80 de entrada) | `nsg-techustart` |
| Interfaz de red | `nic-techustart` |
| Máquina virtual Linux | `vm-techustart` |

## Archivos

- `variables.tf`: variables `azure_region` (`eastus`) y `tamano_vm` (`Standard_B1s`).
- `main.tf`: bloque `terraform` con proveedor `azurerm ~> 4.0`, proveedor, recursos y salida `ip_publica_vm`.

## Requisitos

- [Terraform](https://developer.hashicorp.com/terraform/install) 1.5 o superior
- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli) con sesión iniciada
- Una clave SSH pública en `~/.ssh/id_rsa.pub`

## Uso

```powershell
ssh-keygen -t rsa -b 4096          # solo si aún no tienes clave
az login
$env:ARM_SUBSCRIPTION_ID = (az account show --query id -o tsv)

terraform init
terraform validate
terraform plan
terraform apply
```

Al terminar, la terminal muestra `ip_publica_vm`. Abre `http://<esa-ip>` en el navegador (Apache puede tardar uno o dos minutos en instalarse).

Para eliminar todo y evitar costos:

```powershell
terraform destroy
```

## Notas

- La versión del proveedor está fijada con `~> 4.0`, de modo que solo aceptará actualizaciones menores de la serie 4.x y no cambios que rompan la configuración.
- Por requisito del enunciado, el grupo de seguridad solo abre el puerto 80; por eso no hay acceso SSH desde internet.
- `custom_data` recibe el script Bash codificado con `base64encode()`, y se ejecuta una sola vez en el primer arranque.
- Si `eastus` no tiene capacidad para `Standard_B1s`, ejecuta `terraform apply -var="azure_region=eastus2"`.
