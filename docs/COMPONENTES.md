# Componentes de esta compilación

Las versiones siguientes describen este build, no prometen ser las últimas versiones disponibles. DC-Linux no es una edición oficial de los proyectos base ni de las aplicaciones.

## Base y escritorio

La metadata local identifica **MX Linux 25.3 Xfce x64 / Debian GNU/Linux 13**, con componentes live de MX/antiX, Xfce, Conky, GRUB/isolinux, fuentes Noto e iconos/temas de sus respectivos proyectos. El nombre visual es DC-Linux 1.0; se conservan los componentes y avisos de la base.

## Aplicaciones integradas

| Aplicación | Integración de este build | Procedencia |
| --- | --- | --- |
| Arduino IDE 2.3.10 | AppImage x86_64 en `/opt/arduino-ide`, con lanzador | [Arduino IDE](https://github.com/arduino/arduino-ide/releases/tag/2.3.10) |
| FreeCAD 1.0.2 | AppImage x86_64 en `/opt/freecad`, con lanzador | [FreeCAD Bundle](https://github.com/FreeCAD/FreeCAD-Bundle/releases/tag/1.0.2) |
| balenaEtcher 2.1.9 | Paquete ZIP Linux x64 integrado en `/opt/balena-etcher` | [Etcher](https://github.com/balena-io/etcher/releases/tag/v2.1.9) |
| GNOME Boxes, QEMU y libvirt | Paquetes Debian y backend de virtualización | [GNOME Boxes](https://apps.gnome.org/Boxes/) / [QEMU](https://www.qemu.org/) |
| Wine / Wine32 | Paquetes Debian y lanzador de configuración | [Wine](https://www.winehq.org/) |
| Firefox, Thunar, Xfce Terminal | Navegador, archivos y terminal de la base/configuración | Proyectos originales y paquetes de la base |
| Ranger, herramientas de terminal y Neofetch | Utilidades, alias y menú con identidad DC | [Ranger](https://github.com/ranger/ranger) / [Neofetch](https://github.com/dylanaraps/neofetch) |

Los hashes de los tres payloads externos están en [app-sources.json](../metadata/app-sources.json). Las [notas originales de integración](../metadata/third-party-sources.md) conservan enlaces, criterios y detalles de permisos.

La presencia de un binario ejecutable y su lanzador se comprueba en las recetas; no equivale a una prueba funcional de todas sus características. Arduino puede necesitar permisos de dispositivo; Boxes necesita virtualización y almacenamiento adecuados; Wine no garantiza compatibilidad con todo software de Windows. Etcher conserva su sandbox: no se recomienda desactivarlo con `--no-sandbox`.

## RetroPie: acceso, no emuladores preinstalados

El lanzador abre el [proyecto oficial RetroPie-Setup](https://github.com/RetroPie/RetroPie-Setup). La imagen no incluye una instalación completa de RetroPie/EmulationStation, núcleos preconfigurados, ROMs ni BIOS. Una instalación posterior requiere red, dependencias y comprobar compatibilidad con la plataforma.

## Licencias

Cada componente conserva su licencia, marcas y avisos. Consulta [NOTICE.md](../NOTICE.md) y los archivos de copyright/licencia dentro del sistema. No se asigna aquí una licencia global a todo el contenido de la ISO.
