# DC-Linux 1.0 — reloj 24h, colores y cursor neón

Compilación experimental x86_64 basada en MX Linux 25.3 Xfce / Debian GNU/Linux 13. No es una edición oficial de esos proyectos. El repositorio y esta publicación permanecen privados.

## Novedades

Reloj Conky dinámico de 24 horas con horas rojas, minutos azules y fecha verde; cursor RedCursor de 24 px; escritorio sin iconos y panel inferior con lanzadores centrados. El repo incluye la nueva portada del proyecto, vista previa, configuraciones finales, recetas históricas y guías de uso.

## Descargar la ISO completa

La ISO pesa **4,538,105,856 bytes (4.54 GB / 4.23 GiB)**. Para respetar el límite por asset de GitHub se distribuye en tres partes, sin recomprimir ni alterar el archivo original:

| Asset | Tamaño exacto |
| --- | ---: |
| `.iso.part01` | 1,572,864,000 bytes |
| `.iso.part02` | 1,572,864,000 bytes |
| `.iso.part03` | 1,392,377,856 bytes |

Descarga las tres partes, `release-manifest.json` e `iso_release.py` a una misma carpeta. También se adjuntan `SHA256SUMS.parts`, el checksum de la ISO y la vista previa. El ZIP automático “Source code” no contiene la ISO.

Con Python 3.8 o posterior, desde la carpeta de descarga:

```bash
python3 iso_release.py join --manifest release-manifest.json --output-dir .
```

En Windows usa `py -3`. La utilidad verifica cada parte y la ISO completa; no sobrescribe una ISO existente. Necesitas espacio para las partes y otros 4.54 GB para la salida. No reconstruyas sobre FAT32.

**Archivo final:** `DC-Linux-1.0-x86_64-reloj-24h-colores-cursor-neon.iso`

**SHA-256:**

```text
df93fdc85fc43933c0e1891ebac1372da2436137796cc16dd10f2875963a277d
```

[Guía completa de descarga](https://github.com/dcg0/DC-linux-OS/blob/main/docs/DESCARGA.md) · [README](https://github.com/dcg0/DC-linux-OS#readme)

## Validación y advertencias

La ISO conserva su hash original y las partes se comprobaron como una reconstrucción idéntica byte por byte. El repo incluye informes de SquashFS y El Torito BIOS/UEFI, además de ocho pruebas locales del reconstructor.

La captura gráfica es de una sesión virtual. No se certifican compatibilidad universal, Secure Boot, instalación real en disco ni funcionamiento completo de todas las aplicaciones. RetroPie es un acceso/configurador del proyecto oficial, no emuladores/ROMs/BIOS preinstalados. La grabación de la ISO borra el contenido del dispositivo USB seleccionado.

Consulta [Validación](https://github.com/dcg0/DC-linux-OS/blob/main/docs/VALIDACION.md), [Compilación](https://github.com/dcg0/DC-linux-OS/blob/main/docs/COMPILACION.md) y [Avisos/licencias](https://github.com/dcg0/DC-linux-OS/blob/main/NOTICE.md). No se añade una licencia global nueva al conjunto.
