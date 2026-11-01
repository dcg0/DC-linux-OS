#!/usr/bin/env bash
set -euo pipefail
ROOT=/workspace/rootfs
BASE=/workspace/DC-Linux-1.0-x86_64-panel-inferior-apps-azul-home-retropie.iso
BASE_SUM="$BASE.sha256"
RESUME_SECURE_BUILD=${RESUME_SECURE_BUILD:-0}
LINUXFS=/dev/shm/linuxfs-clock-color-center-secure
LINUXFS_MD5=/workspace/linuxfs-clock-color-center-secure.md5
LINUXFS_INFO=/workspace/linuxfs-clock-color-center-secure.info
OUT=/workspace/DC-Linux-1.0-x86_64-reloj-24h-colores-cursor-neon-seguro.iso
OUT_SUM="$OUT.sha256"
SQUASH_LOG=/workspace/mksquashfs-reloj-24h-colores-secure.log
XORRISO_LOG=/workspace/xorriso-reloj-24h-colores-secure-build.log
SQUASH_INFO=/workspace/squashfs-info-reloj-24h-colores-secure.txt
BOOT_REPORT=/workspace/DC-Linux-reloj-24h-colores-secure-boot-report.txt
EXCLUDE_FILE=/workspace/dc-linux-private-key-exclusions.txt
XSETTINGS_REPORT=/workspace/xsettings-redcursor-from-secure-squashfs.xml

[[ "$RESUME_SECURE_BUILD" == 0 || "$RESUME_SECURE_BUILD" == 1 ]] || { echo 'RESUME_SECURE_BUILD must be 0 or 1.' >&2; exit 1; }
for path in "$LINUXFS_MD5" "$LINUXFS_INFO" "$OUT" "$OUT_SUM" "$BOOT_REPORT" "$EXCLUDE_FILE" "$XSETTINGS_REPORT"; do
    if [[ -e "$path" ]]; then echo "Refusing to overwrite existing artifact: $path" >&2; exit 1; fi
done
if [[ "$RESUME_SECURE_BUILD" == 1 ]]; then
    [[ -s "$LINUXFS" ]] || { echo 'Resume requested but secure SquashFS is missing.' >&2; exit 1; }
else
    for path in "$LINUXFS" "$SQUASH_INFO" "$SQUASH_LOG"; do
        if [[ -e "$path" ]]; then echo "Refusing to overwrite existing artifact: $path" >&2; exit 1; fi
    done
fi
[[ -s "$BASE" && -s "$BASE_SUM" ]]
WORK_KB=$(df -Pk /workspace | awk 'NR==2 {print $4}')
SHM_KB=$(df -Pk /dev/shm | awk 'NR==2 {print $4}')
(( WORK_KB > 4800000 )) || { echo "Insufficient workspace space for a new ISO: ${WORK_KB} KiB" >&2; exit 1; }
if [[ "$RESUME_SECURE_BUILD" == 1 ]]; then
    (( SHM_KB > 300000 )) || { echo "Insufficient /dev/shm headroom to resume: ${SHM_KB} KiB" >&2; exit 1; }
else
    (( SHM_KB > 4600000 )) || { echo "Insufficient /dev/shm space for a new SquashFS: ${SHM_KB} KiB" >&2; exit 1; }
fi
(cd /workspace && sha256sum -c "$(basename "$BASE_SUM")")

# Verify hardened account/update state and preserve the source MOK pair. Exclude
# only the private signing key from this new SquashFS; keep its public certificate.
sudo python3 - "$ROOT" <<'SECURITY_PREFLIGHT'
from pathlib import Path
import re, sys
root = Path(sys.argv[1])
shadow = {line.split(':', 1)[0]: line.split(':') for line in (root/'etc/shadow').read_text().splitlines()}
assert shadow['root'][1] == '*' and shadow['demo'][1] == '*'
assert shadow['DC'][1] not in ('', '*') and not shadow['DC'][1].startswith('!')
groups = {line.split(':', 1)[0]: line.split(':') for line in (root/'etc/group').read_text().splitlines()}
sudo_members = set(filter(None, groups['sudo'][3].split(',')))
assert 'DC' in sudo_members and 'demo' not in sudo_members
auto = re.compile(r'(?im)^\s*autologin-(?:user|guest|user-timeout|session)\s*=')
for path in (root/'etc/lightdm').rglob('*'):
    if path.is_file():
        try: assert not auto.search(path.read_text(errors='ignore')), f'LightDM autologin remains in {path}'
        except UnicodeError: pass
apt = (root/'etc/apt/apt.conf.d/99dc-linux-security-updates').read_text()
assert 'APT::Periodic::Update-Package-Lists "1";' in apt
assert 'APT::Periodic::Unattended-Upgrade "1";' in apt
assert (root/'var/lib/dkms/mok.key').is_file() and (root/'var/lib/dkms/mok.pub').is_file()
private_block = re.compile(rb'-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----.*?-----END [A-Z0-9 ]*PRIVATE KEY-----', re.S)
for base in ('usr/share/doc/openvpn', 'usr/share/doc/libio-socket-ssl-perl', 'usr/share/doc/libnet-ssleay-perl'):
    path = root / base
    if path.exists():
        for item in path.rglob('*'):
            if item.is_file():
                assert not private_block.search(item.read_bytes()), f'upstream doc key remains in {item}'
