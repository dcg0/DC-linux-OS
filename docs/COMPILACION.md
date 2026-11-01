# Compilación de la variante ligera en español

## Alcance

La receta construye una ISO nueva desde un rootfs preparado y una ISO base local. No es una instalación desde cero ni garantiza reproducibilidad bit a bit. La salida tiene un nombre distinto (`DC-limux-OS.iso`) y no sobrescribe ninguna versión histórica.

El repositorio y el release de GitHub se mantienen privados. No ejecutes las recetas históricas para producir una ISO distribuible: son referencias del proceso anterior y no aplican las comprobaciones actuales de seguridad.

## Cambios aplicados al rootfs

En el rootfs de trabajo se retiraron mediante APT únicamente LibreOffice, Thunderbird, Java JDK, VLC y el acceso de RetroPie. La simulación de APT se revisó antes de aplicar la purga. Se conservaron Arduino IDE, FreeCAD 1.0.2, balenaEtcher, GNOME Boxes/QEMU, Wine, diccionarios ingleses y los componentes del escritorio.

`prepare-accountless-live.sh` deja `root` bloqueado, elimina las cuentas de demostración y respaldo de la imagen, desactiva el inicio automático, habilita una sesión invitada temporal para el sistema en vivo, limita el lanzador del instalador y limpia identificadores/estado previo. Configura español de México, teclado latinoamericano, Firefox con idioma solicitado `es-MX` y el aviso de primer inicio que solo se copia a cuentas nuevas del sistema instalado.

El complemento de primer inicio no instala aplicaciones al abrirse. LibreOffice, Thunderbird, Java JDK y VLC se ofrecen por APT después de confirmar; RetroPie se descarga desde el repositorio oficial solo tras una confirmación aparte. No se eliminaron diccionarios ingleses para no retirar dependencias del escritorio.

## Construcción

En el entorno que contiene `/workspace/rootfs` y la ISO base segura con su checksum:

```bash
sudo bash scripts/security/prepare-accountless-live.sh /workspace/rootfs
bash scripts/security/build-accountless-iso.sh
```

El constructor revisa cuentas, políticas de APT/Firefox, idioma, escritorio, aplicaciones retenidas y acceso al instalador antes de empaquetar. Crea una SquashFS nueva, excluye `var/lib/dkms/mok.key` y los homes retirados, y conserva el certificado público DKMS. Después reemplaza el linuxfs de la ISO base, sin tocar esa ISO original.

Las comprobaciones finales verifican el SquashFS completo, la suma de verificación del contenido integrado —incluidas extensiones ISO9660 múltiples—, la suma de la ISO final y las entradas El Torito BIOS y UEFI. La validación estática no sustituye una prueba de arranque real.

## Requisitos y límites

Se necesitan Bash, Python 3, `mksquashfs`, `unsquashfs`, `xorriso`, `sha256sum`, `md5sum`, `findmnt`, `sudo` y `chroot`, además de espacio libre en `/workspace` y `/dev/shm`. El script se niega a sobrescribir artefactos existentes o a empaquetar montajes activos.

Si una compilación se interrumpe, revisa sus salidas parciales antes de reintentar. No borres ni reemplaces ISOs anteriores para recuperar espacio sin comprobar primero su identidad. La ruta y checksum de la base usada están especificados por el constructor; verifica que ambos existan antes de ejecutar.

```bash
python3 -m unittest discover -s tests -v
for script in scripts/security/*.sh scripts/addons/*.sh; do bash -n "$script" || exit 1; done
```

Las recetas originales están en `scripts/historical/`; no son un proceso integral listo para repetir y no deben usarse para distribuir otra variante segura.
