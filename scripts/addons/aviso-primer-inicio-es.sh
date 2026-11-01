#!/usr/bin/env bash
set -euo pipefail

MOUNTS_FILE=${DC_LINUX_PROC_MOUNTS:-/proc/mounts}
[[ -r "$MOUNTS_FILE" ]] || exit 0
# La cuenta Live es temporal: nunca mostrar el aviso ni crear su marca allí.
if awk '$2 == "/live/linux" && $3 == "squashfs" { found=1 } END { exit !found }' "$MOUNTS_FILE"; then
    exit 0
fi
[[ -n "${HOME:-}" && -d "$HOME" ]] || exit 0
MARKER=${XDG_CONFIG_HOME:-"$HOME/.config"}/dc-linux/aviso-complemento-visto
[[ ! -e "$MARKER" ]] || exit 0
command -v yad >/dev/null || exit 0

set +e
yad --question --center --width=620 --title='Completa tu sistema' \
    --text='<b>Descarga aplicaciones para completar tu sistema</b>\n\nEsta ISO ligera deja fuera LibreOffice, Thunderbird, Java JDK, VLC y RetroPie.\n\nPulsa «Descargar e instalar» para abrir el complemento. Las cuatro aplicaciones APT se instalarán solo después de confirmar y autorizar sudo. RetroPie se descarga aparte desde su configurador oficial y requiere una confirmación adicional. Su compatibilidad con MX/Debian 13 no está certificada.' \
    --button='Ahora no:1' --button='Descargar e instalar:0'
answer=$?
set -e
mkdir -p "$(dirname "$MARKER")"
if [[ $answer -eq 0 ]]; then
    if command -v xfce4-terminal >/dev/null; then
        xfce4-terminal --disable-server --title='Complemento' --hold \
            --execute /usr/local/bin/dc-linux-completar-sistema &
    else
        yad --error --center --title='No se pudo abrir el complemento' \
            --text='Abre «Complemento de aplicaciones» desde el menú del sistema instalado.'
    fi
fi
# El aviso es de una sola vez; el complemento permanece disponible en el menú.
touch "$MARKER"
