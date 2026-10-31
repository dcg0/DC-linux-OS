# Recetas históricas

Estas son copias de los scripts usados durante las etapas de DC-Linux. Se conservan para revisar el proceso, no como una secuencia automática de instalación.

`apply_dc_linux.py` aplica la identidad inicial; `install-rootfs-apps.sh` integra paquetes; las variantes `build-dclinux-apps*` empaquetan etapas anteriores; `apply_real_desktop_changes.py` aplica el reloj/cursor/panel final; `build-dclinux-clock-color-center.sh` crea la ISO de esta entrega. Los scripts `capture-dclinux-preview*` generan capturas en una pantalla virtual.

**No los ejecutes sobre tu sistema principal.** Contienen rutas absolutas a `/workspace`, requieren rootfs y artefactos previos y pueden usar `sudo`, `chroot` y montajes. Algunos pasos suponen un usuario `DC` con UID/GID 1001 y recursos de imágenes previamente preparados.

Antes de adaptar una receta, lee [Compilación](../../docs/COMPILACION.md). La configuración final revisable está en [`config/`](../../config/), y la ISO distribuida se identifica mediante [`release/release-manifest.json`](../../release/release-manifest.json).
