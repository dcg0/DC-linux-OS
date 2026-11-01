#!/usr/bin/env bash
set -euo pipefail
ROOT=/workspace/rootfs
BASE=/workspace/DC-Linux-1.0-x86_64-reloj-24h-colores-cursor-neon-seguro.iso
BASE_SUM="$BASE.sha256"
RESUME_ACCOUNTLESS_BUILD=${RESUME_ACCOUNTLESS_BUILD:-0}
LINUXFS=/dev/shm/linuxfs-dc-limux-os-accountless
LINUXFS_MD5=/workspace/DC-limux-OS-linuxfs.md5
LINUXFS_INFO=/workspace/DC-limux-OS-linuxfs.info
OUT=/workspace/DC-limux-OS.iso
OUT_SUM="$OUT.sha256"
SQUASH_LOG=/workspace/mksquashfs-dc-limux-OS.log
XORRISO_LOG=/workspace/xorriso-dc-limux-OS.log
SQUASH_INFO=/workspace/squashfs-info-dc-limux-OS.txt
BOOT_REPORT=/workspace/DC-limux-OS-boot-report.txt
EXCLUDE_FILE=/workspace/dc-linux-accountless-exclusions.txt
XSETTINGS_REPORT=/workspace/xsettings-redcursor-dc-limux-OS.xml

[[ "$RESUME_ACCOUNTLESS_BUILD" == 0 || "$RESUME_ACCOUNTLESS_BUILD" == 1 ]] || { echo 'RESUME_ACCOUNTLESS_BUILD must be 0 or 1.' >&2; exit 1; }
for path in "$LINUXFS_MD5" "$LINUXFS_INFO" "$OUT" "$OUT_SUM" "$BOOT_REPORT" "$EXCLUDE_FILE" "$XSETTINGS_REPORT"; do
    if [[ "$RESUME_ACCOUNTLESS_BUILD" == 1 && "$path" == "$XSETTINGS_REPORT" ]]; then continue; fi
    if [[ -e "$path" ]]; then echo "Refusing to overwrite existing artifact: $path" >&2; exit 1; fi
done
if [[ "$RESUME_ACCOUNTLESS_BUILD" == 1 ]]; then
    [[ -s "$LINUXFS" ]] || { echo 'Resume requested but accountless SquashFS is missing.' >&2; exit 1; }
else
    for path in "$LINUXFS" "$SQUASH_INFO" "$SQUASH_LOG"; do
        if [[ -e "$path" ]]; then echo "Refusing to overwrite existing artifact: $path" >&2; exit 1; fi
    done
fi
[[ -s "$BASE" && -s "$BASE_SUM" ]]
WORK_KB=$(df -Pk /workspace | awk 'NR==2 {print $4}')
SHM_KB=$(df -Pk /dev/shm | awk 'NR==2 {print $4}')
(( WORK_KB > 4500000 )) || { echo "Insufficient workspace space for a new ISO: ${WORK_KB} KiB" >&2; exit 1; }
if [[ "$RESUME_ACCOUNTLESS_BUILD" == 1 ]]; then
    (( SHM_KB > 300000 )) || { echo "Insufficient /dev/shm headroom to resume: ${SHM_KB} KiB" >&2; exit 1; }
else
    (( SHM_KB > 4600000 )) || { echo "Insufficient /dev/shm space for a new SquashFS: ${SHM_KB} KiB" >&2; exit 1; }
fi
(cd /workspace && sha256sum -c "$(basename "$BASE_SUM")")

# Verify the accountless live path, Spanish defaults, updates, desktop and installer policy.
# Preserve the source MOK pair, but exclude its private key and retired homes at packaging.
sudo python3 - "$ROOT" <<'SECURITY_PREFLIGHT'
from pathlib import Path
import json, re, sys, xml.etree.ElementTree as ET
root = Path(sys.argv[1])
passwd = {line.split(':', 1)[0]: line.split(':') for line in (root/'etc/passwd').read_text().splitlines()}
shadow = {line.split(':', 1)[0]: line.split(':') for line in (root/'etc/shadow').read_text().splitlines()}
assert not ({'DC', 'demo', 'dclinux'} & set(passwd))
assert not ({'DC', 'demo', 'dclinux'} & set(shadow))
assert shadow['root'][1] == '*'
interactive = [(name, int(fields[2]), fields[6]) for name, fields in passwd.items()
               if int(fields[2]) >= 1000 and fields[6] not in ('/usr/sbin/nologin','/sbin/nologin','/bin/false','/bin/sync')]
