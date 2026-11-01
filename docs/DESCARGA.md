# Descargar, reconstruir y verificar

## ISO segura: tres archivos de transporte

La publicación privada [v1.0-reloj-neon](https://github.com/dcg0/DC-linux-OS/releases/tag/v1.0-reloj-neon) incluye la variante `-seguro.iso` en tres partes, porque cada asset de GitHub Releases debe medir menos de 2 GiB. Las partes reconstruyen **exactamente el archivo ISO seguro**, sin recomprimirlo ni alterarlo.

El repositorio y el release siguen siendo privados; inicia sesión con una cuenta autorizada. No cambies la visibilidad para resolver un error 404. La ISO anterior y sus partes permanecen sin cambios para preservar el historial, pero la ISO histórica contiene la clave privada de firma anterior: **no la redistribuyas; usa sólo la variante `-seguro.iso`.**

Descarga en una sola carpeta estos archivos:

```text
DC-Linux-1.0-x86_64-reloj-24h-colores-cursor-neon-seguro.iso.part01
DC-Linux-1.0-x86_64-reloj-24h-colores-cursor-neon-seguro.iso.part02
DC-Linux-1.0-x86_64-reloj-24h-colores-cursor-neon-seguro.iso.part03
release-manifest-seguro.json
SHA256SUMS.seguro
DC-Linux-1.0-x86_64-reloj-24h-colores-cursor-neon-seguro.iso.sha256
iso_release.py
```

El archivo “Source code” que genera GitHub no sustituye a estas partes. No intentes arrancar, descomprimir o grabar una `.part` por separado.

## Opción recomendada: Python

Necesitas Python 3.8 o posterior y espacio para las partes más **4,581,752,832 bytes adicionales**. Usa NTFS, exFAT, ext4 u otro sistema que acepte archivos de más de 4 GiB; FAT32 no sirve para guardar esta ISO completa.

Dentro de la carpeta de descarga:

```bash
python3 iso_release.py join --manifest release-manifest-seguro.json --output-dir .
```

En Windows:

```powershell
py -3 .\iso_release.py join --manifest .\release-manifest-seguro.json --output-dir .
```

La utilidad sigue el orden del manifiesto, verifica tamaño y SHA-256 de cada parte, comprueba la ISO completa y sólo entonces renombra el archivo temporal. No sobrescribe una ISO o `.partial` existente. Si una parte falla, vuelve a descargarla; no ignores el error.

El archivo correcto al terminar es:

```text
DC-Linux-1.0-x86_64-reloj-24h-colores-cursor-neon-seguro.iso
```

## Opción manual en Linux

Primero verifica todas las partes:

```bash
sha256sum -c SHA256SUMS.seguro
```

Sólo si todas indican `OK`, une los archivos en este orden. El comando `test` evita sobrescribir una ISO existente:

```bash
ISO=DC-Linux-1.0-x86_64-reloj-24h-colores-cursor-neon-seguro.iso
test ! -e "$ISO" && cat "$ISO.part01" "$ISO.part02" "$ISO.part03" > "$ISO"
sha256sum -c "$ISO.sha256"
```

En macOS, puedes usar `shasum -a 256 -c` en lugar de `sha256sum -c`.

## Comprobación independiente en Windows

Después de reconstruir:

```powershell
(Get-FileHash .\DC-Linux-1.0-x86_64-reloj-24h-colores-cursor-neon-seguro.iso -Algorithm SHA256).Hash.ToLower()
```

El resultado debe ser exactamente:

```text
b07bb48d68d068f06fdf72f30f422832b7b6fe6912634151a1d3e71dfaa57c78
```

Un SHA-256 coincidente demuestra que recibiste el mismo archivo publicado; **no demuestra por sí solo ausencia de vulnerabilidades ni compatibilidad con tu equipo**.

## Preparar un USB o una VM

Usa la ISO final, no las partes. Para USB, elige un dispositivo de 8 GB o más y una herramienta de grabación de imágenes. La escritura elimina el contenido del dispositivo elegido. Para una VM, adjunta la ISO como unidad óptica virtual y prueba primero la sesión live.

La imagen contiene entradas BIOS y UEFI. Se verificó la estructura estática del medio, no un arranque real en cada equipo. Secure Boot y la instalación real en disco no están certificados en esta entrega. Más detalles en [Validación](VALIDACION.md).
