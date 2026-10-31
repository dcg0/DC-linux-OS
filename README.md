<p align="center">
  <img src="assets/dc-linux-banner.png" alt="Portada de DC-Linux: laboratorio neón y escritorio DC" width="100%">
</p>

<h1 align="center">DC-Linux OS</h1>
<p align="center"><strong>Un escritorio Linux con identidad DC: oscuro, limpio y con acentos neón.</strong></p>

<p align="center">
  <img src="https://img.shields.io/badge/version-1.0-258FFF?style=for-the-badge" alt="Versión 1.0">
  <img src="https://img.shields.io/badge/desktop-Xfce-34A7D7?style=for-the-badge&logo=xfce&logoColor=white" alt="Escritorio Xfce">
  <img src="https://img.shields.io/badge/arquitectura-x86__64-6A5ACD?style=for-the-badge" alt="Arquitectura x86_64">
  <img src="https://img.shields.io/badge/imagen-BIOS%20%2B%20UEFI-34E85F?style=for-the-badge" alt="Imagen con entradas BIOS y UEFI">
  <img src="https://img.shields.io/badge/estado-experimental-FF304E?style=for-the-badge" alt="Compilación experimental">
</p>

<p align="center">
  <a href="https://github.com/dcg0/DC-linux-OS/releases/tag/v1.0-reloj-neon"><strong>Descargar la ISO</strong></a> ·
  <a href="docs/DESCARGA.md">Reconstrucción y verificación</a> ·
  <a href="docs/COMPILACION.md">Fuentes de personalización</a> ·
  <a href="docs/VALIDACION.md">Qué está validado</a>
</p>

## Qué es DC-Linux

DC-Linux 1.0 es una remasterización personal en vivo de **MX Linux 25.3 Xfce x64, basada en Debian GNU/Linux 13**. Conserva componentes y herramientas de su base y añade una experiencia visual propia. **No es una edición oficial de MX Linux ni de Debian.**

Esta entrega reúne la ISO más reciente, configuraciones de escritorio, recetas históricas de construcción y herramientas para distribuir y verificar el archivo sin guardarlo dentro del historial de Git.

## El escritorio, a tu estilo

| Detalle | En esta compilación |
| --- | --- |
| Reloj | Conky dinámico de 24 horas: horas rojas, minutos azules y fecha verde |
| Panel | Barra inferior con lanzadores centrados y área de notificación |
| Cursor | `RedCursor` rojo neón de 24 px |
| Escritorio | Tema oscuro, fondo DC y superficie sin iconos |
| Terminal | Identidad ASCII DC, alias y menú de utilidades |
| Medio | ISO x86_64 con entradas de arranque BIOS y UEFI |

![Vista de DC-Linux con reloj de colores y panel centrado](assets/desktop-preview.png)

*Captura de una sesión Xfce en pantalla virtual, no una prueba en hardware real. La portada superior es arte del proyecto.*

## Herramientas incluidas

La imagen incorpora **Arduino IDE 2.3.10**, **FreeCAD 1.0.2** y **balenaEtcher 2.1.9**, además de Firefox, Thunar, Xfce Terminal y utilidades como GNOME Boxes, QEMU/libvirt, Wine y Ranger. Consulta versiones, procedencia y límites en [Componentes](docs/COMPONENTES.md).

**RetroPie es un acceso al proyecto/configurador oficial, no una instalación completa de emuladores. No se incluyen ROMs ni BIOS de juegos.** La presencia de paquetes y lanzadores no garantiza una prueba funcional de todas las aplicaciones en todos los equipos.

## Descargar y dejar lista la ISO

