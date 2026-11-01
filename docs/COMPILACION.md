# Fuentes y compilación

## Qué permite este repo

Aquí se conserva el material pequeño que personalizó DC-Linux: arte, configuraciones finales, scripts de remasterización y metadatos del artefacto. La ISO completa se distribuye en Releases, fuera del historial de Git.

**Todavía no existe una receta hermética de construcción desde cero ni una garantía de reproducibilidad bit a bit.** Los scripts históricos son evidencia y punto de partida técnico, no una orden para ejecutarlos todos en secuencia sobre tu equipo principal.

## Mapa de las fuentes

- `config/conky-clock.conf`: reloj final de 24 horas y colores, copiado del rootfs que originó la última ISO.
- `config/xfce4/`: defaults finales del esqueleto de usuario: panel, escritorio, cursor y lanzadores.
- `config/cursor/RedCursor/`: tema binario de cursor y alias; su generación está en `apply_real_desktop_changes.py`.
- `config/applications/` y `config/shell/`: lanzadores, alias, menú de terminal y arte ASCII.
- `assets/`: portada aportada por el autor, vista previa, fondo y logo.
- `scripts/historical/`: copias de las recetas originales, sin ejecutarlas al clonar.
- `metadata/third-party-sources.md`: notas de procedencia, versiones y hashes de los binarios de aplicaciones usados.

El `dc-linux-conky-clock.conf` antiguo que existía en el área de trabajo no se usa como configuración final: el snapshot versionado es el que contiene `size=62`, `%H`, `%M` y los colores de esta entrega.

## Entorno que usaron las recetas

Las recetas apuntan a `/workspace/rootfs`, `/workspace/iso-tree`, ISOs base con nombres concretos y temporales de `/dev/shm`. La receta inicial también referencia `/home/ubuntu/upload/1000053771.png`; el logo se conserva en `assets/dc-linux-logo-original.png` para adaptar esa ruta en una copia de trabajo.

Necesitan un rootfs ya preparado y, según la fase, herramientas como:

- Bash, Python, Pillow y pycdlib.
- `mksquashfs`, `unsquashfs`, `xorriso`, `sha256sum`, `md5sum`, `findmnt` y `sudo`/`chroot`.
- Xfce, Conky, `xcursorgen` y fuentes Noto Sans dentro del sistema objetivo.
- Para las capturas: Xvfb, D-Bus, `wmctrl` y `xdotool`.
- Para las aplicaciones: APT, repositorios configurados, arquitectura i386 donde corresponda, y AppImages/ZIPs previamente descargados.

La personalización también presupone el usuario `DC` con UID/GID `1001`. La instalación temporal de paquetes modifica DNS y `policy-rc.d` dentro del rootfs y luego intenta restaurarlos. Debe revisarse en un entorno de trabajo aislado y con copias de seguridad.

## Secuencia histórica, no automatización turnkey

1. Preparar el árbol de MX Linux y aplicar la identidad inicial (`apply_dc_linux.py`).
2. Integrar las aplicaciones y recursos con las recetas de instalación y variantes `apps`/`azul`.
3. Aplicar el escritorio final (`apply_real_desktop_changes.py`).
4. Empaquetar con `build-dclinux-clock-color-center.sh`, que utiliza la ISO `apps-azul-home-retropie` como base de arranque.
5. Revisar SquashFS, el contenido embebido, el informe El Torito y el checksum final.

No se incluyen en Git el rootfs completo, las ISOs base anteriores, los paquetes descargados ni los intermediarios SquashFS. Las versiones de APT, el estado del rootfs, fechas, permisos, orden de archivos y parámetros de compresión pueden alterar el resultado.

**Nunca empaquetes `/proc`, `/sys`, `/dev` o una sesión gráfica/chroot activa dentro del rootfs.** Las recetas finales incluyen comprobaciones contra montajes y procesos activos, además de negarse a sobrescribir determinados artefactos; no sustituyen una revisión de las rutas y permisos.

## Construcción segura de la variante actual

Para el rootfs y la ISO base preparados en este entorno, la secuencia versionada es:

```bash
sudo scripts/security/harden-rootfs.sh
bash scripts/security/build-secure-iso.sh
```

La primera receta conserva la contraseña existente de `DC`, lo hace administrador, bloquea `root`/`demo`, desactiva autologin y activa actualizaciones APT programadas. La segunda crea una **ISO con nombre distinto**, verifica las cuentas, la página de inicio y las preferencias gráficas, reconstruye SquashFS y comprueba el arranque BIOS/UEFI y el checksum del contenido completo embebido, incluyendo archivos ISO9660 de varias extensiones.

La clave MOK privada de origen se conserva dentro del rootfs de trabajo para no alterar la fuente ni las ISOs anteriores; `build-secure-iso.sh` excluye explícitamente `var/lib/dkms/mok.key` sólo al empaquetar esta nueva ISO y mantiene el certificado público. **No publiques la clave del rootfs ni redistribuyas las ISOs históricas que la contienen.** Para generar una variante distribuible no ejecutes las recetas de `scripts/historical/`: esas copias son sólo referencia y no incluyen la exclusión de seguridad actual.

El constructor se niega a sobrescribir sus salidas. Necesita la ISO base `DC-Linux-1.0-x86_64-panel-inferior-apps-azul-home-retropie.iso`, su checksum, un rootfs revisado y espacio libre suficiente tanto en `/workspace` como en `/dev/shm`. Si una ejecución se interrumpe, inspecciona los artefactos parciales antes de reintentar; no borres ni reemplaces una ISO histórica.

## Distribuir otra ISO sin tocar Git

La utilidad nueva solo divide y verifica archivos; no crea una distribución Linux:

```bash
python3 tools/iso_release.py split /ruta/compilacion.iso /ruta/nueva-carpeta \
  --part-size-mib 1500 --expected-sha256 HASH_SHA256_CONOCIDO --tag nueva-etiqueta
```

La carpeta de salida no debe existir. El proceso no modifica la ISO de entrada y genera partes, manifiesto y checksums. Publica esos archivos como assets de una Release y conserva en Git únicamente los metadatos pequeños. No añadas LFS ni servicios facturables sin decidirlo expresamente.

## Pruebas locales

```bash
python3 -m unittest discover -s tests -v
for script in scripts/historical/*.sh scripts/security/*.sh; do bash -n "$script" || exit 1; done
```

Las pruebas de Python cubren reconstrucción, corrupción, partes faltantes, archivos existentes, hashes incorrectos y rutas inseguras. No arrancan la ISO ni validan el instalador.
