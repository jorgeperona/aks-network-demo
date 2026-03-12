# Introducción a la infraestructura de AKS 🚀

Una vez creada la infraestructura procederemos a la configuración final de AKS.

## Modelo de red

Los clusters actuales de AKS permiten desplegar dos modelos de red: **Pod Subnet y Overlay**. Ambos se basan en el modelo **Azure CNI**, pero difieren en cómo asignan direcciones IP, cómo se integran con la red corporativa y cómo exponen los objetos del cluster.

Para este laboratorio hemos desplegado dos clusters AKS utilizando estos modelos distintos, cada uno con implicaciones claras en direccionamiento, conectividad y comportamiento de los recursos dentro del cluster.

### **CNI con Pod Subnet: akslab-podsubnet-demo-sc**

Este cluster utiliza el modelo de red **Azure CNI con Pod Subnet**. En este enfoque, cada Pod recibe una dirección IP directamente desde la red virtual (VNet) donde se despliega el cluster.

- **Ventajas**
  - Los Pods tienen comunicación directa con el exterior y con otros elementos de la red sin necesidad de NAT.
  - Facilita la integración con servicios internos, firewalls, appliances o redes corporativas.
  
- **Desventajas**
  - Requiere un espacio de direccionamiento muy amplio, ya que cada Pod consume una IP de la VNet.
  - Existe riesgo de agotar el rango de IPs si el número de Pods crece rápidamente.
  - Propiedades de los objetos
  - Los Pods exponen IP reales de la VNet, visibles y enrutable desde la red corporativa.

### **CNI Overlay: akslab-overlay-demo-sc**

Este cluster utiliza el modelo de red **Azure CNI Overlay**. En este caso, los Pods se despliegan en una red virtual superpuesta (overlay) gestionada internamente por el cluster, no conectada directamente a la VNet.

- **Ventajas**
  - Solo los nodos consumen IPs de la VNet, por lo que no es necesario disponer de redes grandes.
  - Permite escalar el número de Pods sin preocuparse por el agotamiento del direccionamiento IP corporativo.
  
- **Desventajas**
  - La salida al exterior requiere NAT, lo que puede introducir latencias adicionales.
  - No es adecuado para cargas extremadamente sensibles a la latencia o que requieran visibilidad directa en la red corporativa.
  - Propiedades de los objetos
  - Los Pods utilizan IP internas del overlay, no enrutable desde la VNet y accesibles externamente solo mediante NAT o servicios expuestos.

## Network Policy

Ambos clusteres están desplegados con **Network Policy** basadas en **Cilium**, lo que nos permite controlar el tráfico entre Pods de distintas aplicaciones como si fuera un firewall distribuido. Esto reduce el impacto en seguridad y mejora el aislamiento entre workloads.

### Cilium en AKS y filtrado de red L7 con CNS

Ambos clústeres están desplegados con **Network Policy** basadas en **Cilium**, lo que nos permite controlar el tráfico entre Pods de distintas aplicaciones como si fuera un firewall distribuido. Esto reduce el impacto en seguridad y mejora el aislamiento entre workloads.

Además, **Cilium** se integra con **Azure Container Networking Services (CNS)**, que gestiona la asignación de IPs, el estado de la red y la integración con la infraestructura de Azure. Mientras Cilium aporta un dataplane basado en eBPF con mayor rendimiento y capacidades avanzadas de seguridad, CNS garantiza la coherencia con la red de Azure, la observabilidad y la gestión eficiente de recursos de red. La combinación de ambos proporciona una arquitectura de red moderna, segura y altamente escalable para AKS.

>**En un cluster AKS:**
>
> - Cilium reemplaza a Kube-proxy
> - Lass reglas iptables/ipvs no se utilizan para el tráfico de servicios
> - Todo el enrutamiento L3/L4 y el load balancing de servicios lo hace eBPF a través de Cilium

### ¿Por qué AKS adopta Cilium para reemplazar kube‑proxy?

Porque eBPF ofrece ventajas claras:

1. **Menos latencia:** No hay saltos por cadenas de iptables.
2. **Menos complejidad:** Sin miles de reglas iptables que crecen con cada Service.
3. **Mejor escalabilidad:** El rendimiento no se degrada con el número de Pods/Services.
4. **Observabilidad avanzada:** Cilium aporta Hubble, métricas L3‑L7 y trazabilidad nativa.

