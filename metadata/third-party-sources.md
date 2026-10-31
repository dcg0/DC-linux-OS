# Fuentes y criterios de integración: DC-Linux

## Arduino IDE
- Ruta elegida: AppImage oficial Linux 64-bit, Arduino IDE 2.3.10, no el paquete `arduino` de Debian (ese paquete es IDE 1.8.19 legado).
- Tamaño publicado por el endpoint oficial: 201,750,502 bytes (~192 MiB); requiere soporte AppImage/FUSE (instalar `libfuse2` si hace falta) y permisos udev/dialout para placas por USB.
- Fuentes: https://www.arduino.cc/en/software/ ; https://support.arduino.cc/hc/en-us/articles/360019833020-Download-and-install-Arduino-IDE ; https://docs.arduino.cc/software/ide-v2/tutorials/getting-started/ide-v2-downloading-and-installing ; https://github.com/arduino/arduino-ide/releases/tag/2.3.10 ; https://downloads.arduino.cc/arduino-ide/arduino-ide_latest_Linux_64bit.AppImage

## FreeCAD
- Versión requerida: 1.0.2; usar el AppImage x86_64 oficial fijado a esa versión, no Debian Trixie 1.0.0.
- Tamaño del AppImage: 795,892,216 bytes (~759 MiB). SHA-256 oficial publicado: `e00be00ad9fdb12b05c5002bfd1aa2ea8126f2c1d4e2fb603eb7423b72904f61`.
- Fuentes: https://github.com/FreeCAD/FreeCAD-Bundle/releases/tag/1.0.2 ; https://github.com/FreeCAD/FreeCAD-Bundle/releases/download/1.0.2/FreeCAD_1.0.2-conda-Linux-x86_64-py311.AppImage ; https://github.com/FreeCAD/FreeCAD-Bundle/releases/download/1.0.2/FreeCAD_1.0.2-conda-Linux-x86_64-py311.AppImage-SHA256.txt ; https://wiki.freecad.org/Install_on_Unix

## balenaEtcher
- Ruta elegida: ZIP oficial Linux x64 de la versión 2.1.9 (evita una posible dependencia Debian no resuelta en el .deb de Trixie).
- Tamaño del ZIP: ~193 MB. SHA-256 oficial: `21ac9eb72a3f4d737623f85fc5ddd4073febb08b40e601b8051e99634da4fb09`.
- Fuente: https://github.com/balena-io/etcher/releases/tag/v2.1.9 ; https://github.com/balena-io/etcher/releases/download/v2.1.9/balenaEtcher-linux-x64-2.1.9.zip ; https://www.balena.io/etcher

## RetroPie
- No hay paquete Debian Trixie amd64 ni artefacto oficial preconstruido x86_64. La vía para PC es el repositorio oficial RetroPie-Setup; el soporte citado se centra en Ubuntu/Debian derivado, no confirma MX/Debian Trixie amd64. La guía de Debian describe una instalación básica de 32 bits.
- Se puede incluir el programa/setup oficial y dependencias, pero solo afirmar que el frontend/núcleos están preinstalados si una prueba real completa su instalación y verificación. ROM/BIOS no se incluyen.
- Fuentes: https://retropie.org.uk/docs/Debian/ ; https://github.com/RetroPie/RetroPie-Setup ; https://retropie.org.uk/download/

## GNOME Boxes
- Paquete Debian Trixie amd64: `gnome-boxes` 48.0-3+b1. Instalar desde APT; las dependencias incluyen libvirt/QEMU y servicios gráficos.
- Boxes puede abrirse sin aceleración, pero para ejecutar máquinas virtuales de forma práctica requiere VT-x/AMD-V habilitado, `/dev/kvm` y libvirt funcionando; las VMs requieren almacenamiento persistente.
- Fuentes: https://packages.debian.org/trixie/gnome/gnome-boxes ; https://help.gnome.org/gnome-boxes/system-requirements.html ; https://help.gnome.org/gnome-boxes/virtualization.html ; https://wiki.debian.org/KVM

## Neofetch
- El repositorio upstream es un script Bash (Bash 3.2+), con soporte de archivo ASCII personalizado. El proyecto upstream está archivado; usar la versión oficial publicada (v7.1.0) y registrar su procedencia.
- El wiki documenta configuración de usuario en `$HOME/.config/neofetch/config.conf`, configuración global en `/etc/neofetch/config.conf`, y personalización del bloque `print_info()`. Para no fijar especificaciones, conservar las funciones predeterminadas `distro`, `kernel`, `uptime`, `packages`, `shell`, `resolution`, `de`, `wm`, `cpu`, `gpu`, `memory`, etc.; cambiar solo el arte ASCII/logo de DC.
- Fuentes oficiales: https://github.com/dylanaraps/neofetch ; https://github.com/dylanaraps/neofetch/wiki/Customizing-Info ; https://github.com/dylanaraps/neofetch/wiki/Getting-Started


## Artefacto exacto usado en esta compilación
- Arduino IDE 2.3.10 descargado desde https://downloads.arduino.cc/arduino-ide/arduino-ide_2.3.10_Linux_64bit.AppImage; SHA-256 calculado: `79c8590a1744c220d72cbed0ea91c6e2a7f4594292699b2fb3364ebd713cd566`. FreeCAD 1.0.2 y Etcher 2.1.9 se verificaron contra los SHA-256 publicados indicados arriba.


## Permisos del sandbox de Etcher
- La prueba del paquete ZIP confirmó que Chromium exige `chrome-sandbox` propiedad de root y modo `4755`; se mantiene el sandbox y el programa se ejecuta como usuario normal, sin `--no-sandbox`. Instrucción detallada en el foro de balena: https://forums.balena.io/t/difficulties-running-etcher-on-kubuntu-24-04/371268/5
