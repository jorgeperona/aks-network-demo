# Preparación y Ejecución Terraform

## Prerequisitos

1. Descarga de herramientas terraform desde https://developer.hashicorp.com/terraform/install

2. Az Cli: Terraform utiliza el usuario logado para contactar con la storage account donde guardara el fichero de estado.

## Instrucciones

1. Hacer login con az cli. Esta cuenta se utilizara para contactar con la storage account para el fichero de estado y el tenant/subscripción donde desplegará.

2. **versions.tf** continene la información necesaria para contactar con la storage account donde guardara el estado y la información de la subscripción donde vas a desplegar la infraestructura.

3. El fichero **terraform.tfvars** contiene las variables necesarias para el despliegue. Si ignoras el fichero deberas introducirlas a mano.

4. **variables.tf** Contiene otras variables necesarias para el despliegue de la infraestructura. Puedes parametrizar a tu gusto.

5. **aks-overlay.tf** y **aks-podsubnet.tf** contienen las variables para el despliegue de los AKS. Parametrizalas a tu gusto.

6. Las redes se despliegan utilizando un modulo que crea la VNET, Sbnet y la NSG asociada. Las NSG se crean por defecto con una regla de "Allow All". Puedes deshabilitar la creación de NSG con el parametro **enable_nsg**.

7. El **firewall** se despliega con una regla de Allow All y un Nat hacía la VM de salto **vmsharedlinux**.

8. La conexión con la VM **vmsharedlinux** se realiza mediante SSH desde tu equipo por el **puerto 8027**. El usuario y Password se definen en el fichero de Variables **variables.tf**