## Ingress

Como mecanismo de entrada utilizaremos el nuevo estándar **Gateway API**, que **reemplaza al antiguo Ingress** y define cómo debe entrar el tráfico mediante CRDs y APIs de Kubernetes. Este estándar **se apoya en un controlador**, en nuestro caso **Istio**, para interpretar esa configuración y aplicarla en los proxies que procesan el tráfico real.

> A la fecha de este documento, no existe un Addon oficial que permita instalar Gateway API directamente en AKS, aunque Microsoft planea lanzar uno en las próximas semanas.

Pero, **¿cuál es la relación entre Istio y Gateway API?**
Para resolver correctamente esta pregunta tenemos que entender que es **Istio** y **Gateway API** y qué papel juegan cada uno dentro del flujo de tráfico.

### Istio

Istio es un **service mesh** que aporta seguridad, control de tráfico y observabilidad avanzada a las comunicaciones entre servicios en Kubernetes.

Se compone de dos elementos pricipales:

- **Control Plane**: Gestiona la configuración, políticas, seguridad, certificados y reglas de tráfico.
- **Data Plane**: Ejecuta las reglas mediante proxies (Envoy) que gestionan el tráfico real entre servicios. ([Istio Architecture](https://istio.io/latest/docs/ops/deployment/architecture/))

### Gateway API

Es el estándar moderno de Kubernetes para gestionar el tráfico de entrada y salida del clúster mediante un conjunto de CRDs más potentes, expresivos y extensibles que el antiguo Ingress.

Permite definir **cómo debe fluir el tráfico** (HTTP, TCP, TLS, gRPC…) usando recursos de **Kubernetes** como:

- GatewayClass
- Gateway
- HTTPRoute

Y **delegando la implementación en un controlador** como Nginx, ***Istio***, Cilium, Traefik, Contour, etc...

### Relación entre Gateway API e Istio

**Gateway API** define la intención del enrutamiento mediante CRDs y APIs.

**Istio**, a través de su **Control Plane (istiod)**: Observa esos CRDs,valida la configuración, la interpreta y finalmente genera las reglas necesarias para los proxies del Data Plane (Ingress/Egress Gateways)

> “Gateway API no forma parte del Control Plane, pero este lo interpreta y traduce en configuraciones para los proxies del Data Plane.” ([Gateway API Concepts](https://gateway-api.sigs.k8s.io/))

**Para terminar**, aclarar que en **AKS**, para implementar **Gateway API**, **Istio** no despliega el **Data Plane (Envoy)** ya que el addon de Istio usa [**Ambient Mesh**](https://istio.io/latest/docs/ambient/): el control plane configura un dataplane basado en eBPF y proxies waypoint gestionados por AKS, sin sidecars y sin gateways manuales.

---

## Proceso de despliegue

En la carpeta **K8s** están los diferentes ficheros utilizados para finalizar la configuración del cluster en AKS y asignare diferentes permisos.

Terraform realiza las siguientes configuraciones:

1. Desplegar los dos clusters. Cada uno en una red diferente.
2. Creación Azure Container Registry (ACR).
3. Creación Key Vault
4. Asignación de permisos RBAC:
   - **Network Contributor** a **Cluster** Identity
   - **Key Vault Secrets User** a **Node Pool** Identity
   - **Key Vault Certificate User** a **Node Pool** Identity
   - **Azure Container Registry** a **Node Pool** Identity

> El permiso **Key Vault Secrets User** no se va a utilizar para esta demo ya que el certificado se sube en formato PFX. Este ROL se utilizaría en caso de subir el certificado como un secret.

Una vez desplegada la infraestructura, el proceso de configuración final de AKS es el siguiente:

1. Instalación de los CRDs de Gateway API mediante el comando:

```bash
#Preparamos Variables
export AKS_RG="rg-aks-demo-pro"
export AKS_NAME="akslab-overlay-demo-sc"

#Registramos la API Feature Flag
az feature register --namespace "Microsoft.ContainerService" --name "ManagedGatewayAPIPreview"

#Instalamos el Addons de Istio
az aks mesh enable --resource-group $AKS_RG --name $AKS_NAME

#Habilitamos el Gateway
az aks update --resource-group $AKS_RG --name $AKS_NAME --enable-gateway-api

# Comprobar con
kubectl get crds | grep "gateway.networking.k8s.io"

```

2. (Opcional) Ejecutar el fichero **01-istio-shared-configmap.yaml**. 
Por defecto Istio no deja logs del tráfico entrante por lo que hay que habilitarlos mediante la ejecución de este fichero. Una vez ejecutado es necesario reiniciar los Pods de Istio para que aplique el cambio.

````bash
kubectl rollout restart deploy/ingress-gateway-internal-istio -n gatewayapi
## y los logs son accesibles con:
kubectl logs -n gatewayapi deploy/ingress-gateway-external-istio -c istio-proxy -f
````

> Si tienes mas de una instancia de Istio desplegada, el log se encuentra en el Pod del Gateway, no en el control plane. Para identificar el nombre del Pod puedes ejecutar el siguiente comando: 

```bash
kubectl get pods -n gatewayapi
```

Encuentra los pods con el nombre "ingress-gateway" y ejecuta el comando de logs sobre ese Pod.

```bash
kubectl logs -n gatewayapi <nombre-del-pod> -c istio-proxy -f
```

3. Crear un **SecretProviderClass** mediante la aplicación del fichero 02-certificate-secretprovider-pfx (Como la identidad de los cluster cambia tendréis que hacer dos ficheros, uno para cada tipo de cluster). Rellenar/sustituir los valores en rojo con los siguientes valores:
![wildcard-sbs-secretprovider-pfx](./img/wildcard-sbs-secretprovider-pfx.png)

- `<wildcard-midominio>` (Lineas 4, 14 y 16) --> Sustituir por nombre certificado, por ejemplo *"wildcard-midominio-com-credential-spc"* y *"wildcard-midominio-com-pfx"*
- `<tenantId>` --> El tenant ID de Azure donde estas desplegando.
- keyvaultName: kvdemocentral-pro-spc
- `<user-assigned-identity-client-id>` --> El NodePool ID del cluster, lo puedes obtener con el siguiente comando:
- `<SecretName>`El nombre del secreto, será referenciado por el fichero 03-gateway-external-tls.yaml

```bash
az aks show \
  -g <resource-group> \
  -n <cluster-name> \
  --query "agentPoolProfiles[].identity.userAssignedIdentities[].clientId" \
  -o tsv
```

4. Completad y Ejecutar los ficheros **03-gateway-internal-tls-overlay.yaml** y **03-gateway-internal-tls-podsubnet.yaml** Este fichero crea los gateways.
![gateway-internal-tls](./img/gateway-internal-tls.png)

- `<https-wildcard-midominio>` --> Es el nombre del listener asociado al dominio.
- `<hostname>` --> El hostname del dominio asociado al listener.
- keyvaultName: kvdemocentral-pro-spc
- `<wildcard-midominio>` --> Referenciado al nombre del SecretProviderClass creado en el paso anterior.

Fijarse en las siguientes lineas ya que representan la red y la IP que tendrán el Gateway.
```yaml
  annotations:
      networking.istio.io/internal: "true"
      service.beta.kubernetes.io/azure-load-balancer-internal: "true"
      # IP del Balanceador interno
      service.beta.kubernetes.io/azure-load-balancer-ipv4: "10.91.2.10" 
      # Subnet donde desplegar el balanceador interno
      service.beta.kubernetes.io/azure-load-balancer-internal-subnet: "snet-vnet-aks-pro-spc-aksilb-overlay"  
```

>Una vez aplicado, podremos ver un servicio de tipo LoadBalancer con una IP privada asignada. Esa IP es la que se usará para configurar el DNS del dominio asociado al listener.

5. Creación del gateway externo. El fichero es el mismo para ambos clusters, solo hay que sustituir el nombre del SecretProviderClass en la sección de TLS. La diferencia con los ficheros anteriores es que este gateway se expone a través de una IP pública y no una IP privada y por eso no es necesario configurar las redes.

- `<https-wildcard-midominio>` --> Es el nombre del listener asociado al dominio.
- `<hostname>` --> El hostname del dominio asociado al listener.
- keyvaultName: kvdemocentral-pro-spc
- `<wildcard-midominio>` --> Referenciado al nombre del SecretProviderClass creado en el paso anterior.

>Una vez aplicado, podremos ver un servicio de tipo LoadBalancer con una IP pública asignada. Esa IP es la que se usará para configurar el DNS del dominio asociado al listener.