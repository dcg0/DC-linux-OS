#!/usr/bin/env bash
set -euo pipefail
ROOT=/workspace/rootfs
BASE=/workspace/DC-Linux-1.0-x86_64-panel-inferior.iso
BASE_SUM=/workspace/DC-Linux-1.0-x86_64-panel-inferior.iso.sha256
LINUXFS=/workspace/linuxfs-apps-azul
LINUXFS_MD5=/workspace/linuxfs-apps-azul.md5
LINUXFS_INFO=/workspace/linuxfs-apps-azul.info
OUT=/workspace/DC-Linux-1.0-x86_64-panel-inferior-apps-azul.iso
OUT_SUM="$OUT.sha256"
SQUASH_LOG=/workspace/mksquashfs-apps-azul.log
XORRISO_LOG=/workspace/xorriso-apps-azul-build.log
SQUASH_INFO=/workspace/squashfs-info-apps-azul.txt
VERIFY_DIR=/workspace/dclinux-iso-verify-azul
BOOT_REPORT=/workspace/DC-Linux-apps-azul-boot-report.txt

for path in "$LINUXFS" "$LINUXFS_MD5" "$LINUXFS_INFO" "$OUT" "$OUT_SUM" "$SQUASH_INFO" "$VERIFY_DIR"; do
    if [[ -e "$path" ]]; then echo "Refusing to overwrite existing artifact: $path" >&2; exit 1; fi
done
[[ -s "$BASE" && -s "$BASE_SUM" ]]
(cd /workspace && sha256sum -c "$(basename "$BASE_SUM")")

