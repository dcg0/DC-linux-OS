🔗https://dcg0.github.io/El-laboratorio/
<p align="center">
  <img src="assets/portada-dc-linux-es.jpg" alt="Portada en español de DC-Linux" width="100%">
</p>

<h1 align="center">DC-Linux</h1>
<p align="center"><strong>Un sistema Linux ligero, en español de México y con escritorio Xfce de estilo oscuro y neón.</strong></p>

<p align="center">
  <img src="https://img.shields.io/badge/idioma-espa%C3%B1ol%20(M%C3%A9xico)-258FFF?style=for-the-badge" alt="Idioma español de México">
  <img src="https://img.shields.io/badge/escritorio-Xfce-34A7D7?style=for-the-badge&logo=xfce&logoColor=white" alt="Escritorio Xfce">
  <img src="https://img.shields.io/badge/arquitectura-x86__64-6A5ACD?style=for-the-badge" alt="Arquitectura x86_64">
  <img src="https://img.shields.io/badge/arranque-BIOS%20%2B%20UEFI-34E85F?style=for-the-badge" alt="Arranque BIOS y UEFI">
</p>

[![Validación](https://github.com/dcg0/DC-linux-OS/actions/workflows/ci.yml/badge.svg)](https://github.com/dcg0/DC-linux-OS/actions/workflows/ci.yml) [![Política de seguridad](https://img.shields.io/badge/Seguridad-SECURITY.md-157a53?logo=github)](SECURITY.md)

<p align="center">
  <a href="https://github.com/dcg0/DC-linux-OS/releases/tag/untagged-976828405a07079e2fd9"><strong>Descargar la ISO privada</strong></a> ·
  <a href="docs/DESCARGA.md">Unir y verificar</a> ·
  <a href="docs/COMPONENTES.md">Aplicaciones y componentes</a> ·
  <a href="docs/VALIDACION.md">Pruebas y límites</a>
</p>

## Vista previa del escritorio

<p align="center">
  <img src="assets/vista-previa-ligera-es.png" alt="Vista previa estática del escritorio de DC-Linux en español" width="100%">
</p>
<p align="center"><em>Render representativo de la configuración del escritorio; es una captura de un arranque real.</em></p>

 ## Qué incluye

DC-Linux es una remasterización personal basada en **MX Linux 25.3 Xfce x64 / Debian GNU/Linux 13**; no es una edición oficial de MX Linux ni de Debian GNU/Linux. El entorno se entrega como sistema en vivo y conserva el instalador de la distribución base.

La ISO nueva se llama `DC-limux-OS.iso` y mide **4,299,620,352 bytes (4.300 GB / 4.004 GiB)**. La imagen completa y sus sumas de verificación se conservan fuera del historial Git; en GitHub se ofrecen partes menores de 2 GiB y un manifiesto que permite reconstruir y verificar la misma ISO, sin recomprimirla.

## Escritorio en español

| Elemento | Configuración |
| --- | --- |
| Idioma predeterminado | Español de México (`es_MX.UTF-8`); se priorizan las traducciones españolas disponibles |
| Teclado | Latinoamericano, con configuración de primer arranque en español |
| Navegador | Firefox solicita español de México y conserva la página de inicio configurada |
| Reloj | Formato de 12 horas con AM/PM; horas rojas, minutos azules y fecha verde |
| Escritorio | Tema oscuro, fondo actual y superficie sin iconos |
| Panel | Barra inferior con lanzadores centrados |
| Puntero | `RedCursor` neón de tamaño normal (24 px) |

Las traducciones de terceros no son completas en todas las aplicaciones ni en todos los mensajes técnicos; las cadenas disponibles se muestran en español. No se quitaron diccionarios ingleses ni componentes de sistema para forzar una traducción incompleta.

## Cuentas, seguridad y actualización

La imagen no trae una cuenta personal preconfigurada ni una contraseña compartida. `root` queda bloqueado, LightDM no inicia sesión automáticamente y ofrece una sesión invitada temporal manual para usar el sistema en vivo. La cuenta personal se crea durante la instalación; no se configura una contraseña por defecto.

La ISO nueva excluye la clave privada DKMS de firma y conserva el certificado público. Las actualizaciones de seguridad de APT se programan; Firefox recibe sus actualizaciones por APT, y la configuración regional solicita `es-MX`.

## Aplicaciones: qué queda en la ISO

Se conservan **Arduino IDE 2.3.10**, **FreeCAD 1.0.2**, **balenaEtcher 2.1.9**, **GNOME Boxes con QEMU/libvirt** y **Wine**. Consulta procedencia y límites en [Componentes](docs/COMPONENTES.md).

Para reducir el tamaño, se excluyen de la ISO **LibreOffice, Thunderbird, Java JDK, VLC y RetroPie**. Después de instalar el sistema, el primer inicio muestra una sola vez un aviso en español con el botón **«Descargar e instalar»**. Ese aviso no aparece en la sesión en vivo. El complemento queda también disponible en el menú.

Las cuatro primeras aplicaciones se instalan desde los repositorios APT configurados, con traducciones españolas disponibles, y solo tras una confirmación del usuario y autorización habitual de `sudo`. RetroPie se descarga desde el repositorio oficial únicamente tras una confirmación aparte; su configurador certifica expresamente Debian 13. No se incluyen ROMs ni BIOS.

[Descargar el complemento postinstalación](https://github.com/dcg0/DC-linux-OS/releases/download/untagged-976828405a07079e2fd9/dc-linux-complemento-es.tar.gz) · [Verificar su SHA-256](https://github.com/dcg0/DC-linux-OS/releases/download/untagged-976828405a07079e2fd9/dc-linux-complemento-es.tar.gz.sha256)

## Descarga y comprobación

El repositorio y la versión `v1.0-reloj-neon` son privados; la versión se mantiene en borrador, sin publicación pública. En GitHub descarga todas las partes `DC-limux-OS.iso.part*`, el manifiesto `release-manifest-ligera-es.json`, `SHA256SUMS-ligera-es`, la suma de verificación de la ISO y `iso_release.py`. Sigue la [guía de descarga](docs/DESCARGA.md) para reconstruir el archivo y verificar el SHA-256. La ISO completa supera el límite por archivo de FAT32.

El nombre exacto, tamaño y SHA-256 figuran en el manifiesto y en `DC-limux-OS.iso.sha256`. El archivo ZIP que GitHub genera con el «Código fuente» no contiene la ISO. Las versiones históricas se mantienen intactas; las imágenes anteriores a la variante segura.

 ## Alcance de las pruebas

Se comprueban el contenido completo de SquashFS, las sumas de verificación, las políticas de cuentas y actualizaciones, la configuración del escritorio y las entradas de arranque BIOS/UEFI. La presencia de cargadores no demuestra arranque en todo equipo: no afirma compatibilidad universal, arranque seguro, instalación real en disco ni funcionamiento de cada aplicación en cualquier hardware. Lee [Validación](docs/VALIDACION.md).

## Estructura del repositorio

```text
assets/               Portada, fondos y recursos gráficos
config/               Configuración Xfce, Conky, cursor y lanzadores
docs/                 Descarga, compilación, componentes y validación
metadata/             Procedencia y evidencias pequeñas
release/              Manifiestos, sumas de verificación y notas de la versión
scripts/addons/       Aviso de primer inicio e instalador postinstalación
scripts/security/     Preparación segura y construcción de ISO
scripts/historical/   Recetas históricas, solo como referencia
tests/                Pruebas locales de las herramientas
tools/                División, reconstrucción y verificación de ISO
```

Las recetas históricas dependen de un rootfs y de rutas locales: no son una construcción reproducible desde cero. No las ejecutes para generar la ISO distribuible; consulta [Compilación](docs/COMPILACION.md). Para las pruebas de las herramientas:

```bash
python3 -m unittest discover -s tests -v
```

[Colaboración](CONTRIBUTING.md) · [Seguridad](SECURITY.md) · [Licencias y avisos](NOTICE.md) · [Historial de cambios](CHANGELOG.md)

Cada componente conserva sus propias licencias, marcas y avisos. No se asigna una licencia global nueva al conjunto ni se declara afiliación con los proyectos base.

**Proyecto _ Autor: DC laboratory  [dcg0](https://github.com/dcg0).**
> **Nota:** el `.gitignore` de este repositorio sigue el estándar universal de DC-LAB, adaptado a este proyecto conservando sus reglas específicas.
