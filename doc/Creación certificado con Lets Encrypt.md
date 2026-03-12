
# 🛡️ Guía para la creación de un certificado SSL con Let's Encrypt

> ⚠️ **Importante:** Para generar un certificado necesitas tener un dominio DNS válido. Si no lo tienes, puedes crear un certificado autofirmado con OpenSSL.

Esta guía utiliza la herramienta **acme.sh** para obtener certificados gratuitos de Let's Encrypt. Puedes consultar otras opciones en la web de Let's Encrypt, pero acme.sh es una de las más sencillas y versátiles.

## 💾 Descarga de herramientas

- [Opciones de cliente Let's Encrypt](https://letsencrypt.org/docs/client-options/)
- [Repositorio de acme.sh](https://github.com/acmesh-official/acme.sh)

---

## ☁️ 1. Integración con CloudFlare (Opcional)

> ℹ️ **Nota:** Esta sección es opcional. Solo es necesaria si quieres automatizar la validación DNS usando CloudFlare. Si no usas CloudFlare, pasa al siguiente punto.

Para automatizar la validación DNS con CloudFlare:

1. Crea un Token en CloudFlare con permisos para editar el dominio.
2. Obtén el ID de la zona DNS.
3. Exporta las variables y ejecuta el comando:

```bash
export CF_Token="xxxxxxxx"
export CF_Zone_ID="yyyyyyyy"
acme.sh --issue -d "*.<midominio>" --dns dns_cf
```

---

## 📝 2. Creación del certificado (Modo manual/standalone)

El primer paso es validar que el dominio te pertenece. Consulta la [documentación oficial de acme.sh para modo manual](https://github.com/acmesh-official/acme.sh/wiki/dns-manual-mode) si necesitas más detalles.

### 🔢 Paso a paso:

1. Ejecuta el siguiente comando para iniciar la emisión del certificado:

    ```bash
    acme.sh --issue -d aksdemo.example.com --dns \
      --yes-I-know-dns-manual-mode-enough-go-ahead-please
    ```

2. El comando te mostrará dos valores: **Domain** y **TXT Value**. Debes crear un registro TXT en tu dominio con esos valores.

    ![Validación DNS TXT](./img/domain_validation.png)

3. Una vez creado el registro TXT y propagado, ejecuta para validar y generar el certificado:

    ```bash
    acme.sh --renew -d aksdemo.example.com \
      --yes-I-know-dns-manual-mode-enough-go-ahead-please
    ```

---

## 🔄 3. Conversión a formato PFX

Para usar el certificado en Application Gateway o Gateway API, es recomendable tenerlo en formato **PFX** (PKCS#12). Puedes convertirlo directamente con acme.sh:

```bash
acme.sh --renew -d aksdemo.example.com \
  --yes-I-know-dns-manual-mode-enough-go-ahead-please \
  --toPkcs
```