print('Security preflight passed: DC admin, demo/root locked, updates enabled, docs cleaned, source MOK intact.')
SECURITY_PREFLIGHT
printf 'var/lib/dkms/mok.key\n' >"$EXCLUDE_FILE"
chmod 0600 "$EXCLUDE_FILE"
trap 'rm -f "$EXCLUDE_FILE"' EXIT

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

# Assert the requested settings are present in the actual filesystem tree before packaging.
for profile in \
  "$ROOT/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml" \
  "$ROOT/etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml" \
  "$ROOT/home/DC/.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml"; do
    sudo grep -Fq 'value="RedCursor"' "$profile"
    sudo grep -Fq 'value="24"' "$profile"
done
[[ "$(sudo head -c 4 "$ROOT/usr/share/icons/RedCursor/cursors/left_ptr")" == 'Xcur' ]]
sudo grep -Fq 'size=62' "$ROOT/usr/share/dc-linux/conky-clock.conf"
sudo grep -Fq 'color FF304E' "$ROOT/usr/share/dc-linux/conky-clock.conf"
sudo grep -Fq 'color 258FFF' "$ROOT/usr/share/dc-linux/conky-clock.conf"
sudo grep -Fq 'color 34E85F' "$ROOT/usr/share/dc-linux/conky-clock.conf"
sudo grep -Fq 'time %H' "$ROOT/usr/share/dc-linux/conky-clock.conf"

# The test home and socket directories are generated by the Xfce preview, not part of the OS.
if [[ -d "$ROOT/tmp/dc-preview-clock-center" ]]; then
    sudo find "$ROOT/tmp/dc-preview-clock-center" -depth -delete
fi
sudo rmdir "$ROOT/tmp/.X11-unix" 2>/dev/null || true
sudo rmdir "$ROOT/tmp/.ICE-unix" 2>/dev/null || true

KB=$(sudo du -skx --apparent-size "$ROOT" | awk '{print $1}')
if [[ "$RESUME_SECURE_BUILD" == 1 ]]; then
    printf 'Resuming with the existing secure SquashFS; full integrity and security checks will run again.\n'
else
    printf 'Building SquashFS from %s (%s KiB apparent)…\n' "$ROOT" "$KB"
    sudo mksquashfs "$ROOT" "$LINUXFS" -noappend -comp zstd -b 262144 -processors 8 -no-progress -ef "$EXCLUDE_FILE" >"$SQUASH_LOG" 2>&1 &
    BUILD_PID=$!
    while kill -0 "$BUILD_PID" 2>/dev/null; do
        printf 'SquashFS running: '
        stat -c '%s bytes written' "$LINUXFS" 2>/dev/null || true
        tail -n 1 "$SQUASH_LOG" 2>/dev/null || true
        sleep 20
    done
    wait "$BUILD_PID"
    tail -18 "$SQUASH_LOG"
fi
[[ -s "$LINUXFS" ]]
sudo unsquashfs -s "$LINUXFS" >"$SQUASH_INFO"
grep -Fq 'Found a valid SQUASHFS' "$SQUASH_INFO"
if unsquashfs -cat "$LINUXFS" var/lib/dkms/mok.key >/dev/null 2>&1; then
    echo 'Security failure: the private MOK key remains in the new SquashFS.' >&2
    exit 1
fi
unsquashfs -cat "$LINUXFS" var/lib/dkms/mok.pub >/dev/null
printf 'Private MOK key excluded; public certificate retained in the new SquashFS.\n'
ROOT_WALLPAPER_HASH=$(sha256sum "$ROOT/usr/share/backgrounds/dc-linux-wallpaper-current.png" | awk '{print $1}')
SQUASH_WALLPAPER_HASH=$(unsquashfs -cat "$LINUXFS" usr/share/backgrounds/dc-linux-wallpaper-current.png | sha256sum | awk '{print $1}')
[[ "$ROOT_WALLPAPER_HASH" == "$SQUASH_WALLPAPER_HASH" ]]
unsquashfs -cat "$LINUXFS" etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml >"$XSETTINGS_REPORT"
grep -Fq 'value="RedCursor"' "$XSETTINGS_REPORT"
grep -Fq 'value="24"' "$XSETTINGS_REPORT"
python3 - "$LINUXFS" <<'PREFLIGHT'
import subprocess, sys
image = sys.argv[1]
clock = subprocess.run(['unsquashfs', '-cat', image, 'usr/share/dc-linux/conky-clock.conf'], check=True, stdout=subprocess.PIPE).stdout.decode()
for color in ('color FF304E', 'color 258FFF', 'color 34E85F'):
    assert color in clock, color
