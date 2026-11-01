#!/usr/bin/env bash
set -euo pipefail

if [[ ${EUID:-$(id -u)} -eq 0 ]]; then
    /usr/bin/yad --error --center --title='Instalador de DC Linux' \
        --text='Abre el instalador desde una sesión live normal, no desde una consola root.' || true
    exit 1
fi
if ! awk '$2 == "/live/linux" && $3 == "squashfs" { found=1 } END { exit !found }' /proc/mounts; then
    /usr/bin/yad --error --center --title='Instalador de DC Linux' \
        --text='El instalador sólo se puede abrir desde la sesión live de DC Linux.' || true
    exit 1
fi

set +e
/usr/bin/pkexec --disable-internal-agent \
    --action-id org.dc-linux.live-installer \
    /usr/local/libexec/dc-linux-live-installer
status=$?
set -e
if (( status != 0 )); then
    /usr/bin/yad --error --center --title='Instalador de DC Linux' \
        --text='No se pudo abrir el instalador. Verifica que estés en la sesión live y vuelve a intentarlo.' || true
fi
exit "$status"
