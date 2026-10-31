# Configuración del escritorio

Este directorio conserva un snapshot pequeño de la personalización, no el perfil personal completo de una sesión.

| Ruta | Uso |
| --- | --- |
| `conky-clock.conf` | Reloj final en `/usr/share/dc-linux/` del sistema objetivo |
| `conky-startup.sh` | Arranque del reloj, basado en el script de MX Conky del rootfs |
| `autostart/conky.desktop` | Autoinicio que invoca `/usr/share/mx-conky-data/conky-startup.sh` |
| `xfce4/` | Defaults de panel, escritorio, cursor y lanzadores del esqueleto de usuario |
| `cursor/RedCursor/` | Tema de cursor; alias de `left_ptr` e herencia de Adwaita |
| `applications/` | Lanzadores de las aplicaciones integradas |
| `shell/` | Alias, menú y logo ASCII de terminal |

Estos archivos no se instalan automáticamente. Revisar y adaptar rutas, usuario, permisos y dependencias antes de aplicar cambios a otro sistema. El reloj final se obtuvo del rootfs de la compilación `reloj-neon`, no del archivo Conky antiguo del área de trabajo.