assert not interactive, f'unexpected preconfigured interactive account(s): {[name for name, _, _ in interactive]}'
groups = {line.split(':', 1)[0]: line.split(':') for line in (root/'etc/group').read_text().splitlines()}
sudo_members = set(filter(None, groups['sudo'][3].split(',')))
assert not ({'DC', 'demo', 'dclinux'} & sudo_members)
auto = re.compile(r'(?im)^\s*autologin-(?:user|guest|user-timeout|session)\s*=')
for path in (root/'etc/lightdm').rglob('*'):
    if path.is_file():
        try: assert not auto.search(path.read_text(errors='ignore')), f'LightDM autologin remains in {path}'
        except UnicodeError: pass
lightdm = (root/'etc/lightdm/lightdm.conf').read_text()
seat = (root/'etc/lightdm/lightdm.conf.d/99-dc-linux-guest.conf').read_text()
for config in (lightdm, seat):
    for key, value in (('allow-guest','true'), ('guest-session','xfce'), ('greeter-allow-guest','true'), ('greeter-show-manual-login','true')):
        assert re.search(rf'(?im)^\s*{re.escape(key)}\s*=\s*{re.escape(value)}\s*$', config), key
assert (root/'usr/lib/x86_64-linux-gnu/lightdm/lightdm-guest-session').stat().st_mode & 0o111
assert (root/'usr/share/xsessions/xfce.desktop').is_file()
assert not any((root/'var/lib/AccountsService/users').iterdir())
upstream_desktop = (root/'usr/share/applications/minstall.desktop').read_text()
assert re.search(r'(?m)^NoDisplay=true\s*$', upstream_desktop)
new_desktop = (root/'usr/share/applications/dc-linux-installer.desktop').read_text()
assert 'Exec=/usr/local/bin/dc-linux-install-launcher' in new_desktop
legacy_policy = ET.parse(root/'usr/share/polkit-1/actions/org.mxlinux.pkexec.minstall-launcher.policy').getroot()
legacy_defaults = next(a for a in legacy_policy.findall('action') if a.attrib.get('id') == 'org.mxlinux.minstall-launcher').find('defaults')
assert all(legacy_defaults.findtext(k) == 'auth_admin' for k in ('allow_any','allow_inactive','allow_active'))
policy = ET.parse(root/'usr/share/polkit-1/actions/org.dc-linux.live-installer.policy').getroot()
action = next(a for a in policy.findall('action') if a.attrib.get('id') == 'org.dc-linux.live-installer')
defaults = action.find('defaults')
assert defaults.findtext('allow_any') == 'no' and defaults.findtext('allow_inactive') == 'no' and defaults.findtext('allow_active') == 'yes'
assert any(x.attrib.get('key') == 'org.freedesktop.policykit.exec.path' and x.text == '/usr/local/libexec/dc-linux-live-installer' for x in action.findall('annotate'))
helper = (root/'usr/local/libexec/dc-linux-live-installer').read_text()
assert 'PKEXEC_UID' in helper and '/usr/bin/yad' in helper and '/usr/bin/minstall' in helper and 'No se aplicarán cambios' in helper
assert '$2 == "/live/linux" && $3 == "squashfs"' in helper
launcher = (root/'usr/local/bin/dc-linux-install-launcher').read_text()
assert 'org.dc-linux.live-installer' in launcher and '/usr/local/libexec/dc-linux-live-installer' in launcher
firstboot = (root/'etc/systemd/system/systemd-firstboot.service.d/40-dc-linux-no-root-password.conf').read_text()
assert '--prompt-root-password' not in firstboot
assert '--locale=es_MX.UTF-8' in firstboot and '--keymap=la-latin1' in firstboot
assert '--prompt-timezone' in firstboot and '--prompt-locale' not in firstboot
locale = (root/'etc/default/locale').read_text()
assert 'LANG=es_MX.UTF-8' in locale and 'LANGUAGE=es_MX:es:es_ES' in locale
assert 'XKBLAYOUT="latam"' in (root/'etc/default/keyboard').read_text()
assert 'es_MX.UTF-8 UTF-8' in (root/'etc/locale.gen').read_text()
firefox = json.loads((root/'opt/firefox/distribution/policies.json').read_text())['policies']
assert firefox['RequestedLocales'] == ['es-MX', 'es-ES']
apt = (root/'etc/apt/apt.conf.d/99dc-linux-security-updates').read_text()
assert 'APT::Periodic::Update-Package-Lists "1";' in apt
assert 'APT::Periodic::Unattended-Upgrade "1";' in apt
blacklist = root/'etc/apt/apt.conf.d/51unattended-upgrades-blacklist'
assert not blacklist.exists() or not re.search(r'firefox|mozilla', blacklist.read_text(), re.I)
assert (root/'var/lib/dkms/mok.key').is_file() and (root/'var/lib/dkms/mok.pub').is_file()
status = (root/'var/lib/dpkg/status').read_text(errors='replace')
installed = set()
for stanza in status.split('\n\n'):
    fields = dict(line.split(': ', 1) for line in stanza.splitlines() if ': ' in line)
    if fields.get('Status') == 'install ok installed': installed.add(fields.get('Package', ''))
