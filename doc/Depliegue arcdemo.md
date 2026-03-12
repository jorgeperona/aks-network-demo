# Despliegue de ARC Demo
Este documento describe los pasos para desplegar la demo de ARC en un cluster AKS. Se asume que el cluster ya ha sido creado y los Gateways ya han sido desplegados.

Los ficheros de despliegue se encuentran en la carpeta **k8s/arcdemo**. Para desplegar la demo, seguir los siguientes pasos:

1. Ejecutar el fichero **01-deploy-arcdemo.yaml** para desplegar los recursos de la demo. Este fichero crea un namespace llamado **arcdemo** y despliega una aplicación de ejemplo en ese namespace.
La aplicación contiene un **deployment** con dos instancias de la aplicación y un **Service** donde exponemos la aplicación en el puerto **8010**. El pod levanta un contenedor con una aplicación de ejemplo que responde a las peticiones **HTTP por el puerto 8080** con un mensaje que incluye el nombre del pod y el namespace.

2. Los ficheros **arcdemo-http-external.yaml** y **arcdemo-http-internal.yaml** crean dos **HTTPRoute**, uno lo asociara al **Gateway externo** y el otro al **Gateway interno**. Ambos HTTPRoute enrutan el tráfico al **Service** de la aplicación desplegada en el paso anterior **(puerto 8010)**.

> El encargado del cifrado TLS es el **Gateway** interno/externo junto a la **SecretProviderClass** que creamos en el proceso de despliegue del Gateway. Esto por lo que el HTTPRoute asociado al Gateway no tiene que tener ninguna anotación especial para el TLS.

## Acceso a la aplicación

Para acceder a la aplicación deberas de registrar el hostname que hayas utilizado en el certificado (por ejemplo, **app.midominio.com**) en tu fichero **hosts** apuntando a la IP del Gateway (externo o interno). Te puedes crear tambien un dominio interno y otro externo para asi poder probar ambos gateways.

> Ten en cuenta que para acceder a la IP Interna necesitaras utilizar una conexión dentro de la red. En este laboratorio se ha utilizado una máquina virtual dentro de la misma red que el cluster AKS. Aunque tambien podrías levantar un VPN Gateway y conectarte a la red desde tu máquina local.

Otra opción para probar el acceso a la IP interna es el uso del application Gateway desplegado en el laboraorio. Para ello, deberas de registrar el hostname apuntando a la IP del Application Gateway (en lugar del gateway del AKS) y crear una regla de enrutamiento que apunte a la IP del Gateway interno.

> ⚠️ En un entorno productivo normal, nunca se expondría la IP publica del cluster AKS a través de un DNS público, sino que se haría a través de un Application Gateway o similar que actuaría como punto de entrada a la red y que se encargaría de enrutar el tráfico al Gateway interno del cluster AKS.