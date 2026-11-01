# Componentes de la ISO ligera

Las versiones describen los archivos integrados en esta compilación y no prometen ser las últimas disponibles. DC-Linux es una remasterización personal; no es una edición oficial de MX Linux, Debian ni de las aplicaciones incluidas.

## Base, idioma y escritorio

La base es **MX Linux 25.3 Xfce x64 / Debian GNU/Linux 13**, con componentes del sistema en vivo de MX/antiX. El idioma predeterminado es español de México (`es_MX.UTF-8`), el teclado es latinoamericano y Firefox solicita el idioma `es-MX`. Se conserva la página de inicio configurada de Firefox.

Las traducciones disponibles se priorizan, pero algunas cadenas técnicas o de terceros pueden continuar en inglés. No se eliminaron diccionarios ingleses ni componentes de escritorio para forzar una traducción incompleta.

El escritorio conserva un tema oscuro, el fondo actual, un escritorio sin iconos, lanzadores centrados, cursor rojo neón `RedCursor` de 24 px y reloj de 12 horas con AM/PM: horas rojas, minutos azules y fecha verde.

## Aplicaciones que siguen dentro de la ISO

| Aplicación | Integración | Procedencia |
| --- | --- | --- |
| Arduino IDE 2.3.10 | AppImage x86_64 en `/opt/arduino-ide` con lanzador | [Arduino IDE](https://github.com/arduino/arduino-ide/releases/tag/2.3.10) |
| FreeCAD 1.0.2 | AppImage x86_64 en `/opt/freecad` con lanzador | [FreeCAD Bundle](https://github.com/FreeCAD/FreeCAD-Bundle/releases/tag/1.0.2) |
| balenaEtcher 2.1.9 | Paquete Linux x64 en `/opt/balenaEtcher-linux-x64` | [Etcher](https://github.com/balena-io/etcher/releases/tag/v2.1.9) |
| GNOME Boxes, QEMU y libvirt | Paquetes de la base; la virtualización depende de CPU/firmware y permisos | [Boxes](https://apps.gnome.org/Boxes/) / [QEMU](https://www.qemu.org/) |
| Wine / Wine32 | Paquetes de la base; la compatibilidad depende de cada programa | [Wine](https://www.winehq.org/) |
| Firefox, Thunar, Xfce Terminal y Ranger | Aplicaciones de la base y utilidades del escritorio | Proyectos originales y repositorios de la base |

La existencia de un paquete o lanzador no equivale a una prueba funcional en todo hardware. Boxes requiere virtualización y almacenamiento adecuados; Etcher escribe dispositivos y debe usarse con cuidado; Wine no garantiza compatibilidad con todo el software de Windows.

## Aplicaciones que se ofrecen después de instalar

Para reducir el tamaño de la ISO, no se integran estas aplicaciones:

- **LibreOffice**, con traducción y ayuda en español.
- **Thunderbird**, con paquete de idioma español de México.
- **Java JDK**, desde los repositorios configurados.
- **VLC**, con traducciones disponibles.
- **RetroPie-Setup**, descargado desde su repositorio oficial tras una confirmación aparte.

Después de instalar el sistema, el primer inicio muestra una sola vez un aviso en español con el botón «Descargar e instalar». El aviso se omite en la sesión en vivo. Para las cuatro aplicaciones APT se exige confirmar y autorizar `sudo`; RetroPie tiene una segunda confirmación y su configurador pide las decisiones de instalación. La documentación oficial describe Ubuntu y derivados de Debian, pero no certifica MX Linux 25/Debian 13. No se incluyen ROMs ni BIOS.

## Seguridad, actualizaciones y procedencia

No hay una cuenta personal preconfigurada; `root` está bloqueado, LightDM no inicia sesión automáticamente y la sesión invitada en vivo es temporal y manual. La instalación permite crear una cuenta personal. APT tiene actualizaciones de seguridad programadas. La clave privada DKMS se excluye de la ISO nueva; se conserva su certificado público.

Consulta los enlaces, licencias y hashes de payloads en [fuentes de terceros](../metadata/third-party-sources.md), [app-sources.json](../metadata/app-sources.json), [RetroPie Debian/Ubuntu](https://retropie.org.uk/docs/Debian/) y el [repositorio oficial RetroPie-Setup](https://github.com/RetroPie/RetroPie-Setup).

Cada componente conserva su licencia, marcas y avisos. No se asigna una licencia global nueva al contenido de la ISO.