for prefix in ('libreoffice', 'thunderbird', 'vlc', 'openjdk-21-jre', 'openjdk-21-jdk', 'default-jre', 'default-jdk', 'java-common', 'ca-certificates-java'):
    assert not any(name.startswith(prefix) for name in installed), f'optional app remains: {prefix}'
assert not any(name.lower().startswith('retropie') for name in installed), 'RetroPie package remains installed'
for package in ('gnome-boxes', 'wine', 'wine64'):
    assert package in installed, f'retained application package missing: {package}'
assert any(name.split(':',1)[0] == 'wine32' for name in installed), 'retained application package missing: wine32'
for rel in ('opt/arduino-ide/arduino-ide.AppImage', 'opt/freecad/FreeCAD.AppImage', 'opt/balenaEtcher-linux-x64/balena-etcher'):
    assert (root/rel).is_file(), f'retained application missing: {rel}'
assert (root/'usr/local/bin/dc-linux-completar-sistema').is_file()
assert (root/'usr/local/bin/dc-linux-aviso-apps').is_file()
assert (root/'usr/share/applications/dc-linux-completar-sistema.desktop').is_file()
assert (root/'etc/skel/.config/autostart/dc-linux-aviso-apps.desktop').is_file()
assert not (root/'usr/share/applications/retropie-setup.desktop').exists()
assert not (root/'usr/local/bin/retropie_setup.sh').exists()
addon = (root/'usr/local/bin/dc-linux-completar-sistema').read_text()
assert '¿Descargar e instalar ahora LibreOffice, Thunderbird, Java JDK y VLC?' in addon
assert 'git clone --depth=1 "$RETROPIE_URL"' in addon and '¿Descargar ahora RetroPie-Setup' in addon
private_block = re.compile(rb'-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----.*?-----END [A-Z0-9 ]*PRIVATE KEY-----', re.S)
for base in ('usr/share/doc/openvpn', 'usr/share/doc/libio-socket-ssl-perl', 'usr/share/doc/libnet-ssleay-perl'):
    path = root / base
    if path.exists():
        for item in path.rglob('*'):
            if item.is_file():
                assert not private_block.search(item.read_bytes()), f'upstream doc key remains in {item}'
print('Light Spanish preflight passed: no preconfigured normal user, root locked, Spanish defaults, manual guest and scoped installer, optional apps removed, retained apps present, updates enabled, source MOK intact.')
SECURITY_PREFLIGHT
printf 'var/lib/dkms/mok.key\nhome/DC\nhome/demo\n' >"$EXCLUDE_FILE"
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
  "$ROOT/etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml"; do
    sudo grep -Fq 'value="RedCursor"' "$profile"
    sudo grep -Fq 'value="24"' "$profile"
    sudo grep -Fq 'value="Fluent-round-Dark-compact"' "$profile"
