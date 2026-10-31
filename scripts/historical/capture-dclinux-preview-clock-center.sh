#!/usr/bin/env bash
set -euo pipefail
OVL=/workspace/rootfs
HOME_REL=/tmp/dc-preview-clock-center
HOME_PATH="$OVL$HOME_REL"
DISPLAY_NUM=:186
OUT=/workspace/DC-Linux-vista-previa-reloj-colores-cursor-panel-centrado.png
XVFB_LOG=/workspace/xvfb-preview-clock-center.log
SESSION_LOG=/workspace/xfce-preview-clock-center.log
XVFB_PID=
MOUNTED_PROC=0
MOUNTED_DEV=0
MOUNTED_SYS=0
MOUNTED_X11=0

cleanup() {
    set +e
    for pdir in /proc/[0-9]*; do
        p=${pdir##*/}
        r=$(sudo readlink "/proc/$p/root" 2>/dev/null || true)
        if [[ "$r" == "$OVL" ]]; then sudo kill -TERM "$p" 2>/dev/null || true; fi
    done
    sleep 2
    if [[ "$MOUNTED_X11" == 1 ]]; then sudo umount "$OVL/tmp/.X11-unix" 2>/dev/null || true; fi
    if [[ "$MOUNTED_SYS" == 1 ]]; then sudo umount "$OVL/sys" 2>/dev/null || true; fi
    if [[ "$MOUNTED_DEV" == 1 ]]; then sudo umount "$OVL/dev" 2>/dev/null || true; fi
    if [[ "$MOUNTED_PROC" == 1 ]]; then sudo umount "$OVL/proc" 2>/dev/null || true; fi
    if [[ -n "$XVFB_PID" ]]; then kill -TERM "$XVFB_PID" 2>/dev/null || true; fi
}
trap cleanup EXIT

[[ -d "$OVL" ]]
[[ ! -e "$OUT" ]]
command -v wmctrl >/dev/null
sudo mkdir -p "$HOME_PATH"
sudo cp -a "$OVL/etc/skel/." "$HOME_PATH/"
sudo chown -R 1001:1001 "$HOME_PATH"
sudo chmod 0700 "$HOME_PATH"
sudo install -d -o 1001 -g 1001 -m 0700 "$HOME_PATH/.run" "$HOME_PATH/.cache" "$HOME_PATH/.cache/fontconfig"

Xvfb "$DISPLAY_NUM" -screen 0 1920x1080x24 -ac -nolisten tcp -noreset >"$XVFB_LOG" 2>&1 &
XVFB_PID=$!
sleep 2
kill -0 "$XVFB_PID"

sudo mkdir -p "$OVL/tmp/.X11-unix"
sudo mount --bind /tmp/.X11-unix "$OVL/tmp/.X11-unix"
MOUNTED_X11=1
sudo mount --bind /proc "$OVL/proc"
MOUNTED_PROC=1
sudo mount --bind /dev "$OVL/dev"
MOUNTED_DEV=1
sudo mount --bind /sys "$OVL/sys"
MOUNTED_SYS=1

sudo setsid chroot --userspec=1001:1001 "$OVL" /usr/bin/env \
    -u DBUS_SESSION_BUS_ADDRESS -u XAUTHORITY \
    HOME="$HOME_REL" USER=DC LOGNAME=DC DISPLAY="$DISPLAY_NUM" \
    XDG_CONFIG_HOME="$HOME_REL/.config" XDG_CACHE_HOME="$HOME_REL/.cache" \
    XDG_RUNTIME_DIR="$HOME_REL/.run" \
    /usr/bin/dbus-run-session -- /usr/bin/xfce4-session >"$SESSION_LOG" 2>&1 &
SESSION_PID=$!

sleep 32
for attempt in 1 2 3 4; do
    if DISPLAY="$DISPLAY_NUM" wmctrl -l 2>/dev/null | grep -q 'MX Welcome'; then
        DISPLAY="$DISPLAY_NUM" wmctrl -c 'MX Welcome' || true
        sleep 2
    else
        break
    fi
done
DISPLAY="$DISPLAY_NUM" wmctrl -l >/workspace/xfce-preview-clock-center-windows.txt 2>&1 || true
DISPLAY="$DISPLAY_NUM" xdotool mousemove 1040 520
sudo rm -f "$HOME_PATH/.cache/dc-linux-preview-pointer.png"
sudo chroot --userspec=1001:1001 "$OVL" /usr/bin/env \
    -u DBUS_SESSION_BUS_ADDRESS -u XAUTHORITY \
    HOME="$HOME_REL" USER=DC LOGNAME=DC DISPLAY="$DISPLAY_NUM" \
    XDG_CONFIG_HOME="$HOME_REL/.config" XDG_CACHE_HOME="$HOME_REL/.cache" \
    XDG_RUNTIME_DIR="$HOME_REL/.run" \
    /usr/bin/xfce4-screenshooter --fullscreen --mouse --save "$HOME_REL/.cache/dc-linux-preview-pointer.png"
sudo cp "$HOME_PATH/.cache/dc-linux-preview-pointer.png" "$OUT"
sudo chmod 0644 "$OUT"
identify "$OUT"
printf '\n--- Xfce session processes ---\n'
ps -eo pid,uid,args | grep -E 'xfce4-session|xfdesktop|xfce4-panel|conky' | grep -v grep | head -15 || true
printf '\n--- remaining windows ---\n'
cat /workspace/xfce-preview-clock-center-windows.txt || true
printf '\n--- session log tail ---\n'
tail -12 "$SESSION_LOG" || true
