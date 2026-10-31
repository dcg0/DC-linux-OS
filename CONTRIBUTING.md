# Contribuir a DC-Linux

Gracias por ayudar a mejorar el proyecto. El repositorio es privado: conserva su visibilidad y no publiques imágenes, enlaces de descarga o contenido de usuario sin autorización de la persona propietaria.

## Antes de enviar un cambio

1. Explica el problema y el cambio propuesto; separa el estilo visual de cambios de paquetes o arranque.
2. Trabaja en una rama y conserva las recetas históricas como referencia. No ejecutes scripts de chroot sobre tu sistema principal.
3. Prueba las utilidades nuevas:

   ```bash
   python3 -m unittest discover -s tests -v
   ```

4. Si cambias el escritorio, aporta una vista previa y especifica si es virtual o de hardware real.
5. Si cambias una ISO, crea una versión nueva, SHA-256 y manifiesto; publica el binario en Releases, no en Git.

## Nunca subir

Tokens, contraseñas, claves, `.env`, sesiones de usuario, rootfs completo, ISOs, máquinas virtuales, AppImages/ZIPs pesados, ROMs o BIOS. Para dependencias externas, registra versión, URL de procedencia y hash.

No habilites Pages, LFS, runners, almacenamiento externo o servicios con facturación sin una decisión expresa. No reescribas el historial ni sustituyas una release existente para esconder cambios.

## Informes útiles

Indica build, checksum, equipo/VM, modo de arranque, pasos para reproducir y resultado observado. No confundas una entrada de menú con una prueba de aplicación. Consulta [Validación](docs/VALIDACION.md) para los límites actuales y [Seguridad](SECURITY.md) para hallazgos sensibles.
