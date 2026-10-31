#!/usr/bin/env bash
set -euo pipefail
ROOT=/workspace/rootfs
RESOLV="$ROOT/etc/resolv.conf"
RESOLV_BACKUP=/workspace/rootfs-resolv.conf.original
POLICY="$ROOT/usr/sbin/policy-rc.d"
POLICY_BACKUP=/workspace/policy-rc.d.original
HAD_POLICY=0

if ! sudo test -e "$RESOLV_BACKUP"; then sudo cp -a "$RESOLV" "$RESOLV_BACKUP"; fi
if sudo test -e "$POLICY"; then sudo cp -a "$POLICY" "$POLICY_BACKUP"; HAD_POLICY=1; fi
restore_temporary_files() {
    if [[ "$HAD_POLICY" == 1 ]]; then sudo cp -a "$POLICY_BACKUP" "$POLICY"; else sudo rm -f "$POLICY"; fi
    sudo cp -a "$RESOLV_BACKUP" "$RESOLV"
}
trap restore_temporary_files EXIT

# /etc/resolv.conf in the extracted system is intentionally empty; borrow the
# build environment's DNS only while downloading packages, then restore it.
sudo cp -L /etc/resolv.conf "$RESOLV"
sudo chown root:root "$RESOLV"
sudo sh -c "printf '#!/bin/sh\nexit 101\n' > '$POLICY'"
sudo chmod 0755 "$POLICY"
sudo chroot "$ROOT" /usr/bin/getent ahostsv4 deb.debian.org >/dev/null

echo 'Installing desktop apps, Wine 64/32-bit, and the GNOME Boxes QEMU backend…'
sudo chroot "$ROOT" /usr/bin/env DEBIAN_FRONTEND=noninteractive /usr/bin/apt-get -y --no-install-recommends install \
    gnome-boxes libfuse2t64 xmlstarlet ranger wine wine32:i386 \
    qemu-system-x86 libvirt-daemon-driver-qemu
sudo chroot "$ROOT" /usr/bin/apt-get clean

# Grant the live/default and DC accounts the normal device/VM access groups.
for user in DC demo; do
    if sudo chroot "$ROOT" /usr/bin/getent passwd "$user" >/dev/null; then
        for group in dialout kvm libvirt; do
            if sudo chroot "$ROOT" /usr/bin/getent group "$group" >/dev/null; then
                sudo chroot "$ROOT" /usr/sbin/usermod -aG "$group" "$user"
            fi
        done
    fi
done

echo '--- installed package versions ---'
sudo chroot "$ROOT" /usr/bin/dpkg-query -W -f='${binary:Package}\t${Version}\n' \
    gnome-boxes libfuse2t64 xmlstarlet ranger wine wine64 wine32:i386 qemu-system-x86 libvirt-daemon-driver-qemu
printf '%s\n' '--- user groups ---'
for user in DC demo; do sudo chroot "$ROOT" /usr/bin/id "$user" || true; done
printf '%s\n' '--- rootfs size and remaining workspace ---'
du -sh "$ROOT"
df -h /workspace
