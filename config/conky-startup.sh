#!/bin/bash
# Launch the DC-Linux translucent clock by default, preserving a user override.

if [ -f "$HOME/.conky/conky-startup.sh" ]; then
    sh "$HOME/.conky/conky-startup.sh"
    exit 0
fi

# Wait until the Xfce desktop is ready before creating the overlay.
if [ "$XDG_CURRENT_DESKTOP" = "XFCE" ]; then
    while ! pidof xfdesktop >/dev/null; do
        sleep 1
    done
fi

if [ ! -e "$HOME/.cache/fontconfig" ] && [ -d /usr/share/fonts/extra ]; then
    fc-cache -r /usr/share/fonts/extra
fi

sleep 20
killall conky 2>/dev/null || true
conky -c /usr/share/dc-linux/conky-clock.conf &
exit 0