| Build actual | `v1.0-reloj-neon` |
| --- | --- |
| Archivo final | `DC-Linux-1.0-x86_64-reloj-24h-colores-cursor-neon.iso` |
| Tamaño | 4,538,105,856 bytes — aproximadamente 4.54 GB / 4.23 GiB |
| Distribución | Tres partes en [GitHub Releases](https://github.com/dcg0/DC-linux-OS/releases/tag/v1.0-reloj-neon), manifiesto, checksums y reconstructor |

El repo y sus publicaciones **siguen siendo privados**: inicia sesión con una cuenta que tenga acceso. El ZIP automático de “Source code” contiene las fuentes, **no la ISO**.

### Ruta rápida

1. Descarga de la release las **tres** partes `.iso.part01`, `.iso.part02`, `.iso.part03`, `release-manifest.json` e `iso_release.py` en una misma carpeta.
2. Necesitas espacio para las partes y otros 4.54 GB para la ISO final. No reconstruyas sobre FAT32: el archivo supera su límite por archivo.
3. Desde esa carpeta, ejecuta con **Python 3.8 o posterior**:

```bash
python3 iso_release.py join --manifest release-manifest.json --output-dir .
```

En Windows usa `py -3` en lugar de `python3`. La utilidad verifica el tamaño y SHA-256 de cada parte y de la ISO final, sin sobrescribir una ISO existente ni borrar las partes.

<details>
<summary>Descarga con GitHub CLI, si ya tienes acceso</summary>

```bash
gh release download v1.0-reloj-neon --repo dcg0/DC-linux-OS --dir descarga
python3 descarga/iso_release.py join --manifest descarga/release-manifest.json --output-dir descarga
```

No guardes tokens en comandos, archivos o capturas.
</details>

**SHA-256 de la ISO final:**

```text
df93fdc85fc43933c0e1891ebac1372da2436137796cc16dd10f2875963a277d
```

[Guía completa de descarga, unión manual y verificación →](docs/DESCARGA.md)

## Probar antes de instalar

Empieza en una máquina virtual o en una sesión live. Para USB, usa un dispositivo de **8 GB o más** y una herramienta de grabación de imágenes. **La escritura borra el contenido del dispositivo seleccionado**: confirma cuál es tu USB y respalda tus datos antes de usar el instalador heredado de MX Linux.

Hay evidencia de integridad, estructura de arranque y vista previa gráfica. **No hay certificación de compatibilidad de hardware, Secure Boot, instalación en disco ni funcionamiento completo de todas las aplicaciones.** Lee [Validación y límites](docs/VALIDACION.md).

## Dentro del repositorio

```text
assets/               Portada, vista previa, fondo y logo
config/               Snapshot de Conky, Xfce, cursor, lanzadores y terminal
scripts/historical/   Recetas originales de remasterización
tools/                División, reconstrucción y verificación de ISO
tests/                Pruebas locales de las herramientas
checksums/            SHA-256 de la ISO final
release/              Manifiesto y checksums de sus partes
metadata/             Informes del artefacto y procedencia de componentes
docs/                 Descarga, compilación, componentes y validación
```

Las recetas históricas dependen de rutas y de un rootfs preparado: **no son un constructor desde cero ni una compilación bit a bit reproducible**. Antes de ejecutarlas, lee [Compilación](docs/COMPILACION.md). Las ISOs anteriores permanecen fuera de Git y el commit inicial se conserva.

```bash
# Comprobar las herramientas localmente
python3 -m unittest discover -s tests -v
```

No necesitas una API, clave ni servicio de pago para reconstruir. Se usa GitHub Releases, no Git LFS ni almacenamiento externo contratado. [GitHub exige assets menores de 2 GiB](https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases#storage-and-bandwidth-quotas); por eso la ISO se transporta en partes.

## Colaboración, seguridad y licencias

[Contribuir](CONTRIBUTING.md) · [Seguridad](SECURITY.md) · [Avisos y licencias](NOTICE.md) · [Historial de cambios](CHANGELOG.md)

Cada componente conserva sus términos. No se asigna una licencia única nueva al conjunto ni se declara afiliación con los proyectos base o las aplicaciones.

**Proyecto de [dcg0](https://github.com/dcg0).**
