# Historial de cambios

## Variante ligera en español — `v1.0-reloj-neon`

### Sistema y escritorio

- Idioma predeterminado español de México (`es_MX.UTF-8`) y teclado latinoamericano; Firefox solicita español de México y conserva la página de inicio configurada.
- Reloj de 12 horas con AM/PM, horas rojas, minutos azules y fecha verde; se conservan tema oscuro, fondo, lanzadores centrados, escritorio sin iconos y puntero rojo de 24 px.
- Se retiran de la ISO LibreOffice, Thunderbird, Java JDK, VLC y RetroPie. El aviso de primer inicio instalado permite descargar el complemento, pero solo instala aplicaciones tras confirmación; RetroPie requiere otra confirmación.
- Se conservan Arduino IDE 2.3.10, FreeCAD 1.0.2, balenaEtcher 2.1.9, GNOME Boxes/QEMU y Wine.

### Seguridad y distribución

- Sin cuentas personales preconfiguradas, sin contraseña compartida y sin inicio automático; `root` bloqueado y sesión invitada temporal manual para el sistema en vivo.
- La clave privada DKMS no se incluye en la ISO; el certificado público permanece. Se programan las actualizaciones de seguridad de APT y Firefox se mantiene dentro de las actualizaciones del paquete MX/APT.
- ISO `DC-limux-OS.iso`, de 4,299,620,352 bytes, SHA-256 `82e4ca34053ae6e9139473dd9b266c189fcec98ae9f50a290c168ce8f66399d7`; se distribuye en tres partes con manifiesto y sumas de verificación.
- README en español con portada nueva, guías de descarga, compilación, componentes y validación; complemento postinstalación comprimido y documentado.
- Las ocho pruebas locales de división, reconstrucción y verificación pasan. La revisión estática confirma contenido SquashFS y entradas BIOS/UEFI; no se declara una prueba de arranque real, arranque seguro ni compatibilidad universal.
- El repositorio y la versión de GitHub permanecen privados; la versión se mantiene en borrador. Las ISO y archivos anteriores se conservan.

## 1.0 — compilación `reloj-neon` (histórico)

### Escritorio

- Reloj Conky de 24 horas, tamaño ampliado y colores independientes para hora, minutos y fecha.
- Cursor rojo neón de tamaño estándar de 24 px.
- Escritorio sin iconos y lanzadores centrados en el panel inferior.
- Personalización oscura y recursos de identidad DC.
- Integración de aplicaciones y acceso al configurador/proyecto oficial de RetroPie, sin ROMs ni BIOS.

### Repositorio y distribución

- README en español con portada aportada por el autor, insignias y captura del escritorio.
- Configuraciones finales, recetas históricas, metadatos y documentación de límites de validación.
- ISO distribuida mediante tres archivos de versión, con SHA-256 por parte y del archivo completo.
- Utilidad portable de división, unión y verificación con pruebas locales.
- Exclusión de ISO y binarios pesados del historial de Git.

La versión histórica no declara compatibilidad universal, arranque seguro validado ni construcción bit a bit reproducible. Las compilaciones anteriores permanecen fuera de este repositorio; el registro inicial se conserva en el historial de Git.
