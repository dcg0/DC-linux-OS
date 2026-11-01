#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
ADDON_DIR=$(realpath -e "$SCRIPT_DIR/../addons")
ROOT="${1:-/workspace/rootfs}"
if [[ ${EUID:-$(id -u)} -ne 0 ]]; then
    echo "Run as root (for example: sudo $0 /workspace/rootfs)." >&2
    exit 1
fi
ROOT=$(realpath -e "$ROOT")
[[ -f "$ROOT/etc/passwd" && -f "$ROOT/etc/shadow" && -f "$ROOT/etc/group" ]]
[[ -f "$ROOT/etc/lightdm/lightdm.conf" && -f "$ROOT/etc/lightdm/users.conf" ]]

# Keep only the locked technical root account. Never set or print a password.
grep -q '^root:' "$ROOT/etc/passwd" || { echo 'Required root account is missing.' >&2; exit 1; }
chroot "$ROOT" /usr/sbin/usermod --password '*' root
for account in DC demo; do
    if grep -q "^${account}:" "$ROOT/etc/passwd"; then
        chroot "$ROOT" /usr/sbin/userdel "$account"
    fi
done
for group in DC demo; do
    if grep -q "^${group}:" "$ROOT/etc/group"; then
        chroot "$ROOT" /usr/sbin/groupdel "$group"
    fi
done

# Preserve prior home directories only in the local staging tree; the ISO builder
# explicitly excludes /home/DC and /home/demo. Root is locked and gets no old profile.
if [[ -d "$ROOT/root" ]]; then
    find "$ROOT/root" -mindepth 1 -depth -delete
    chown root:root "$ROOT/root"
    chmod 0700 "$ROOT/root"
fi

# Reset machine-specific identifiers and SSH host keys; the installed system will
# generate its own identifiers/keys. Keep the paths needed by the base packages.
for rel in etc/machine-id var/lib/dbus/machine-id; do
    path="$ROOT/$rel"
    if [[ -f "$path" && ! -L "$path" ]]; then : >"$path"; fi
done
if [[ -d "$ROOT/etc/ssh" ]]; then
    find "$ROOT/etc/ssh" -maxdepth 1 -type f -name 'ssh_host_*' -delete
fi

# Remove any saved connection/state files and Wi-Fi network blocks. NetworkManager
# recreates its transient state; generic networking settings remain in place.
for rel in etc/NetworkManager/system-connections var/lib/NetworkManager; do
    dir="$ROOT/$rel"
    if [[ -d "$dir" ]]; then find "$dir" -mindepth 1 -depth -delete; fi
done
python3 - "$ROOT" <<'PY'
from pathlib import Path
import re, sys
root = Path(sys.argv[1])
rx = re.compile(r'(?ms)^\s*network\s*=\s*\{.*?^\s*\}\s*\n?')
base = root/'etc/wpa_supplicant'
if base.exists():
    for path in base.rglob('*.conf'):
        text = path.read_text(encoding='utf-8', errors='ignore')
        cleaned = rx.sub('', text)
        if cleaned != text:
            path.write_text(cleaned, encoding='utf-8')
PY

# Clear prior boot/package/session logs while preserving log file modes and owners.
if [[ -d "$ROOT/var/log" ]]; then
    find "$ROOT/var/log" -type f \( -name '*.gz' -o -name '*.journal' \) -delete
    find "$ROOT/var/log" -type f -exec truncate -s 0 {} +
fi

python3 - "$ROOT" <<'PY'
from pathlib import Path
import re
import sys

root = Path(sys.argv[1])

def set_section(text, section, values):
    lines = text.splitlines()
    header = f'[{section}]'
    if header not in lines:
        lines += ['', header]
    start = lines.index(header)
    end = next((i for i in range(start + 1, len(lines))
                if re.match(r'^\s*\[.*\]\s*$', lines[i])), len(lines))
    keys = {key.lower() for key in values}
    lines = [line for i, line in enumerate(lines)
             if not (start < i < end and re.match(r'^\s*([^=]+?)\s*=', line)
                     and re.match(r'^\s*([^=]+?)\s*=', line).group(1).strip().lower() in keys)]
    start = lines.index(header)
    end = next((i for i in range(start + 1, len(lines))
                if re.match(r'^\s*\[.*\]\s*$', lines[i])), len(lines))
    lines[end:end] = [f'{key}={value}' for key, value in values.items()]
    return '\n'.join(lines) + '\n'

lightdm_dir = root/'etc/lightdm'
lightdm = lightdm_dir/'lightdm.conf'
autologin = re.compile(r'(?im)^[ \t]*autologin-(?:user|guest|user-timeout|session)[ \t]*=.*(?:\n|$)')
text = autologin.sub('', lightdm.read_text(encoding='utf-8'))
seat_values = {
    'allow-guest': 'true',
    'guest-session': 'xfce',
    'greeter-allow-guest': 'true',
    'greeter-hide-users': 'false',
    'greeter-show-manual-login': 'true',
}
lightdm.write_text(set_section(text, 'SeatDefaults', seat_values), encoding='utf-8')

