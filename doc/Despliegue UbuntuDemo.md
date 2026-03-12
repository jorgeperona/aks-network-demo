# Demo Ubuntu - Pod Communication

Esta demo trata de demostrar como dos Pods desplegados en un mismo cluster son capaces de comunicarse entre ellos y como dejan de hacerlo al desplegar una política.

## Prerequisitos

Hay que estar logado en Azure con az cli y logarse en el ACR

```bash
az login 
az acr login -n aksdemolabprospc
```

1. Creamos Dockerfile (ver fichero adjunto)
2. Creamos imagen:

``` bash
podman build  --platform linux/amd64 -t aksdemolabprospc.azurecr.io/ubuntu-aks-deni:x86-0.1 .
```

3. Hacemos pull de la imagen al registry

``` bash
podman push aksdemolabprospc.azurecr.io/ubuntu-aks-demo:x86-0.1
```

4. Desplegamos los tres ubuntus

```bash
kubectl apply -f ubuntudemo-pod-01.yaml
kubectl apply -f ubuntudemo-pod-02.yaml
kubectl apply -f ubuntudemo-pod-03.yaml
```

## Cli

En caso de necesitar hacer un Rollout:

``` bash
kubectl rollout restart deployment ubuntu-demo -n ubuntudemo
```

Para acceder a la VM:

``` bash
kubectl exec -it ubuntu-demo-001 -n ubuntudemo -- /bin/bash
kubectl exec -it ubuntu-demo-002 -n ubuntudemo -- /bin/bash
kubectl exec -it ubuntu-demo-003 -n ubuntudemo -- /bin/bash
```

Para mostrar todos los pods

```bash
kubectl get pods --all-namespaces -l ubuntudemo=true -o wide
```
