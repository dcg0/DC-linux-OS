# Descargar, reconstruir y verificar

## Una ISO, tres archivos de transporte

La publicación [v1.0-reloj-neon](https://github.com/dcg0/DC-linux-OS/releases/tag/v1.0-reloj-neon) contiene la ISO en tres partes porque cada asset de GitHub Releases debe medir menos de 2 GiB. El conjunto reconstruye **exactamente el archivo original**, sin recomprimirlo ni modificarlo.

El repo es privado. Inicia sesión con una cuenta autorizada; un error 404 puede indicar que no tienes acceso. No cambies la visibilidad para resolver una descarga.

Descarga en una sola carpeta:

```text
DC-Linux-1.0-x86_64-reloj-24h-colores-cursor-neon.iso.part01
DC-Linux-1.0-x86_64-reloj-24h-colores-cursor-neon.iso.part02
DC-Linux-1.0-x86_64-reloj-24h-colores-cursor-neon.iso.part03
release-manifest.json
SHA256SUMS.parts
DC-Linux-1.0-x86_64-reloj-24h-colores-cursor-neon.iso.sha256
iso_release.py
```

El archivo “Source code” que genera GitHub no sustituye a estas partes. No intentes arrancar, descomprimir o grabar una `.part` por separado.

## Opción recomendada: Python

Necesitas Python 3.8 o posterior y espacio para las partes más **4,538,105,856 bytes adicionales**. Usa NTFS, exFAT, ext4 u otro sistema que acepte archivos de más de 4 GiB; FAT32 no sirve para guardar esta ISO completa.

Dentro de la carpeta de descarga:

```bash
python3 iso_release.py join --manifest release-manifest.json --output-dir .
```

En Windows:

```powershell
py -3 .\iso_release.py join --manifest .\release-manifest.json --output-dir .
```

La utilidad sigue el orden del manifiesto, verifica tamaño y SHA-256 de cada parte, comprueba la ISO completa y solo entonces renombra el archivo temporal. No sobrescribe una ISO o `.partial` existente. Si una parte falla, vuelve a descargar esa parte; no ignores el error. Si quedó un `.partial` por un apagado forzado, retíralo o muévelo antes de reintentar, después de confirmar que es una salida incompleta.

El archivo correcto al terminar es:

```text
DC-Linux-1.0-x86_64-reloj-24h-colores-cursor-neon.iso
```

## Opción manual en Linux

Primero verifica todas las partes:

```bash
sha256sum -c SHA256SUMS.parts
```

Solo si todas indican `OK`, une los archivos en este orden. El comando `test` evita sobrescribir una ISO existente:

```bash
ISO=DC-Linux-1.0-x86_64-reloj-24h-colores-cursor-neon.iso
test ! -e "$ISO" && cat "$ISO.part01" "$ISO.part02" "$ISO.part03" > "$ISO"
sha256sum -c "$ISO.sha256"
```

En macOS, puedes usar `shasum -a 256 -c` en lugar de `sha256sum -c`.

## Comprobación independiente en Windows

Después de reconstruir:

```powershell
(Get-FileHash .\DC-Linux-1.0-x86_64-reloj-24h-colores-cursor-neon.iso -Algorithm SHA256).Hash.ToLower()
```

El resultado debe ser exactamente:

```text
df93fdc85fc43933c0e1891ebac1372da2436137796cc16dd10f2875963a277d
```

Un SHA-256 coincidente demuestra que recibiste el mismo archivo publicado; **no demuestra por sí solo ausencia de vulnerabilidades ni compatibilidad con tu equipo**.

## Preparar un USB o una VM

Usa la ISO final, no las partes. Para USB, elige un dispositivo de 8 GB o más y una herramienta de grabación de imágenes. La escritura elimina el contenido del dispositivo elegido. Para una VM, adjunta la ISO como unidad óptica virtual y prueba primero la sesión live.

La imagen contiene entradas BIOS y UEFI. Secure Boot y la instalación real en disco no están certificados en esta entrega. Más detalles en [Validación](VALIDACION.md).
