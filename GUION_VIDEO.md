# Guion del video (máx. 5 min) – Terraform + Azure

Lo que va en **negrita** es lo que dices; los bloques de código son lo que escribes o muestras. Tiempos aproximados: total 4:45 para dejar margen.

## Antes de grabar (hazlo una vez, fuera de cámara)

```powershell
winget install Hashicorp.Terraform
winget install Microsoft.AzureCLI
ssh-keygen -t rsa -b 4096
az login
$env:ARM_SUBSCRIPTION_ID = (az account show --query id -o tsv)
cd C:\Repositorios\IAII\TerraformAzureTechUStart
terraform init
```

Deja abiertos: VS Code con `variables.tf` y `main.tf`, la terminal en la carpeta del proyecto con la fuente grande, y el navegador en una pestaña vacía. Cierra notificaciones. En Teams: Reunión nueva → Compartir pantalla (pantalla completa) → Grabar.

---

## 0:00 – 0:25 · Presentación

**"Hola, soy Pablo Criollo Escobar. En este video muestro la tarea individual de DevOps: automatizar con Terraform la creación de un servidor de desarrollo para TechUStart en Azure. Se crea una máquina virtual Linux con Apache y acceso web por el puerto 80, y la configuración está pensada para que no se rompa con actualizaciones futuras."**

## 0:25 – 0:45 · `variables.tf`

*(Muestra variables.tf)*

**"En variables.tf defino dos variables de tipo texto: azure_region, con valor por defecto eastus, y tamano_vm, con Standard_B1s, que es el tamaño económico de la capa gratuita. Así puedo cambiar región o tamaño sin tocar el código principal."**

## 0:45 – 2:00 · `main.tf` (recorre de arriba hacia abajo)

*(Muestra main.tf y baja despacio)*

**"En main.tf, lo primero es el bloque terraform. Aquí fijo el proveedor azurerm en la versión `~> 4.0`. Esto permite actualizaciones menores de la serie 4 pero bloquea saltos a una versión mayor, y eso evita que el script se rompa por cambios automáticos de internet."**

**"Luego el provider azurerm con el bloque features vacío, que es obligatorio. Después el grupo de recursos, el contenedor lógico de todo."**

**"La red básica: una red virtual, una subred y una IP pública estática."**

**"El grupo de seguridad de red tiene una sola regla: permite tráfico entrante TCP únicamente por el puerto 80, HTTP. Se asocia a la interfaz de red, que a su vez se conecta a la subred y a la IP pública."**

**"La máquina virtual es Linux con imagen Ubuntu Server 22.04 de Canonical. El tamaño sale de mi variable tamano_vm, y el acceso es por clave SSH, sin contraseña."**

*(Detente en `custom_data`)*

**"Aquí está la automatización. En custom_data paso un script Bash codificado en Base64 con la función base64encode. Cuando la máquina enciende por primera vez, ejecuta `sudo apt update && sudo apt install apache2 -y` y deja Apache funcionando."**

*(Baja al final)*

**"Por último, un output que imprime la IP pública de la máquina."**

## 2:00 – 2:40 · `init`, `validate` y `plan`

```powershell
terraform init
terraform validate
terraform plan
```

**"Terraform init descarga el proveedor en la versión que fijé. Validate confirma que la sintaxis es correcta, y plan me muestra lo que va a crear: ocho recursos."**

*(Deja visible la línea "Plan: 8 to add, 0 to change, 0 to destroy")*

## 2:40 – 3:50 · `apply` (mientras espera, explica)

```powershell
terraform apply -auto-approve
```

**"Ahora aplico. Terraform crea los recursos en orden de dependencias: primero el grupo de recursos, luego la red, la IP y el grupo de seguridad, después la interfaz de red y por último la máquina virtual. Mientras Azure la crea, recuerdo que el script de custom_data corre con cloud-init en el primer arranque y por eso Apache se instala solo."**

*(Si tarda, di una sola vez:)* **"Azure suele tardar uno o dos minutos en crear la máquina."**

## 3:50 – 4:25 · Resultado

*(Cuando termine, señala el output `ip_publica_vm = "x.x.x.x"`)*

**"Terraform termina y el output me imprime la IP pública asignada. La copio y la abro en el navegador."**

*(Pega `http://x.x.x.x` en el navegador y recarga si hace falta; si aún no carga, espera 20–30 s: Apache sigue instalándose)*

**"Aquí está la página de Apache respondiendo por el puerto 80, creada totalmente con código."**

## 4:25 – 4:45 · Cierre

**"En resumen: con variables, versión del proveedor bloqueada, red, seguridad con solo el puerto 80, una VM Ubuntu y un script de arranque, el servidor queda reproducible y seguro. El código está en el repositorio cuyo enlace dejo en la entrega. Gracias."**

*(Detén la grabación. Después de detenerla, limpia para no generar costos:)*

```powershell
terraform destroy -auto-approve
```

---

## Si algo falla en la grabación

- **La página no carga**: espera 30 s y recarga; Apache tarda en instalarse. Si pasa de 2 min, di "puede tardar un poco más" y muestra el output de la IP como evidencia.
- **Error de capacidad en eastus** ("SkuNotAvailable"): ejecuta `terraform apply -auto-approve -var="azure_region=eastus2"` y menciona que por eso existe la variable.
- **El apply se alarga y el video pasaría de 5 min**: graba el apply antes (sin cámara), déjalo corriendo, y en el video muestra `terraform output` y la página; di "ya lo había aplicado para ahorrar tiempo".
- **No puedes entrar por SSH**: es normal, el enunciado pide abrir únicamente el puerto 80.
