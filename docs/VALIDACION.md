# Validación de la ISO ligera en español

La imagen nueva es una compilación experimental. Se revisaron su integridad, el contenido del sistema y las entradas estáticas de arranque. Eso no sustituye las pruebas en una máquina virtual o en hardware.

## Datos de la imagen

| Dato | Resultado |
| --- | --- |
| Archivo | `DC-limux-OS.iso` |
| Tamaño | 4,299,620,352 bytes (4.300 GB / 4.004 GiB) |
| SHA-256 | `82e4ca34053ae6e9139473dd9b266c189fcec98ae9f50a290c168ce8f66399d7` |
| SquashFS integrado | 4,222,185,472 bytes; SHA-256 `dc04f0625ff9e1b3aedc1b2162f061ee08e6760b7a4a90b6d8c9f182b6044353`; MD5 `486aa19fde15ac36d142977d7e2713f4` |
| Verificación | La suma del ISO coincide con su [archivo `.sha256`](../release/DC-limux-OS.iso.sha256); el contenido SquashFS integrado coincide por SHA-256 con la copia local validada |
| Arranque estático | El informe detecta entradas El Torito BIOS e imágenes UEFI, además de MBR/isohybrid/GPT |

La ISO es 282,132,480 bytes (0.263 GiB, 6.16 %) más pequeña que la variante segura anterior. Consulta el [informe de arranque](../metadata/boot-report-ligera-es.txt), los [datos de SquashFS](../metadata/squashfs-info-ligera-es.txt) y el [manifiesto de descarga](../release/release-manifest-ligera-es.json).

## Seguridad y cuentas

La nueva SquashFS no contiene la clave privada DKMS; conserva el certificado público. La comprobación también confirmó que no se empaquetan las carpetas personales anteriores `DC` ni `demo`. `root` queda bloqueado, no hay cuentas normales preconfiguradas y no hay inicio automático. LightDM permite elegir manualmente una sesión invitada temporal para el sistema en vivo. El lanzador del instalador está limitado a esa acción; no abre una consola administrativa general. La persona crea su cuenta durante la instalación.

El aviso de aplicaciones se prepara para cuentas nuevas del sistema instalado y se omite en la sesión en vivo. El complemento no instala nada sin confirmación: cuatro aplicaciones se ofrecen desde APT y RetroPie requiere confirmación separada. Los diccionarios ingleses y los componentes del sistema se conservaron.

## Idioma, aplicaciones y escritorio

Se comprobó que el locale `es_MX.UTF-8` está disponible, que es el idioma predeterminado y que el teclado es latinoamericano. Firefox solicita español de México y mantiene la página de inicio `https://gooey.ai/2/LMDoj`. APT tiene activadas las actualizaciones periódicas de seguridad y Firefox no está excluido de las actualizaciones del paquete MX/APT. Algunas cadenas técnicas o de terceros siguen sin traducción al español; no se afirma una traducción completa de cada aplicación.

La auditoría de SquashFS confirmó las aplicaciones conservadas —Arduino IDE, FreeCAD 1.0.2, balenaEtcher, GNOME Boxes/QEMU y Wine— y que LibreOffice, Thunderbird, Java JDK, VLC y RetroPie no están preinstalados. También revisó el reloj de 12 horas con AM/PM, sus colores, el fondo, el tema oscuro, el puntero rojo de tamaño normal, los lanzadores centrados y la ausencia de iconos en el escritorio.

## Arranque y pruebas

El informe de `xorriso` detecta `/boot/isolinux/isolinux.bin` para BIOS y `/boot/grub/efi.img` para UEFI. El hash del contenido SquashFS se verificó dentro del ISO final. Las ocho pruebas locales de la herramienta de división, unión y verificación pasaron; también pasaron las comprobaciones de sintaxis de los scripts y del manifiesto.

La presencia de cargadores de arranque no demuestra que un equipo concreto arranque correctamente. No se ha probado el arranque real en una máquina virtual o en hardware, ni el arranque seguro, la instalación en disco, el doble arranque, la compatibilidad universal o el funcionamiento de cada aplicación con dispositivos reales.

## Versiones anteriores

Las ISO anteriores se conservaron. La variante segura anterior mantiene su SHA-256 `b07bb48d68d068f06fdf72f30f422832b7b6fe6912634151a1d3e71dfaa57c78`; la imagen histórica de 24 horas mantiene `df93fdc85fc43933c0e1891ebac1372da2436137796cc16dd10f2875963a277d`. Esa ISO histórica anterior a la variante segura contiene la clave privada DKMS previa: consérvala como archivo histórico y no la redistribuyas.
