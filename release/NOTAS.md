# DC-Linux 1.0 — variante segura

Compilación experimental x86_64 basada en MX Linux 25.3 Xfce / Debian GNU/Linux 13. No es una edición oficial de esos proyectos. El repositorio es privado y este release permanece en borrador.

## ISO segura actual

**Archivo:** `DC-Linux-1.0-x86_64-reloj-24h-colores-cursor-neon-seguro.iso`

**Tamaño:** 4,581,752,832 bytes (4.58 GB / 4.27 GiB)

**SHA-256:** `b07bb48d68d068f06fdf72f30f422832b7b6fe6912634151a1d3e71dfaa57c78`

La ISO se distribuye en tres partes, sin recomprimir ni alterar el archivo original:

| Asset | Tamaño exacto |
| --- | ---: |
| `.iso.part01` | 1,572,864,000 bytes |
| `.iso.part02` | 1,572,864,000 bytes |
| `.iso.part03` | 1,436,024,832 bytes |

Descarga las tres partes seguras, `release-manifest-seguro.json`, `SHA256SUMS.seguro`, el checksum `.iso.sha256` e `iso_release.py` a una misma carpeta. Reconstruye con Python 3.8 o posterior:

```bash
python3 iso_release.py join --manifest release-manifest-seguro.json --output-dir .
```

La utilidad verifica tamaño y SHA-256 de cada parte y de la ISO completa, y no sobrescribe un archivo existente. Necesitas espacio para las partes y otros 4.58 GB para la ISO final. No uses FAT32.

## Cambios de seguridad y alcance

La clave privada de firma DKMS se excluyó de esta nueva ISO y el certificado público permanece para verificar/enrolar las firmas. `root` y `demo` quedan bloqueados, el autologin de LightDM está desactivado y `DC` se conserva como administrador con su contraseña anterior sin cambios. Las actualizaciones diarias de APT están habilitadas; Firefox recibe actualizaciones desde el paquete MX/APT y mantiene deshabilitado su actualizador interno, conforme a la política del paquete. La página de inicio configurada de Firefox se conserva.

Se verificó el superblock SquashFS y se compararon los hashes del payload ISO completo con la SquashFS local, leyendo las dos extensiones ISO9660 de 4.5 GB. El reporte de arranque confirma las entradas El Torito BIOS y UEFI. Esto no equivale a una prueba de arranque en hardware, compatibilidad universal, Secure Boot ni instalación real en disco.

La nueva ISO mantiene el reloj Conky de 24 horas con horas rojas, minutos azules y fecha verde; `RedCursor` de 24 px; tema oscuro; fondo actual; escritorio sin iconos y lanzadores centrados. RetroPie es un acceso/configurador del proyecto oficial, no emuladores/ROMs/BIOS preinstalados.

## Artefactos históricos preservados

La ISO anterior y todos sus assets siguen intactos para conservar el historial. **La ISO histórica anterior contiene la clave privada de firma previa; no la redistribuyas.** Para usar o compartir este sistema, elige únicamente el archivo `-seguro.iso`.

| Elemento histórico | Valor original conservado |
| --- | --- |
| Archivo | `DC-Linux-1.0-x86_64-reloj-24h-colores-cursor-neon.iso` |
| Tamaño | 4,538,105,856 bytes (4.54 GB / 4.23 GiB) |
| SHA-256 | `df93fdc85fc43933c0e1891ebac1372da2436137796cc16dd10f2875963a277d` |
| Partes | 1,572,864,000 + 1,572,864,000 + 1,392,377,856 bytes |
| Manifiesto | `release-manifest.json` (histórico, sin cambios) |

La captura gráfica es de una sesión virtual. La escritura de la ISO borra el contenido del dispositivo USB seleccionado. Consulta [Descarga](../docs/DESCARGA.md), [Validación](../docs/VALIDACION.md), [Compilación](../docs/COMPILACION.md) y [Avisos/licencias](../NOTICE.md). No se añade una licencia global nueva al conjunto.