# Explicit guest settings override generic distro defaults; no automatic login.
seat_override = lightdm_dir/'lightdm.conf.d/99-dc-linux-guest.conf'
seat_override.parent.mkdir(parents=True, exist_ok=True)
seat_override.write_text('[Seat:*]\n' + ''.join(f'{k}={v}\n' for k, v in seat_values.items()), encoding='utf-8')
for path in lightdm_dir.rglob('*'):
    if not path.is_file() or path == lightdm:
        continue
    try:
        data = path.read_text(encoding='utf-8')
    except UnicodeError:
        continue
    cleaned = autologin.sub('', data)
    if cleaned != data:
        path.write_text(cleaned, encoding='utf-8')

# The live guest is created by LightDM for the session and then discarded.
accounts = root/'var/lib/AccountsService/users'
accounts.mkdir(parents=True, exist_ok=True)
for item in accounts.iterdir():
    if item.is_file() or item.is_symlink():
        item.unlink()
users = lightdm_dir/'users.conf'
text = users.read_text(encoding='utf-8')
match = re.search(r'(?im)^\s*hidden-users\s*=\s*(.*)$', text)
base = match.group(1).split() if match else ['nobody', 'nobody4', 'noaccess']
base = [name for name in base if name not in ('DC', 'dc', 'demo')]
line = 'hidden-users=' + ' '.join(base)
if match:
    text = text[:match.start()] + line + text[match.end():]
else:
    text = text.rstrip() + '\n' + line + '\n'
users.write_text(text, encoding='utf-8')

# Hide the upstream desktop entry; the restricted DC Linux installer remains visible.
upstream = root/'usr/share/applications/minstall.desktop'
assert upstream.is_file()
text = upstream.read_text(encoding='utf-8')
assert re.search(r'(?m)^Exec=minstall-launcher\s*$', text)
text, count = re.subn(r'(?m)^NoDisplay\s*=\s*(?:true|false)\s*$', 'NoDisplay=true', text, count=1)
assert count == 1
upstream.write_text(text, encoding='utf-8')

# Require administrator authentication for any alternate upstream installer path.
mx_policy = root/'usr/share/polkit-1/actions/org.mxlinux.pkexec.minstall-launcher.policy'
text = mx_policy.read_text(encoding='utf-8')
pattern = re.compile(r'(<action\s+id="org\.mxlinux\.minstall-launcher"\s*>.*?</action>)', re.S)
match = pattern.search(text)
if not match:
    raise SystemExit('Expected MX installer Polkit action was not found.')
action = match.group(1)
for key in ('allow_any', 'allow_inactive', 'allow_active'):
    rx = re.compile(rf'(<{key}>)[^<]*(</{key}>)')
    action, count = rx.subn(r'\g<1>auth_admin\g<2>', action, count=1)
    if count != 1:
        raise SystemExit(f'Expected one {key} value in upstream installer action.')
mx_policy.write_text(text[:match.start(1)] + action + text[match.end(1):], encoding='utf-8')

# Set Spanish (Mexico) and Latin American keyboard defaults; only timezone stays interactive.
dropin = root/'etc/systemd/system/systemd-firstboot.service.d/40-dc-linux-no-root-password.conf'
dropin.parent.mkdir(parents=True, exist_ok=True)
content = ('[Service]\n'
           'ExecStart=\n'
           'ExecStart=/usr/bin/systemd-firstboot --locale=es_MX.UTF-8 --keymap=la-latin1 --prompt-timezone\n')
previous_content = ('[Service]\n'
                    'ExecStart=\n'
                    'ExecStart=/usr/bin/systemd-firstboot --prompt-locale --prompt-keymap --prompt-timezone\n')
if dropin.exists() and dropin.read_text(encoding='utf-8') not in (previous_content, content):
    raise SystemExit(f'Refusing to overwrite unexpected firstboot drop-in: {dropin}')
dropin.write_text(content, encoding='utf-8')
PY

