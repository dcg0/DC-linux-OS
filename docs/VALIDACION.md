# Qué está validado y qué falta

La compilación segura sigue siendo **experimental**. Estas comprobaciones distinguen la evidencia real de lo que todavía no se ha probado.

## Comprobaciones disponibles

| Comprobación | Evidencia y alcance |
| --- | --- |
| Integridad de ISO segura | SHA-256 `b07bb48d68d068f06fdf72f30f422832b7b6fe6912634151a1d3e71dfaa57c78`; tamaño de 4,581,752,832 bytes |
| SquashFS embebida | [Informe seguro](../metadata/squashfs-info-secure.txt): superblock válido, formato 4.0 y compresión zstd |
| Payload completo en ISO | SHA-256 y MD5 de la SquashFS coinciden con la fuente después de leer las dos extensiones ISO9660; tamaño verificado: 4,504,301,568 bytes |
| Estructura de arranque | [Informe xorriso seguro](../metadata/boot-report-secure.txt): entradas El Torito BIOS y UEFI, MBR/isohybrid/GPT, volumen `DCLINUX10` |
| Cuentas y autologin | `root` y `demo` bloqueados; `DC` conservado como administrador con su contraseña sin cambios; LightDM permite inicio manual, no autologin |
| Actualizaciones | APT diario y actualizaciones desatendidas habilitados; origen MX permitido y Firefox no excluido. Firefox usa el canal APT de MX; su actualizador interno sigue deshabilitado por la política del paquete |
| Clave de firma | La clave privada DKMS no está en la nueva SquashFS; el certificado público permanece. También se retiraron claves de prueba de documentación |
| Configuración gráfica | Snapshot del rootfs y [captura virtual Xfce](../assets/desktop-preview.png): reloj 24 h, rojo/azul/verde, cursor, tema oscuro, escritorio sin iconos y panel centrado |
| Transporte en partes | [Manifiesto seguro](../release/release-manifest-seguro.json) y [checksums de partes](../release/SHA256SUMS.seguro) registran orden, tamaño y hashes |
| Utilidad de reconstrucción | Ocho pruebas locales cubren reconstrucción, corrupción, partes faltantes, archivos existentes, hashes erróneos y rutas inseguras |

El reporte El Torito identifica `/boot/isolinux/isolinux.bin` para BIOS y `/boot/grub/efi.img` para UEFI. **Que esos cargadores estén presentes no demuestra que un equipo concreto haya arrancado correctamente.** La captura de Xfce usa una pantalla virtual, no una prueba física.

La ISO anterior y sus activos se conservaron intactos por instrucción. Esa versión histórica contiene la clave privada de firma anterior; **no la redistribuyas**. La variante `-seguro.iso` es la que debe usarse. La nueva imagen conserva el certificado público y los módulos firmados.

## No se afirma como comprobado

- Compatibilidad con todas las CPU, GPU, tarjetas Wi-Fi, audio o periféricos.
- Secure Boot, CSM o todos los firmwares UEFI.
- Instalación real en disco, dual boot, recuperación o persistencia.
- Funcionamiento de extremo a extremo de cada aplicación, hardware USB de Arduino o aceleración KVM.
- Ausencia de vulnerabilidades o auditoría de seguridad completa.
- Reproducibilidad bit a bit del proceso original de construcción.

## Lista para próximas pruebas

- [ ] Arranque BIOS en una VM y registro de versión del hipervisor.
- [ ] Arranque UEFI en una VM y registro de configuración.
- [ ] Arranque live en hardware físico, indicando modelo y firmware.
- [ ] Red, audio, gráficos, suspensión y periféricos.
- [ ] Arduino/FreeCAD/Etcher/Boxes/Wine con una tarea de prueba concreta.
- [ ] Instalación sobre un disco de prueba respaldado y primer reinicio.
- [ ] Revisión de avisos/licencias y fuentes correspondientes antes de una redistribución pública.

Guarda resultados concretos, capturas y logs sin datos personales. No marques una prueba como aprobada solo porque un archivo o lanzador existe.
