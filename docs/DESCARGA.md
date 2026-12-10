# Descargar, reconstruir y verificar

## Versión privada

La nueva ISO ligera está en borrador en [v1.0-reloj-neon](https://github.com/dcg0/DC-linux-OS/releases/tag/untagged-976828405a07079e2fd9). El repositorio y la versión siguen privados; inicia sesión con una cuenta autorizada. No cambies su visibilidad para resolver un error de acceso. Las ISO y los archivos anteriores permanecen intactos.

GitHub limita el tamaño individual de los assets de release, así que la ISO se ofrece en partes menores de 2 GiB. Descarga todas las partes `DC-limux-OS.iso.part*` que enumera el manifiesto, además de:

```text
release-manifest-ligera-es.json
SHA256SUMS-ligera-es
DC-limux-OS.iso.sha256
`iso_release.py` (descárgalo desde [tools/iso_release.py](../tools/iso_release.py) en el repositorio privado)
```

El archivo «Código fuente» que GitHub genera automáticamente no contiene la ISO. No intentes arrancar, descomprimir ni grabar una parte por separado.

## Reconstrucción recomendada

Necesitas Python 3.8 o posterior y espacio libre para las partes más el archivo ISO final. Usa NTFS, exFAT, ext4 u otro sistema que permita archivos de más de 4 GiB; FAT32 no sirve.

En la carpeta donde descargaste los archivos, ejecuta:

```bash
python3 iso_release.py join --manifest release-manifest-ligera-es.json --output-dir .
```

En Windows:

```powershell
py -3 .\iso_release.py join --manifest .\release-manifest-ligera-es.json --output-dir .
```

La herramienta comprueba el tamaño y SHA-256 de cada parte, reconstruye la ISO en el orden del manifiesto y valida el archivo completo antes de renombrarlo. No sobrescribe una ISO ni un archivo `.partial` existente. Si una parte falla, vuelve a descargarla.

## Verificación independiente

Tras reconstruir el archivo `DC-limux-OS.iso`:

```bash
sha256sum -c DC-limux-OS.iso.sha256
```

En macOS puede usarse `shasum -a 256 -c DC-limux-OS.iso.sha256`. En Windows PowerShell:

```powershell
(Get-FileHash .\DC-limux-OS.iso -Algorithm SHA256).Hash.ToLower()
```

El valor esperado está en `DC-limux-OS.iso.sha256` y en el manifiesto. Un SHA-256 coincidente prueba que tienes el mismo archivo de la versión; no demuestra por sí solo que sea seguro para todos los usos o compatible con tu equipo.

## Complemento postinstalación

El aviso de primer inicio y el instalador de aplicaciones ya están dentro de la ISO. También se ofrece el [complemento descargable `dc-linux-complemento-es.tar.gz`](https://github.com/dcg0/DC-linux-OS/releases/download/untagged-976828405a07079e2fd9/dc-linux-complemento-es.tar.gz) y su [suma SHA-256](https://github.com/dcg0/DC-linux-OS/releases/download/untagged-976828405a07079e2fd9/dc-linux-complemento-es.tar.gz.sha256). Solo funciona después de instalar DC-Linux; no se ejecuta en la sesión en vivo y pide confirmación antes de instalar las aplicaciones.

## USB o máquina virtual

Usa la ISO reconstruida, no las partes. Para USB elige un dispositivo de 8 GB o más; grabar la imagen borra el contenido del dispositivo seleccionado. Para una máquina virtual, adjunta la ISO como unidad óptica y prueba primero la sesión en vivo.

El informe estático confirma entradas de arranque BIOS y UEFI. No certifica el arranque seguro, todos los firmwares, compatibilidad universal ni una instalación real en disco. Consulta [Validación](VALIDACION.md).