# Spanish is the default for the live desktop and the system installed from this image.
cat >"$ROOT/etc/default/locale" <<'LOCALE'
LANG=es_MX.UTF-8
LANGUAGE=es_MX:es:es_ES
LOCALE
cat >"$ROOT/etc/default/keyboard" <<'KEYBOARD'
# KEYBOARD CONFIGURATION FILE
XKBMODEL="pc105"
XKBLAYOUT="latam"
XKBVARIANT=""
XKBOPTIONS="terminate:ctrl_alt_bksp"
BACKSPACE="guess"
KEYBOARD
grep -Eq '^[[:space:]]*es_MX\.UTF-8 UTF-8$' "$ROOT/etc/locale.gen" || {
    echo 'The es_MX.UTF-8 locale is not enabled in locale.gen.' >&2; exit 1;
}
python3 - "$ROOT/opt/firefox/distribution/policies.json" <<'PY'
import json, sys
from pathlib import Path
path = Path(sys.argv[1])
data = json.loads(path.read_text(encoding='utf-8'))
policies = data.setdefault('policies', {})
policies['RequestedLocales'] = ['es-MX', 'es-ES']
path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
PY

# Install fixed, root-owned entry points and the scoped active-session Polkit action.
install -D -o root -g root -m 0755 "$SCRIPT_DIR/dc-linux-live-installer-root.sh" \
    "$ROOT/usr/local/libexec/dc-linux-live-installer"
install -D -o root -g root -m 0755 "$SCRIPT_DIR/dc-linux-install-launcher.sh" \
    "$ROOT/usr/local/bin/dc-linux-install-launcher"
install -D -o root -g root -m 0644 "$SCRIPT_DIR/org.dc-linux.live-installer.policy" \
    "$ROOT/usr/share/polkit-1/actions/org.dc-linux.live-installer.policy"
install -D -o root -g root -m 0644 "$SCRIPT_DIR/dc-linux-installer.desktop" \
    "$ROOT/usr/share/applications/dc-linux-installer.desktop"
install -D -o root -g root -m 0755 "$ADDON_DIR/completar-sistema-es.sh" \
    "$ROOT/usr/local/bin/dc-linux-completar-sistema"
install -D -o root -g root -m 0755 "$ADDON_DIR/aviso-primer-inicio-es.sh" \
    "$ROOT/usr/local/bin/dc-linux-aviso-apps"
install -D -o root -g root -m 0644 "$ADDON_DIR/completar-sistema.desktop" \
    "$ROOT/usr/share/applications/dc-linux-completar-sistema.desktop"
install -D -o root -g root -m 0644 "$ADDON_DIR/aviso-primer-inicio.desktop" \
    "$ROOT/etc/skel/.config/autostart/dc-linux-aviso-apps.desktop"
rm -f -- "$ROOT/usr/share/applications/retropie-setup.desktop"

python3 - "$ROOT" <<'PY'
from pathlib import Path
import re
import sys
import xml.etree.ElementTree as ET
root = Path(sys.argv[1])
lightdm_dir = root/'etc/lightdm'
lightdm = (lightdm_dir/'lightdm.conf').read_text(encoding='utf-8')
for key, value in (('allow-guest', 'true'), ('guest-session', 'xfce'),
                   ('greeter-allow-guest', 'true'), ('greeter-show-manual-login', 'true')):
    assert re.search(rf'(?im)^\s*{re.escape(key)}\s*=\s*{re.escape(value)}\s*$', lightdm), key
assert not re.search(r'(?im)^\s*autologin-(?:user|guest|user-timeout|session)\s*=', lightdm)
for path in lightdm_dir.rglob('*'):
    if path.is_file():
        try: data = path.read_text(encoding='utf-8')
        except UnicodeError: continue
        assert not re.search(r'(?im)^\s*autologin-(?:user|guest|user-timeout|session)\s*=', data), path
assert (root/'usr/share/xsessions/xfce.desktop').is_file()
assert (root/'usr/lib/x86_64-linux-gnu/lightdm/lightdm-guest-session').stat().st_mode & 0o111

passwd = {line.split(':', 1)[0]: line.split(':') for line in (root/'etc/passwd').read_text().splitlines()}
shadow = {line.split(':', 1)[0]: line.split(':') for line in (root/'etc/shadow').read_text().splitlines()}
assert not ({'DC', 'demo', 'dclinux'} & set(passwd))
assert not ({'DC', 'demo', 'dclinux'} & set(shadow))
assert shadow['root'][1] == '*'
interactive = [name for name, fields in passwd.items()
               if int(fields[2]) >= 1000 and fields[6] not in ('/usr/sbin/nologin', '/sbin/nologin', '/bin/false', '/bin/sync')]
assert not interactive, f'preconfigured interactive account(s): {interactive}'
groups = {line.split(':', 1)[0]: line.split(':') for line in (root/'etc/group').read_text().splitlines()}
assert not ({'DC', 'demo'} & set(groups))
assert not ({'DC', 'demo', 'dclinux'} & set(filter(None, groups.get('sudo', ['', '', '', ''])[3].split(','))))
assert not any((root/'var/lib/AccountsService/users').iterdir())
users = (lightdm_dir/'users.conf').read_text(encoding='utf-8')
match = re.search(r'(?im)^\s*hidden-users\s*=\s*(.*)$', users)
assert not match or not ({'DC', 'dc', 'demo'} & set(match.group(1).split()))
assert not any((root/'root').iterdir())
assert all(p.stat().st_size == 0 for p in (root/'var/log').rglob('*') if p.is_file() and not p.is_symlink())
for rel in ('etc/NetworkManager/system-connections', 'var/lib/NetworkManager'):
    d = root/rel
    assert not d.exists() or not any(p.is_file() for p in d.rglob('*')), rel
