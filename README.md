<p align="center">
  <img src="assets/dc-linux-presentacion.png" alt="DC-Linux, el nuevo sistema operativo" width="100%">
</p>

<h2 align="center">Conoce DC-Linux</h2>

<p align="center">
  DC-Linux es un sistema operativo Linux con identidad propia: un escritorio oscuro, limpio y con acentos neón rojo y azul,
  pensado para quienes quieren un entorno distinto desde el primer arranque.<br>
  Está construido sobre MX Linux (Debian) y trae herramientas listas para programar, diseñar y construir proyectos de electrónica.
</p>

<p align="center">
  <a href="https://github.com/dcg0/DC-linux-OS/releases/tag/v1.0-reloj-neon"><strong>Descargar</strong></a> ·
  <a href="#qué-es-dc-linux">Ver detalles</a>
</p>

---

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

DC-Linux 1.0 es una remasterización personal en vivo de **MX Linux 25.3 Xfce x64, basada en Debian GNU/Linux 13**. Conserva componentes y herramientas de su base y añade una experiencia visual propia. Debian13

Esta entrega reúne la ISO más reciente, configuraciones de escritorio, recetas históricas de construcción y herramientas

## El escritorio, a tu estilo

| Detalle | En esta compilación |
| --- | --- |
| Reloj | Conky dinámico de 12 horas: horas rojas, minutos azules y fecha verde |
| Panel | Barra inferior con lanzadores centrados y área de notificación |
| Cursor | `RedCursor` rojo neón de 24 px |
| Escritorio | Tema oscuro, fondo DC y superficie sin iconos |
| Terminal | Identidad ASCII DC, alias y menú de utilidades |
| Medio | ISO x86_64 con entradas de arranque BIOS y UEFI |

![Vista de DC-Linux con reloj de colores y panel centrado](assets/desktop-preview.png)

*Captura de una sesión Xfce en pantalla virtual, no una prueba en hardware real. La portada superior es arte del proyecto.*

## Herramientas incluidas

La imagen incorpora **Arduino IDE 2.3.10**, **FreeCAD 1.0.2** y **balenaEtcher 2.1.9**, además de Firefox, Thunar, Xfce Terminal y utilidades como GNOME Boxes, QEMU/libvirt, Wine y Ranger. Consulta versiones, procedencia y límites en [Componentes](docs/COMPONENTES.md).

**RetroPie es un acceso al proyecto/configurador oficial, no una instalación completa de emuladores. No se incluyen ROMs ni BIOS de juegos.** La presencia de paquetes y lanzadores 

## Descargar y dejar lista la ISO

| Build segura actual | `v1.0-reloj-neon` |
| --- | --- |
| Archivo final | `DC-Linux-1.0-x86_64-reloj-24h-colores-cursor-neon-seguro.iso` |
| Tamaño | 4,581,752,832 bytes — aproximadamente 4.58 GB / 4.27 GiB |
| Distribución | Tres partes `...-seguro.iso.part01` a `part03`, `release-manifest-seguro.json` y checksums en [GitHub Releases](https://github.com/dcg0/DC-linux-OS/releases/tag/v1.0-reloj-neon) |

El repositorio y el release **siguen siendo privados**; el release permanece en borrador y no se publicó. Inicia sesión con una cuenta autorizada. El ZIP automático de “Source code” contiene las fuentes, **no la ISO**.

La ISO segura excluye la clave privada de firma DKMS y conserva el certificado público. La versión histórica anterior y sus partes permanecen sin cambios para preservar el historial; **no redistribuyas esa ISO anterior**, porque contiene la clave privada previa. Usa la variante `-seguro.iso`.

### Ruta rápida para la ISO segura

1. Descarga las tres partes `DC-Linux-1.0-x86_64-reloj-24h-colores-cursor-neon-seguro.iso.part01`, `...part02` y `...part03`, junto con `release-manifest-seguro.json`, `SHA256SUMS.seguro`, el checksum `.iso.sha256` e `iso_release.py` en una misma carpeta.
2. Necesitas espacio para las partes y otros 4.58 GB para la ISO final. No reconstruyas sobre FAT32: el archivo supera su límite por archivo.
3. Desde esa carpeta, ejecuta con **Python 3.8 o posterior**:

```bash
python3 iso_release.py join --manifest release-manifest-seguro.json --output-dir .
```

En Windows usa `py -3` en lugar de `python3`. La utilidad verifica el tamaño y SHA-256 de cada parte y de la ISO final, sin sobrescribir una ISO existente ni borrar las partes.

<details>
<summary>Descarga con GitHub CLI, si ya tienes acceso</summary>

```bash
gh release download v1.0-reloj-neon --repo dcg0/DC-linux-OS --dir descarga \
  --pattern '*neon-seguro.iso.part*' --pattern 'release-manifest-seguro.json' \
  --pattern 'SHA256SUMS.seguro' --pattern '*neon-seguro.iso.sha256' --pattern 'iso_release.py'
python3 descarga/iso_release.py join --manifest descarga/release-manifest-seguro.json --output-dir descarga
```
</details>

**SHA-256 de la ISO segura final:**

```text
b07bb48d68d068f06fdf72f30f422832b7b6fe6912634151a1d3e71dfaa57c78
```

[Guía completa de descarga, unión manual y verificación →](docs/DESCARGA.md)

## Probar antes de instalar

Empieza en una máquina virtual o en una sesión live. Para USB, usa un dispositivo de **8 GB o más** y una herramienta de grabación de imágenes. **La escritura borra el contenido del dispositivo seleccionado**: confirma cuál es tu USB y respalda tus datos antes de usar el instalador heredado de MX Linux.

Hay evidencia de integridad, estructura de arranque y vista previa gráfica. **No hay certificación de compatibilidad de hardware, Secure Boot, instalación en disco ni funcionamiento completo de todas las aplicaciones.** Lee [Validación y límites](docs/VALIDACION.md).

## Dentro del repositorio

```text
assets/               Portada, presentación, vista previa, fondo y logo
config/               Snapshot de Conky, Xfce, cursor, lanzadores y terminal
scripts/historical/   Recetas originales de remasterización
scripts/security/     Hardening de rootfs y construcción/verificación de ISO segura
tools/                División, reconstrucción y verificación de ISO
tests/                Pruebas locales de las herramientas
checksums/            SHA-256 de las ISO segura e histórica
release/              Manifiestos y checksums seguros e históricos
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
