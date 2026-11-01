#!/usr/bin/env bash
set -euo pipefail

ROOT="${1:-/workspace/rootfs}"
LIGHTDM="$ROOT/etc/lightdm/lightdm.conf"
APT_OVERRIDE="$ROOT/etc/apt/apt.conf.d/99dc-linux-security-updates"
SHADOW="$ROOT/etc/shadow"
GROUP="$ROOT/etc/group"

if [[ ${EUID:-$(id -u)} -ne 0 ]]; then
    echo "Run as root (for example: sudo $0 /workspace/rootfs)." >&2
    exit 1
fi
[[ -d "$ROOT/etc" && -f "$ROOT/etc/passwd" && -f "$SHADOW" && -f "$GROUP" ]]
[[ -f "$LIGHTDM" ]]

for account in root demo DC; do
    grep -q "^${account}:" "$ROOT/etc/passwd" || { echo "Missing required account: $account" >&2; exit 1; }
done

# Keep DC's existing password hash byte-for-byte unchanged; never print it.
dc_hash_before=$(awk -F: '$1 == "DC" { print $2 }' "$SHADOW")
[[ -n "$dc_hash_before" && "$dc_hash_before" != "*" && "$dc_hash_before" != '!'* ]] || {
    echo "DC does not have the expected existing password state; refusing to proceed." >&2
    exit 1
}

# Wipe the old predictable password hashes, rather than merely prefixing them with '!'.
chroot "$ROOT" /usr/sbin/usermod --password '*' root
chroot "$ROOT" /usr/sbin/usermod --password '*' demo

# Move interactive administrative access to the existing DC account, retaining its password.
chroot "$ROOT" /usr/sbin/usermod --append --groups sudo DC
if awk -F: '$1 == "sudo" { n=split($4,a,","); for (i=1;i<=n;i++) if (a[i]=="demo") found=1 } END { exit !found }' "$GROUP"; then
    chroot "$ROOT" /usr/bin/gpasswd --delete demo sudo >/dev/null
fi

# Remove all active LightDM automatic-login directives; keep the greeter/manual login.
python3 - "$LIGHTDM" <<'PY'
from pathlib import Path
import re, sys
p = Path(sys.argv[1])
text = p.read_text(encoding='utf-8')
text = re.sub(r'(?im)^[ \t]*autologin-(?:user|guest|user-timeout|session)[ \t]*=.*(?:\n|$)', '', text)
p.write_text(text, encoding='utf-8')
PY

# A later MX APT fragment currently disables unattended upgrades. This final override
# enables daily package-list and unattended-upgrade runs; Firefox is MX/APT managed.
install -d -o root -g root -m 0755 "$(dirname "$APT_OVERRIDE")"
cat > "$APT_OVERRIDE" <<'EOF'
// DC-Linux security updates. Firefox is maintained by the MX APT package channel.
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
Unattended-Upgrade::Automatic-Reboot "false";
EOF
chown root:root "$APT_OVERRIDE"
chmod 0644 "$APT_OVERRIDE"

# Remove only upstream documentation/test key material, not runtime certificates or
# DNSSEC trust anchors. OpenVPN and Net::SSLeay examples are under /usr/share/doc.
for rel in \
    usr/share/doc/openvpn/examples/sample-keys/ca.key \
    usr/share/doc/openvpn/examples/sample-keys/client-ec.key \
    usr/share/doc/openvpn/examples/sample-keys/client-pass.key \
    usr/share/doc/openvpn/examples/sample-keys/client.key \
    usr/share/doc/openvpn/examples/sample-keys/client.p12 \
    usr/share/doc/openvpn/examples/sample-keys/server-ec.key \
    usr/share/doc/openvpn/examples/sample-keys/server.key \
    usr/share/doc/openvpn/examples/sample-keys/ta.key \
    usr/share/doc/libnet-ssleay-perl/examples/server_key.pem; do
    rm -f -- "$ROOT/$rel"
done

# These upstream documentation files embed private test-key blocks. Keep the
# OpenVPN HTML page with explanatory placeholders; replace the two runnable
# examples by safe comments because they cannot work without their shared keys.
python3 - "$ROOT" <<'PY'
from pathlib import Path
import re, sys
root = Path(sys.argv[1])
private_block = re.compile(rb'-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----.*?-----END [A-Z0-9 ]*PRIVATE KEY-----', re.S)
targets = {
    'usr/share/doc/libio-socket-ssl-perl/examples/simulate_proxy.pl': b'# Upstream example omitted: its bundled test private key was removed.\n# Generate a unique local key pair before creating a replacement example.\n',
    'usr/share/doc/openvpn/examples/sample-config-files/loopback-client': b'# Upstream example omitted: its bundled test private key was removed.\n# Generate a unique local key pair before creating a replacement example.\n',
    'usr/share/doc/openvpn/openvpn-examples.5.html': b'<p><em>Upstream test key omitted from this image; generate a unique local key before use.</em></p>',
}
for rel, replacement in targets.items():
    path = root / rel
    if not path.is_file():
        continue
    content = path.read_bytes()
    if not private_block.search(content):
        continue
    if rel.endswith('.html'):
        content = private_block.sub(replacement, content)
        path.write_bytes(content)
    else:
        path.write_bytes(replacement)