for p in (root/'etc/wpa_supplicant').rglob('*.conf') if (root/'etc/wpa_supplicant').exists() else ():
    assert not re.search(r'(?im)^\s*network\s*=\s*\{', p.read_text(errors='ignore')), 'saved Wi-Fi profile remains'
for rel in ('etc/machine-id', 'var/lib/dbus/machine-id'):
    p = root/rel
    assert not p.exists() or p.is_symlink() or not p.read_bytes().strip(), rel
assert not any((root/'etc/ssh').glob('ssh_host_*'))

upstream = (root/'usr/share/applications/minstall.desktop').read_text(encoding='utf-8')
assert re.search(r'(?m)^NoDisplay=true\s*$', upstream)
entry = (root/'usr/share/applications/dc-linux-installer.desktop').read_text(encoding='utf-8')
assert 'Exec=/usr/local/bin/dc-linux-install-launcher' in entry
legacy = ET.parse(root/'usr/share/polkit-1/actions/org.mxlinux.pkexec.minstall-launcher.policy').getroot()
legacy_action = next(x for x in legacy.findall('action') if x.attrib.get('id') == 'org.mxlinux.minstall-launcher')
assert all(legacy_action.find('defaults').findtext(k) == 'auth_admin' for k in ('allow_any', 'allow_inactive', 'allow_active'))
policy = ET.parse(root/'usr/share/polkit-1/actions/org.dc-linux.live-installer.policy').getroot()
action = next(x for x in policy.findall('action') if x.attrib.get('id') == 'org.dc-linux.live-installer')
assert action.find('defaults').findtext('allow_any') == 'no'
assert action.find('defaults').findtext('allow_inactive') == 'no'
assert action.find('defaults').findtext('allow_active') == 'yes'
assert any(x.attrib.get('key') == 'org.freedesktop.policykit.exec.path' and x.text == '/usr/local/libexec/dc-linux-live-installer' for x in action.findall('annotate'))
helper = (root/'usr/local/libexec/dc-linux-live-installer').read_text(encoding='utf-8')
assert '$2 == "/live/linux" && $3 == "squashfs"' in helper
assert '/usr/bin/yad' in helper and '/usr/bin/minstall' in helper
assert 'No se aplicarán cambios hasta que los confirmes' in helper
firstboot = (root/'etc/systemd/system/systemd-firstboot.service.d/40-dc-linux-no-root-password.conf').read_text()
assert '--prompt-root-password' not in firstboot
assert '--locale=es_MX.UTF-8' in firstboot and '--keymap=la-latin1' in firstboot and '--prompt-timezone' in firstboot
assert '--prompt-locale' not in firstboot and '--prompt-keymap' not in firstboot
locale = (root/'etc/default/locale').read_text()
assert 'LANG=es_MX.UTF-8' in locale and 'LANGUAGE=es_MX:es:es_ES' in locale
keyboard = (root/'etc/default/keyboard').read_text()
assert 'XKBLAYOUT="latam"' in keyboard and 'XKBMODEL="pc105"' in keyboard
assert 'es_MX.UTF-8 UTF-8' in (root/'etc/locale.gen').read_text()
firefox = __import__('json').loads((root/'opt/firefox/distribution/policies.json').read_text())['policies']
assert firefox['RequestedLocales'] == ['es-MX', 'es-ES']
assert (root/'usr/local/bin/dc-linux-completar-sistema').stat().st_mode & 0o111
assert (root/'usr/local/bin/dc-linux-aviso-apps').stat().st_mode & 0o111
assert (root/'usr/share/applications/dc-linux-completar-sistema.desktop').is_file()
assert (root/'etc/skel/.config/autostart/dc-linux-aviso-apps.desktop').is_file()
notice = (root/'usr/local/bin/dc-linux-aviso-apps').read_text()
assert '$2 == "/live/linux" && $3 == "squashfs"' in notice
assert 'aviso-complemento-visto' in notice and 'Descargar e instalar' in notice
assert not (root/'usr/share/applications/retropie-setup.desktop').exists()
assert not any((root/'usr/share/applications').glob('*retropie*'))
print('Live setup verified: no DC/demo account or previous user/network/log data; root locked; Spanish defaults; Live guest and installer enabled; first-login app notice installed for new accounts and suppressed in Live; RetroPie launcher removed.')
PY