cursor = subprocess.run(['unsquashfs', '-cat', image, 'usr/share/icons/RedCursor/cursors/left_ptr'], check=True, stdout=subprocess.PIPE).stdout
assert cursor[:4] == b'Xcur' and len(cursor) > 100
print('Clock colors and Xcursor binary verified inside SquashFS.')
PREFLIGHT
MD5=$(md5sum "$LINUXFS" | awk '{print $1}')
LINUXFS_SHA=$(sha256sum "$LINUXFS" | awk '{print $1}')
printf '%s  linuxfs\n' "$MD5" >"$LINUXFS_MD5"
printf 'UncompressedSizeKB=%s.00\n' "$KB" >"$LINUXFS_INFO"
printf 'Local SquashFS size: %s bytes\nLocal SquashFS SHA-256: %s\nLocal SquashFS MD5: %s\n' "$(stat -c %s "$LINUXFS")" "$LINUXFS_SHA" "$MD5"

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
xorriso -indev "$OUT" -report_el_torito plain >"$BOOT_REPORT" 2>&1
grep -Fq '/boot/isolinux/isolinux.bin' "$BOOT_REPORT"
grep -Fq '/boot/grub/efi.img' "$BOOT_REPORT"
printf '%s\n' '--- boot records detected ---'
grep -E 'El Torito img path|Boot record|Volume id' "$BOOT_REPORT"

# ISO9660 stores files over 4 GiB as multiple extents. Hash every extent reported
# by xorriso directly from the ISO sectors; this avoids a second 4.5-GB copy.
python3 - "$OUT" "$LINUXFS" "$LINUXFS_MD5" "$LINUXFS_INFO" <<'PYVERIFY'
import hashlib
import io
import os
import re
import sys
import subprocess
import pycdlib
iso_path, local_linuxfs, md5_path, info_path = sys.argv[1:]
iso = pycdlib.PyCdlib(); iso.open(iso_path)
sidecar = io.BytesIO(); iso.get_file_from_iso_fp(sidecar, rr_path='/antiX/linuxfs.md5')
info = io.BytesIO(); iso.get_file_from_iso_fp(info, rr_path='/antiX/linuxfs.info')
expected_md5 = sidecar.getvalue().split()[0].decode('ascii')
local_md5_text = open(md5_path, 'rt', encoding='ascii').read().split()[0]
assert expected_md5 == local_md5_text, (expected_md5, local_md5_text)
assert info.getvalue() == open(info_path, 'rb').read()
iso.close()
report = subprocess.run(['xorriso', '-indev', iso_path, '-find', '/antiX/linuxfs', '-type', 'f', '-exec', 'report_lba'], check=True, stdout=subprocess.PIPE, text=True).stdout
pattern = re.compile(r"File data lba:\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*,\s*'/antiX/linuxfs'")
extents = [tuple(map(int, match)) for match in pattern.findall(report)]
extents.sort(key=lambda extent: extent[0])
assert extents, 'xorriso did not report linuxfs extents'
local_size = os.path.getsize(local_linuxfs)
assert all(extent[3] == local_size for extent in extents)
embedded_md5, embedded_sha = hashlib.md5(), hashlib.sha256()
seen = 0
with open(iso_path, 'rb') as source:
    for extent_index, lba, blocks, reported_size in extents:
        assert extent_index == len([e for e in extents if e[0] < extent_index]), extent_index
        remaining = min(blocks * 2048, local_size - seen)
        source.seek(lba * 2048)
        while remaining:
            block = source.read(min(8 * 1024 * 1024, remaining))
            assert block, 'unexpected EOF while hashing an ISO extent'
            embedded_md5.update(block); embedded_sha.update(block)
            seen += len(block); remaining -= len(block)
assert seen == local_size, (seen, local_size)
local_md5, local_sha = hashlib.md5(), hashlib.sha256()
with open(local_linuxfs, 'rb') as f:
    for block in iter(lambda: f.read(8 * 1024 * 1024), b''):
        local_md5.update(block); local_sha.update(block)
assert embedded_md5.hexdigest() == expected_md5 == local_md5.hexdigest()
assert embedded_sha.hexdigest() == local_sha.hexdigest()
print('Embedded linuxfs verified across %d ISO extent(s): size=%d, MD5=%s, SHA-256=%s' %
      (len(extents), seen, embedded_md5.hexdigest(), embedded_sha.hexdigest()))
PYVERIFY

(cd /workspace && sha256sum "$(basename "$OUT")" | tee "$(basename "$OUT_SUM")")
(cd /workspace && sha256sum -c "$(basename "$OUT_SUM")")
(cd /workspace && sha256sum -c "$(basename "$BASE_SUM")")
rm -f "$LINUXFS"
printf '\n--- verified deliverables ---\n'
ls -lh "$OUT" "$OUT_SUM" "$LINUXFS_MD5" "$LINUXFS_INFO" "$BOOT_REPORT"
printf 'ISO boot report and embedded SquashFS/MD5/SHA-256 checks passed.\n'