done
[[ "$(sudo head -c 4 "$ROOT/usr/share/icons/RedCursor/cursors/left_ptr")" == 'Xcur' ]]
sudo grep -Fq 'size=62' "$ROOT/usr/share/dc-linux/conky-clock.conf"
sudo grep -Fq 'color FF304E' "$ROOT/usr/share/dc-linux/conky-clock.conf"
sudo grep -Fq 'color 258FFF' "$ROOT/usr/share/dc-linux/conky-clock.conf"
sudo grep -Fq 'color 34E85F' "$ROOT/usr/share/dc-linux/conky-clock.conf"
sudo grep -Fq 'time %I' "$ROOT/usr/share/dc-linux/conky-clock.conf"
sudo grep -Fq 'time %p' "$ROOT/usr/share/dc-linux/conky-clock.conf"
! sudo grep -Eq 'time %H' "$ROOT/usr/share/dc-linux/conky-clock.conf"
python3 - "$ROOT" <<'VISUAL_PREFLIGHT'
from pathlib import Path
import sys, xml.etree.ElementTree as ET
r=Path(sys.argv[1])
for rel in ('etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml',
            'etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml'):
    tree=ET.parse(r/rel).getroot()
    plugins=next(x for x in tree.findall('property') if x.get('name')=='plugins')
    clock=next(x for x in plugins.findall('property') if x.get('name')=='plugin-1')
    fmt=next(x for x in clock.findall('property') if x.get('name')=='digital-time-format')
    assert fmt.get('value')=='%I:%M %p' and '%H' not in fmt.get('value','')
    panels=next(x for x in tree.findall('property') if x.get('name')=='panels')
    panel=next(x for x in panels.findall('property') if x.get('name')=='panel-1')
    ids=[int(x.get('value')) for x in next(x for x in panel.findall('property') if x.get('name')=='plugin-ids').findall('value')]
    assert ids==[15,22,23,20,2,21,24,6,5,7,1,9], (rel,ids)
    for ident in (15,21,22,23,24):
        item=next(x for x in plugins.findall('property') if x.get('name')==f'plugin-{ident}')
        assert next(x for x in item.findall('property') if x.get('name')=='expand').get('value')=='true'
desktop=ET.parse(r/'etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml').getroot()
icons=next(x for x in desktop.findall('property') if x.get('name')=='desktop-icons')
assert next(x for x in icons.findall('property') if x.get('name')=='style').get('value')=='0'
desk=r/'etc/skel/Desktop'
assert not desk.exists() or not any(desk.iterdir())
print('12-hour panel, centered launcher layout, dark theme, red cursor and no-icons profile verified.')
VISUAL_PREFLIGHT

# The test home and socket directories are generated by the Xfce preview, not part of the OS.
if [[ -d "$ROOT/tmp/dc-preview-clock-center" ]]; then
    sudo find "$ROOT/tmp/dc-preview-clock-center" -depth -delete
fi
sudo rmdir "$ROOT/tmp/.X11-unix" 2>/dev/null || true
sudo rmdir "$ROOT/tmp/.ICE-unix" 2>/dev/null || true

KB=$(sudo du -skx --apparent-size "$ROOT" | awk '{print $1}')
if [[ "$RESUME_ACCOUNTLESS_BUILD" == 1 ]]; then
    printf 'Resuming with the existing accountless SquashFS; full integrity and security checks will run again.\n'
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
if unsquashfs -ll "$LINUXFS" 2>/dev/null | grep -E 'home/(DC|demo)(/|$)' >/dev/null; then
    echo 'Security failure: a retired DC/demo home remains in the new SquashFS.' >&2
    exit 1
fi
unsquashfs -cat "$LINUXFS" var/lib/dkms/mok.pub >/dev/null
printf 'Private MOK key and retired DC/demo homes excluded; public certificate retained in the new SquashFS.\n'
ROOT_WALLPAPER_HASH=$(sha256sum "$ROOT/usr/share/backgrounds/dc-linux-wallpaper-current.png" | awk '{print $1}')
SQUASH_WALLPAPER_HASH=$(unsquashfs -cat "$LINUXFS" usr/share/backgrounds/dc-linux-wallpaper-current.png | sha256sum | awk '{print $1}')
[[ "$ROOT_WALLPAPER_HASH" == "$SQUASH_WALLPAPER_HASH" ]]
unsquashfs -cat "$LINUXFS" etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml >"$XSETTINGS_REPORT"
grep -Fq 'value="RedCursor"' "$XSETTINGS_REPORT"
grep -Fq 'value="24"' "$XSETTINGS_REPORT"
python3 - "$LINUXFS" <<'PREFLIGHT'
import json, re, subprocess, sys, xml.etree.ElementTree as ET
image = sys.argv[1]
def cat(path):
    return subprocess.run(['unsquashfs', '-cat', image, path], check=True, stdout=subprocess.PIPE).stdout
