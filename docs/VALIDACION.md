# Qué está validado y qué falta

Esta entrega es **experimental**. El objetivo de estos registros es que puedas distinguir evidencia real de expectativas.

## Comprobaciones disponibles

| Comprobación | Evidencia y alcance |
| --- | --- |
| Integridad de ISO | SHA-256 `df93fdc85fc43933c0e1891ebac1372da2436137796cc16dd10f2875963a277d`, con tamaño de 4,538,105,856 bytes |
| Sistema de archivos | [Informe SquashFS](../metadata/squashfs-info.txt): superblock válido, formato 4.0, compresión zstd |
| Estructura de arranque | [Informe xorriso](../metadata/boot-report.txt): El Torito BIOS y UEFI, MBR/isohybrid/GPT, volumen `DCLINUX10` |
| Configuración gráfica | Snapshot del rootfs y [captura virtual Xfce](../assets/desktop-preview.png): reloj, colores, cursor y panel |
| Transporte en partes | El [manifiesto](../release/release-manifest.json) registra orden, tamaño y SHA-256 de cada parte y del archivo completo |
| Utilidad de reconstrucción | Pruebas locales para recorrido completo, corrupción, partes faltantes, archivos existentes, hash erróneo y rutas inseguras |

El reporte El Torito identifica `/boot/isolinux/isolinux.bin` para BIOS y `/boot/grub/efi.img` para UEFI. **Que esos cargadores estén presentes no demuestra que un equipo concreto haya arrancado correctamente.** La captura de Xfce usa una pantalla virtual, no una cámara ni una prueba física.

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
