# Configuración Application Gateway

Application Gateway es un balanceador de carga a nivel de aplicación que se utiliza para enrutar el tráfico a las aplicaciones web. En este laboratorio, se ha desplegado un Application Gateway para enrutar el tráfico a la IP interna del cluster AKS.

El Application Gateway se configura desde el terraform **application-gateway-waf.tf**. Solo deberas de cambiar el valos del dominio de entrada en el listener así como el nombre del certificado.