clock = cat('usr/share/dc-linux/conky-clock.conf').decode()
assert 'time %I' in clock and 'time %p' in clock and 'time %H' not in clock
for color in ('color FF304E', 'color 258FFF', 'color 34E85F'): assert color in clock, color
panel = ET.fromstring(cat('etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml'))
plugins = next(x for x in panel.findall('property') if x.get('name')=='plugins')
clock_plugin = next(x for x in plugins.findall('property') if x.get('name')=='plugin-1')
fmt = next(x for x in clock_plugin.findall('property') if x.get('name')=='digital-time-format').get('value')
assert fmt == '%I:%M %p'
passwd = cat('etc/passwd').decode().splitlines()
shadow = {x.split(':',1)[0]:x.split(':') for x in cat('etc/shadow').decode().splitlines()}
assert not any(x.split(':',1)[0] in ('DC','demo','dclinux') for x in passwd)
assert not ({'DC','demo','dclinux'} & set(shadow))
assert shadow['root'][1]=='*'
interactive = [x.split(':') for x in passwd if int(x.split(':')[2])>=1000 and x.split(':')[6] not in ('/usr/sbin/nologin','/sbin/nologin','/bin/false','/bin/sync')]
assert not interactive
lightdm = cat('etc/lightdm/lightdm.conf').decode()
assert not re.search(r'(?im)^\s*autologin-(?:user|guest|user-timeout|session)\s*=', lightdm)
assert 'guest-session=xfce' in lightdm and 'greeter-allow-guest=true' in lightdm
seat = cat('etc/lightdm/lightdm.conf.d/99-dc-linux-guest.conf').decode()
assert 'allow-guest=true' in seat and 'guest-session=xfce' in seat and 'greeter-allow-guest=true' in seat
accounts_listing = subprocess.run(['unsquashfs','-ll',image,'var/lib/AccountsService/users'],stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True)
assert accounts_listing.returncode == 0 and not re.search(r'/users/(?:DC|demo|dclinux)(?:\s|$)', accounts_listing.stdout)
firstboot = cat('etc/systemd/system/systemd-firstboot.service.d/40-dc-linux-no-root-password.conf').decode()
assert '--prompt-root-password' not in firstboot
assert '--locale=es_MX.UTF-8' in firstboot and '--keymap=la-latin1' in firstboot and '--prompt-timezone' in firstboot
locale = cat('etc/default/locale').decode()
assert 'LANG=es_MX.UTF-8' in locale and 'LANGUAGE=es_MX:es:es_ES' in locale
assert 'XKBLAYOUT="latam"' in cat('etc/default/keyboard').decode()
assert 'es_MX.UTF-8 UTF-8' in cat('etc/locale.gen').decode()
firefox = json.loads(cat('opt/firefox/distribution/policies.json'))['policies']
assert firefox['RequestedLocales'] == ['es-MX','es-ES']
apt = cat('etc/apt/apt.conf.d/99dc-linux-security-updates').decode()
assert 'APT::Periodic::Update-Package-Lists "1";' in apt
assert 'APT::Periodic::Unattended-Upgrade "1";' in apt
status = cat('var/lib/dpkg/status').decode(errors='replace')
installed = set()
for stanza in status.split('\n\n'):
    fields = dict(line.split(': ',1) for line in stanza.splitlines() if ': ' in line)
    if fields.get('Status')=='install ok installed': installed.add(fields.get('Package',''))
for prefix in ('libreoffice','thunderbird','vlc','openjdk-21-jre','openjdk-21-jdk','default-jre','default-jdk','java-common','ca-certificates-java'):
    assert not any(name.startswith(prefix) for name in installed), f'optional app remains: {prefix}'
assert not any(name.lower().startswith('retropie') for name in installed), 'RetroPie package remains installed'
for package in ('gnome-boxes','wine','wine64'):
    assert package in installed, f'retained application package missing: {package}'
assert any(name.split(':',1)[0]=='wine32' for name in installed), 'retained application package missing: wine32'
listing = subprocess.run(['unsquashfs','-ll',image],stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True,check=True).stdout
listed_paths = set()
for line in listing.splitlines():
    fields = line.split(maxsplit=5)
    if len(fields) < 6: continue
    path = fields[5]
    if path.startswith('squashfs-root/'): path = path[len('squashfs-root/'):]
    if path.startswith('./'): path = path[2:]
    listed_paths.add(path)
for path in ('opt/arduino-ide/arduino-ide.AppImage','opt/freecad/FreeCAD.AppImage','opt/balenaEtcher-linux-x64/balena-etcher'):
    assert path in listed_paths, f'retained application missing: {path}'
