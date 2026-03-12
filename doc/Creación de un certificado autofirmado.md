# 🔐 Procedimiento completo para generar un certificado autofirmado con OpenSSL (incluye CA y PFX)

>**Generado por IA** 

Este documento describe paso a paso como:

1. Crear una **Autoridad Certificadora (CA) local**
2. Generar la **clave privada y CSR del dominio**
3. Firmar el certificado del dominio con la CA
4. Crear un **PFX/PKCS#12** con clave + certificado + cadena completa
5. Verificar el contenido del PFX

Este procedimiento es ideal para entornos de desarrollo, pruebas de TLS, laboratorios de Kubernetes, contenedores o servicios internos.

---

## 📁 Estructura de archivos generados

| Archivo | Descripción |
|--------|-------------|
| `ca.key` | Clave privada de la CA |
| `ca.crt` | Certificado raíz de la CA |
| `dominio.key` | Clave privada del dominio |
| `dominio.csr` | Solicitud de firma (CSR) |
| `dominio.crt` | Certificado del dominio firmado por la CA |
| `dominio.pfx` | Certificado + clave + cadena completa |

---

## 🏗️ 1. Crear la CA local

```bash
# Clave privada de la CA
openssl genrsa -out ca.key 4096

# Certificado raíz de la CA (válido 10 años)
openssl req -x509 -new -nodes -key ca.key -sha256 -days 3650 \
  -subj "/CN=Mi-CA-Local" \
  -out ca.crt
```

## 🔐 2. Crear la clave privada y la CSR del dominio

En este paso generamos:

- La **clave privada** del dominio (`dominio.key`)
- La **CSR** o *Certificate Signing Request* (`dominio.csr`), que contiene la información necesaria para que la CA firme el certificado

### 🗝️ Generar la clave privada del dominio

```bash
openssl genrsa -out dominio.key 2048
```

## 🧾 3. Firmar el certificado del dominio con la CA

En este paso utilizamos la CA local creada previamente para firmar la CSR del dominio y generar un certificado válido dentro de nuestro entorno.

```bash
openssl x509 -req \
  -in dominio.csr \
  -CA ca.crt -CAkey ca.key -CAcreateserial \
  -out dominio.crt \
  -days 825 -sha256
```

## 📦 4. Crear un archivo PFX con clave + certificado + cadena completa

En este paso empaquetamos en un único archivo PFX (PKCS#12):

- La **clave privada** del dominio (`dominio.key`)
- El **certificado del dominio** (`dominio.crt`)
- El **certificado de la CA** (`ca.crt`) como cadena

Este formato es especialmente útil para:

- Windows / IIS
- Azure App Service
- Importación en almacenes de certificados
- Herramientas que requieren un único contenedor con clave + certificado

### 🔧 Comando para generar el PFX

```bash
openssl pkcs12 -export \
  -out dominio.pfx \
  -inkey dominio.key \
  -in dominio.crt \
  -certfile ca.crt \
  -password pass:MiPasswordSeguro
```

## 🧪 5. Verificar el contenido del PFX (opcional)

Una vez generado el archivo PFX, es posible inspeccionar su contenido para confirmar que incluye:

- La clave privada
- El certificado del dominio
- El certificado de la CA (cadena completa)

Este paso es útil para validar que el empaquetado se realizó correctamente antes de importarlo en otro sistema.

### 🔍 Comando para inspeccionar el PFX

```bash
openssl pkcs12 -info -in dominio.pfx -password pass:MiPasswordSeguro
```
