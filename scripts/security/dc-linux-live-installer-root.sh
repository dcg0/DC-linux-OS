#!/usr/bin/env bash
set -euo pipefail

fail() {
    printf '%s\n' "$1" >&2
    exit 1
}

[[ ${EUID:-$(id -u)} -eq 0 ]] || fail 'The installer helper must run through its scoped PolicyKit action.'
[[ $# -eq 0 ]] || fail 'Arguments are not supported.'
[[ ${PKEXEC_UID:-} =~ ^[1-9][0-9]*$ ]] || fail 'A non-root local session is required.'
getent passwd "$PKEXEC_UID" >/dev/null || fail 'The requesting session account is not available.'
caller_groups=$(id -nG "$PKEXEC_UID" 2>/dev/null) || fail 'Could not verify the requesting session.'
case " $caller_groups " in
    *' sudo '*|*' wheel '*) fail 'Administrator sessions are not accepted by this live-only helper.' ;;
esac

# This fixed helper is usable only from the live image and local X display.
awk '$2 == "/live/linux" && $3 == "squashfs" { found=1 } END { exit !found }' /proc/mounts || fail 'The live installer is unavailable outside the live image.'
[[ ${DISPLAY:-} =~ ^:[0-9]+(\.[0-9]+)?$ ]] || fail 'A local X11 display is required.'
[[ -n ${XAUTHORITY:-} && -f ${XAUTHORITY} && -r ${XAUTHORITY} ]] || fail 'The live display authorization file is unavailable.'
[[ -x /usr/bin/yad && -x /usr/bin/minstall ]] || fail 'Required installer components are missing.'

install -d -o root -g root -m 0700 /run/user/0
gui_env=(/usr/bin/env -i
    PATH=/usr/bin:/usr/sbin:/bin:/sbin
    HOME=/root USER=root LOGNAME=root
    DISPLAY="$DISPLAY" XAUTHORITY="$XAUTHORITY"
    XDG_RUNTIME_DIR=/run/user/0
    DBUS_SESSION_BUS_ADDRESS=unix:path=/run/dbus/system_bus_socket
    LANG=C.UTF-8)

# Require a visible, explicit action before running the disk-writing installer.
if ! "${gui_env[@]}" /usr/bin/yad \
    --center --question --no-markup --width=520 \
    --title='Instalador de DC Linux' \
    --text='El instalador puede modificar o borrar las particiones que selecciones. ¿Deseas abrirlo? No se aplicarán cambios hasta que los confirmes dentro del instalador.' \
    --button='Cancelar:1' --button='Continuar:0'; then
    exit 0
fi

cd /usr/bin
exec "${gui_env[@]}" /usr/bin/minstall
