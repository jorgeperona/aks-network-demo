# AKS Demo Lab

El siguiente repositorio se utiliza para una demo de AKS donde demostramos:

- Diferencias entre PodSubnet y Overlay
- Uso de Gateway API
- Uso de Cilium para delimitar el tráfico entre Pods

## Guión de la sesión

- Mostrar configuración de cluster
  - Integración con RBAC del cluster AKS
  - Uso de la integración con KeyVault
  - Uso de la integración con Azure Container Registry (en la misma subscripción)
  - Uso de la integración con Azure Container Registry (en otra subscripción)

- Mostrar diagramas de Red y explicar **(UbuntuDemo)**:
  - Explicar diferencias de red entre podsubnet y Overlay
  - Explicar Ingress
  - Explicar Cilium

- Demo Networking **(UbuntuDemo)**
  - Mostrar tráfico Overlay en Firewall
  - Mostrar tráfico PodSubnet en Firewall

- Demo Network Policy **(UbuntuDemo)**
  - Mostrar tráfico interno sin Network Policy (Cilium) 
  - Mostrar tráfico interno con Network Policy (Cilium)

- Demo Ingress **(ARCDemo)**
  - Desplegar Gateway API
  - Desplegar HTTPRoutes
  - Desplegar Monitorización (para ver el tráfico entrante)

## Instrucciones para la configuración de este laboratorio

Este repositorio muestra los componentes e instrucciones necesarias para poder desplegar el laboratorio

## Requisitos Previos

### Pila de conocimiento

- Conocimiento en Terraform
- Conocimiento en Kubernetes
- Conocimiento en Azure
- Un tenant y una subscripción de Azure

### Herramientas

- Azure Cli
- Terraform Cli
- Kubectl Cli

## Repositorio

1. Terraform: En este repositorio podemos encontrar todos los ficheros necesarios para desplegar la infraestructura.
2. K8s: Ficheros necesarios para finalizar la configuración de los cluster AKS.
3. Doc: Documentación complementaría

## Pasos para el despliegue y documentación complementaría.

El fichero **Diagramas AKS.drawio** continen los diagramas a alto nivel de la infraestructura. Para visualizar el diagrama es necesario descargar [draw.io](https://www.draw.io/) o utilizar la versión web.

Para cada paso/tecnología he configurado un documento para la implementación. En este punto comento un paso a paso y que documento es neceario.

1. Despliegue de la infraestructura. Para ello utilizaremos Terraform. El documento **Preparar Terraform.md** contiene el detalle. El directorio **terraform** contiene los ficheros necesarios.

2. Creación del certificado SSL y cargarlo al Key Vault. La carpeta **cert** contiene un certificado *"dummy"*. El documento **Creación Certificado con Lets Encrypt.md** o **Creación de un certificado autofirmado.md** contiene un paso a paso.

3. Configuración AKS. En este punto desplegaremos **Gateway API** y configuraremos la aplicación **ARCDemo**. Los ficheros necesarios se encuentran en k8s. Las instrucciones detalladas en el fichero **Configuración AKS.md**

4. ARC Demo es una aplicación de ejemplo que se utiliza para mostrar el tráfico entrante a través de Gateway API. Para ello, desplegaremos la aplicación y podremos monitorizar el tráfico en los Gateways. El documento **Depliegue arcdemo.md** contiene el paso a paso.

5. Para demostrar el tráfico interno entre Pods y el uso de Cilium, utilizaremos la aplicación **UbuntuDemo**. El documento **Despliegue UbuntuDemo.md** contiene el paso a paso.