assert not any(path == 'home/DC' or path.startswith('home/DC/') for path in listed_paths)
assert not any(path == 'home/demo' or path.startswith('home/demo/') for path in listed_paths)
assert not any(path.endswith('retropie-setup.desktop') for path in listed_paths)
assert not any(path.endswith('retropie_setup.sh') for path in listed_paths)
assert cat('usr/local/bin/dc-linux-completar-sistema')
addon = cat('usr/local/bin/dc-linux-completar-sistema').decode()
assert '¿Descargar e instalar ahora LibreOffice, Thunderbird, Java JDK y VLC?' in addon
assert 'git clone --depth=1 "$RETROPIE_URL"' in addon and '¿Descargar ahora RetroPie-Setup' in addon
notice = cat('usr/local/bin/dc-linux-aviso-apps').decode()
assert '$2 == "/live/linux" && $3 == "squashfs"' in notice and 'aviso-complemento-visto' in notice
assert 'Descargar e instalar' in notice
assert 'LibreOffice, Thunderbird, Java JDK, VLC y RetroPie' in notice
assert cat('etc/skel/.config/autostart/dc-linux-aviso-apps.desktop')
legacy = ET.fromstring(cat('usr/share/polkit-1/actions/org.mxlinux.pkexec.minstall-launcher.policy'))
legacy_defaults = next(a for a in legacy.findall('action') if a.attrib.get('id')=='org.mxlinux.minstall-launcher').find('defaults')
assert all(legacy_defaults.findtext(k)=='auth_admin' for k in ('allow_any','allow_inactive','allow_active'))
policy = ET.fromstring(cat('usr/share/polkit-1/actions/org.dc-linux.live-installer.policy'))
action = next(a for a in policy.findall('action') if a.attrib.get('id')=='org.dc-linux.live-installer')
defaults = action.find('defaults')
assert defaults.findtext('allow_any')=='no' and defaults.findtext('allow_inactive')=='no' and defaults.findtext('allow_active')=='yes'
assert any(a.attrib.get('key')=='org.freedesktop.policykit.exec.path' and a.text=='/usr/local/libexec/dc-linux-live-installer' for a in action.findall('annotate'))
helper = cat('usr/local/libexec/dc-linux-live-installer').decode()
assert 'PKEXEC_UID' in helper and '[[ $# -eq 0 ]]' in helper and '/usr/bin/yad' in helper and '/usr/bin/minstall' in helper
assert '$2 == "/live/linux" && $3 == "squashfs"' in helper
desktop_entry = cat('usr/share/applications/dc-linux-installer.desktop').decode()
assert 'Exec=/usr/local/bin/dc-linux-install-launcher' in desktop_entry and 'NoDisplay=true' not in desktop_entry
upstream_entry = cat('usr/share/applications/minstall.desktop').decode()
assert 'NoDisplay=true' in upstream_entry
xsettings = cat('etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml').decode()
assert 'Fluent-round-Dark-compact' in xsettings and 'RedCursor' in xsettings and 'value="24"' in xsettings
desktop = ET.fromstring(cat('etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml'))
icons = next(x for x in desktop.findall('property') if x.get('name')=='desktop-icons')
assert next(x for x in icons.findall('property') if x.get('name')=='style').get('value')=='0'
panels = next(x for x in panel.findall('property') if x.get('name')=='panels')
panel1 = next(x for x in panels.findall('property') if x.get('name')=='panel-1')
ids = [int(x.get('value')) for x in next(x for x in panel1.findall('property') if x.get('name')=='plugin-ids').findall('value')]
assert ids == [15,22,23,20,2,21,24,6,5,7,1,9]
cursor = subprocess.run(['unsquashfs', '-cat', image, 'usr/share/icons/RedCursor/cursors/left_ptr'], check=True, stdout=subprocess.PIPE).stdout
assert cursor[:4] == b'Xcur' and len(cursor) > 100
print('Embedded accountless state, Spanish defaults, manual guest, first-login notice, optional app set, scoped installer, updates, 12-hour clock, dark theme, centered panel and cursor verified.')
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
sudo rm -f "$LINUXFS"
printf '\n--- verified deliverables ---\n'
ls -lh "$OUT" "$OUT_SUM" "$LINUXFS_MD5" "$LINUXFS_INFO" "$BOOT_REPORT"
printf 'ISO boot report and embedded SquashFS/MD5/SHA-256 checks passed.\n'