PY

# Remove the generated Debian snakeoil pair/certificate from the image; the private
# key may already be absent. The inspected service configuration had no active refs.
rm -f -- "$ROOT/etc/ssl/private/ssl-cert-snakeoil.key" \
          "$ROOT/etc/ssl/certs/ssl-cert-snakeoil.pem"

# Assertions: no hashes for default accounts, no demo sudo, DC hash preserved,
# no LightDM auto-login, updates enabled, and sample TLS material absent.
[[ "$(awk -F: '$1 == "root" {print $2}' "$SHADOW")" == '*' ]]
[[ "$(awk -F: '$1 == "demo" {print $2}' "$SHADOW")" == '*' ]]
dc_hash_after=$(awk -F: '$1 == "DC" { print $2 }' "$SHADOW")
[[ "$dc_hash_before" == "$dc_hash_after" ]]
unset dc_hash_before dc_hash_after
awk -F: '$1 == "sudo" { n=split($4,a,","); for (i=1;i<=n;i++) if (a[i]=="DC") dc=1; else if (a[i]=="demo") demo=1 } END { exit !(dc && !demo) }' "$GROUP"
if grep -RIEq '^[[:space:]]*autologin-(user|guest|user-timeout|session)[[:space:]]*=' "$ROOT/etc/lightdm" 2>/dev/null; then
    echo "An active LightDM auto-login directive remains." >&2
    exit 1
fi
apt_config=$(chroot "$ROOT" /usr/bin/apt-config dump)
grep -Fq 'APT::Periodic::Update-Package-Lists "1";' <<<"$apt_config"
grep -Fq 'APT::Periodic::Unattended-Upgrade "1";' <<<"$apt_config"
grep -Fq 'o=MX repository,a=mx,n=${distro_codename},l=MX repository,c=main' "$ROOT/etc/apt/apt.conf.d/51unattended-upgrades-default-origins"
! grep -RiqE 'firefox|mozilla' "$ROOT/etc/apt/apt.conf.d/51unattended-upgrades-blacklist"
[[ ! -e "$ROOT/etc/ssl/private/ssl-cert-snakeoil.key" ]]
[[ ! -e "$ROOT/etc/ssl/certs/ssl-cert-snakeoil.pem" ]]
for rel in \
    usr/share/doc/openvpn/examples/sample-keys/ca.key \
    usr/share/doc/openvpn/examples/sample-keys/client-ec.key \
    usr/share/doc/openvpn/examples/sample-keys/client-pass.key \
    usr/share/doc/openvpn/examples/sample-keys/client.key \
    usr/share/doc/openvpn/examples/sample-keys/client.p12 \
    usr/share/doc/openvpn/examples/sample-keys/server-ec.key \
    usr/share/doc/openvpn/examples/sample-keys/server.key \
    usr/share/doc/openvpn/examples/sample-keys/ta.key \
    usr/share/doc/libnet-ssleay-perl/examples/server_key.pem; do
    [[ ! -e "$ROOT/$rel" ]]
done
python3 - "$ROOT" <<'PY'
from pathlib import Path
import re, sys
root = Path(sys.argv[1])
private_block = re.compile(rb'-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----.*?-----END [A-Z0-9 ]*PRIVATE KEY-----', re.S)
for rel in (
    'usr/share/doc/libio-socket-ssl-perl/examples/simulate_proxy.pl',
    'usr/share/doc/openvpn/examples/sample-config-files/loopback-client',
    'usr/share/doc/openvpn/openvpn-examples.5.html',
):
    path = root / rel
    assert not path.is_file() or not private_block.search(path.read_bytes()), f'private-key block remains in {rel}'
assert (root / 'var/lib/dkms/mok.key').is_file() and (root / 'var/lib/dkms/mok.pub').is_file(), 'DKMS MOK pair must remain untouched'
PY

printf 'Hardening applied: LightDM manual login only; root/demo hashes wiped; DC remains unchanged and is in sudo; daily APT unattended updates enabled; upstream sample-key files and embedded documentation blocks removed; snakeoil certificate removed.\n'
printf 'Source DKMS MOK pair preserved; secure ISO packaging excludes only the private key.\n'