mapfile -t MOUNTS < <(findmnt -rn -o TARGET 2>/dev/null | awk -v root="$ROOT" '$0 == root || index($0, root "/") == 1')
if (( ${#MOUNTS[@]} )); then printf 'Refusing to package mounted paths under rootfs:\n%s\n' "${MOUNTS[*]}" >&2; exit 1; fi
for d in dev proc sys; do
    target=$(findmnt -n -o TARGET -T "$ROOT/$d" 2>/dev/null || true)
    if [[ "$target" == "$ROOT/$d" ]]; then echo "Refusing to package live mount at $target" >&2; exit 1; fi
done
[[ -c "$ROOT/dev/null" && -c "$ROOT/dev/console" && -c "$ROOT/dev/ptmx" ]]
for pdir in /proc/[0-9]*; do
    p=${pdir##*/}
    r=$(sudo readlink "/proc/$p/root" 2>/dev/null || true)
    if [[ "$r" == "$ROOT" ]]; then echo "Refusing to package while target-root process $p is active" >&2; exit 1; fi
done
for p in "$ROOT/opt/retropie-setup" "$ROOT/usr/local/bin/retropie-setup" "$ROOT/usr/share/applications/retropie-setup.desktop"; do
    if sudo test -e "$p"; then echo "RetroPie artifact unexpectedly present: $p" >&2; exit 1; fi
done
[[ -f "$ROOT/usr/share/icons/Papirus-mxbluedark/index.theme" ]]
for profile in \
    "$ROOT/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml" \
    "$ROOT/etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml" \
    "$ROOT/home/DC/.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml"; do
    sudo grep -Fq 'value="Papirus-mxbluedark"' "$profile"
    sudo grep -Fq 'value="Fluent-round-Dark-compact"' "$profile"
done
[[ "$(sudo stat -c '%a' "$ROOT/opt/balenaEtcher-linux-x64/chrome-sandbox")" == 4755 ]]
[[ "$(sudo wc -c < "$ROOT/etc/resolv.conf")" == 0 ]]

# Remove only the empty X11 socket directory left by an isolated preview.
sudo rmdir "$ROOT/tmp/.ICE-unix" 2>/dev/null || true

KB=$(sudo du -skx --apparent-size "$ROOT" | awk '{print $1}')
printf 'Building SquashFS from %s (%s KiB apparent)…\n' "$ROOT" "$KB"
sudo mksquashfs "$ROOT" "$LINUXFS" -noappend -comp zstd -b 262144 -processors 8 -no-progress >"$SQUASH_LOG" 2>&1 &
BUILD_PID=$!
while kill -0 "$BUILD_PID" 2>/dev/null; do
    printf 'SquashFS running: '
    stat -c '%s bytes written' "$LINUXFS" 2>/dev/null || true
    tail -n 1 "$SQUASH_LOG" 2>/dev/null || true
    sleep 20
done
wait "$BUILD_PID"
tail -18 "$SQUASH_LOG"
[[ -s "$LINUXFS" ]]
sudo unsquashfs -s "$LINUXFS" >"$SQUASH_INFO"
grep -Fq 'Found a valid SQUASHFS' "$SQUASH_INFO"
ROOT_WALLPAPER_HASH=$(sha256sum "$ROOT/usr/share/backgrounds/dc-linux-wallpaper-current.png" | awk '{print $1}')
SQUASH_WALLPAPER_HASH=$(unsquashfs -cat "$LINUXFS" usr/share/backgrounds/dc-linux-wallpaper-current.png | sha256sum | awk '{print $1}')
[[ "$ROOT_WALLPAPER_HASH" == "$SQUASH_WALLPAPER_HASH" ]]
unsquashfs -cat "$LINUXFS" etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml >/workspace/xsettings-blue-from-squashfs.xml
grep -Fq 'value="Papirus-mxbluedark"' /workspace/xsettings-blue-from-squashfs.xml
grep -Fq 'value="Fluent-round-Dark-compact"' /workspace/xsettings-blue-from-squashfs.xml
unsquashfs -lln "$LINUXFS" dev >/workspace/linuxfs-apps-azul-dev-list.txt
grep -q 'squashfs-root/dev/null' /workspace/linuxfs-apps-azul-dev-list.txt
printf 'SquashFS readable; wallpaper SHA-256 matches: %s\n' "$ROOT_WALLPAPER_HASH"
HASH=$(sha256sum "$LINUXFS" | awk '{print $1}')
MD5=$(md5sum "$LINUXFS" | awk '{print $1}')
printf '%s  linuxfs\n' "$MD5" >"$LINUXFS_MD5"
printf 'UncompressedSizeKB=%s.00\n' "$KB" >"$LINUXFS_INFO"
printf 'SquashFS SHA-256: %s\nSquashFS MD5: %s\n' "$HASH" "$MD5"

printf 'Building bootable ISO at %s…\n' "$OUT"
xorriso -indev "$BASE" -outdev "$OUT" \
    -map "$LINUXFS" /antiX/linuxfs \
    -map "$LINUXFS_MD5" /antiX/linuxfs.md5 \
    -map "$LINUXFS_INFO" /antiX/linuxfs.info \
    -boot_image any replay >"$XORRISO_LOG" 2>&1 &
ISO_PID=$!
while kill -0 "$ISO_PID" 2>/dev/null; do
    printf 'ISO writing: '
    stat -c '%s bytes written' "$OUT" 2>/dev/null || true
    tail -n 1 "$XORRISO_LOG" 2>/dev/null || true
    sleep 20
done
wait "$ISO_PID"
tail -22 "$XORRISO_LOG"
[[ -s "$OUT" ]]
(cd /workspace && sha256sum "$(basename "$OUT")" | tee "$(basename "$OUT_SUM")")
(cd /workspace && sha256sum -c "$(basename "$OUT_SUM")")
xorriso -indev "$OUT" -report_el_torito plain >"$BOOT_REPORT" 2>&1
grep -Fq '/boot/isolinux/isolinux.bin' "$BOOT_REPORT"
grep -Fq '/boot/grub/efi.img' "$BOOT_REPORT"
printf '%s\n' '--- boot records detected ---'
grep -E 'El Torito img path|Boot record|Volume id' "$BOOT_REPORT"

mkdir -p "$VERIFY_DIR"
xorriso -osirrox on -indev "$OUT" -extract /antiX/linuxfs.md5 "$VERIFY_DIR/linuxfs.md5" >"$VERIFY_DIR/extract-md5.log" 2>&1
cmp -s "$VERIFY_DIR/linuxfs.md5" "$LINUXFS_MD5"
EXPECTED_MD5=$(awk 'NR==1 {print $1}' "$LINUXFS_MD5")
# Free the local compressed intermediate so the full embedded file can be independently extracted and hashed.
rm -f "$LINUXFS"
AVAILABLE_KB=$(df -Pk /workspace | awk 'NR==2 {print $4}')
(( AVAILABLE_KB > 4600000 ))
xorriso -osirrox on -indev "$OUT" -extract /antiX/linuxfs "$VERIFY_DIR/linuxfs" >"$VERIFY_DIR/extract-linuxfs.log" 2>&1
ACTUAL_MD5=$(md5sum "$VERIFY_DIR/linuxfs" | awk '{print $1}')
printf 'Embedded linuxfs MD5: %s\nExtracted linuxfs MD5: %s\n' "$EXPECTED_MD5" "$ACTUAL_MD5"
[[ "$EXPECTED_MD5" == "$ACTUAL_MD5" ]]
sudo unsquashfs -s "$VERIFY_DIR/linuxfs" >"$VERIFY_DIR/embedded-squashfs-info.txt"
grep -Fq 'Found a valid SQUASHFS' "$VERIFY_DIR/embedded-squashfs-info.txt"
EMBEDDED_WALLPAPER_HASH=$(unsquashfs -cat "$VERIFY_DIR/linuxfs" usr/share/backgrounds/dc-linux-wallpaper-current.png | sha256sum | awk '{print $1}')
[[ "$ROOT_WALLPAPER_HASH" == "$EMBEDDED_WALLPAPER_HASH" ]]
unsquashfs -cat "$VERIFY_DIR/linuxfs" etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml >"$VERIFY_DIR/xsettings.xml"
grep -Fq 'value="Papirus-mxbluedark"' "$VERIFY_DIR/xsettings.xml"
grep -Fq 'value="Fluent-round-Dark-compact"' "$VERIFY_DIR/xsettings.xml"
rm -f "$VERIFY_DIR/linuxfs"
(cd /workspace && sha256sum -c "$(basename "$BASE_SUM")")
(cd /workspace && sha256sum -c "$(basename "$OUT_SUM")")
printf 'Embedded wallpaper SHA-256 matches: %s\n' "$EMBEDDED_WALLPAPER_HASH"
printf '%s\n' '--- verified ISO and checksum ---'
ls -lh "$OUT" "$OUT_SUM" "$LINUXFS_MD5" "$LINUXFS_INFO"
printf '%s\n' 'ISO boot report and embedded SquashFS checks passed.'
