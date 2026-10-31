#!/usr/bin/env python3
"""Apply DC-Linux branding to an extracted MX Linux 25.3 Xfce ISO tree."""
from pathlib import Path
import shutil
import xml.etree.ElementTree as ET
from PIL import Image, ImageOps

ROOT = Path('/workspace/rootfs')
ISO_TREE = Path('/workspace/iso-tree')
SOURCE_LOGO = Path('/home/ubuntu/upload/1000053771.png')

if not SOURCE_LOGO.is_file():
    raise SystemExit(f'Missing source logo: {SOURCE_LOGO}')

# Keep the supplied original intact and install a correctly sized launcher icon.
pixmaps = ROOT / 'usr/share/pixmaps'
pixmaps.mkdir(parents=True, exist_ok=True)
shutil.copy2(SOURCE_LOGO, pixmaps / 'dc-linux-logo-original.png')
with Image.open(SOURCE_LOGO) as src:
    icon = ImageOps.contain(src.convert('RGBA'), (120, 120), Image.Resampling.LANCZOS)
    canvas = Image.new('RGBA', (128, 128), (0, 0, 0, 0))
    canvas.alpha_composite(icon, ((128 - icon.width) // 2, (128 - icon.height) // 2))
    canvas.save(pixmaps / 'dc-linux.png', optimize=True)
(pixmaps / 'dc-linux-logo-original.png').chmod(0o644)
(pixmaps / 'dc-linux.png').chmod(0o644)

# Use a dark, landscape wallpaper already shipped in the base image.
backgrounds = ROOT / 'usr/share/backgrounds'
shutil.copy2(backgrounds / 'default25.png', backgrounds / 'dc-linux-default.png')


def load_xml(path: Path):
    tree = ET.parse(path)
    return tree, tree.getroot()


def prop(parent, name):
    for child in parent.findall('property'):
        if child.get('name') == name:
            return child
    return None


def ensure_prop(parent, name, typ='empty', value=None):
    node = prop(parent, name)
    if node is None:
        node = ET.SubElement(parent, 'property', {'name': name})
    node.set('type', typ)
    if value is None:
        node.attrib.pop('value', None)
    else:
        node.set('value', str(value))
    return node


def save_tree(tree, path: Path):
    ET.indent(tree, space='  ')
    tree.write(path, encoding='UTF-8', xml_declaration=True)

# Dark GTK theme and dark blue Papirus icons for the initial live/install profile.
config_dir = ROOT / 'etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml'
xsettings_path = config_dir / 'xsettings.xml'
tree, root = load_xml(xsettings_path)
net = prop(root, 'Net')
ensure_prop(net, 'ThemeName', 'string', 'mx-matcha-dark')
ensure_prop(net, 'IconThemeName', 'string', 'Papirus-mxbluedark')
save_tree(tree, xsettings_path)

xfwm_path = config_dir / 'xfwm4.xml'
tree, root = load_xml(xfwm_path)
general = prop(root, 'general')
ensure_prop(general, 'theme', 'string', 'mx-matcha-dark')
save_tree(tree, xfwm_path)

# Bottom full-width dark panel: centered launcher/task buttons and a right-side tray.
panel_path = config_dir / 'xfce4-panel.xml'
tree, root = load_xml(panel_path)
panels = prop(root, 'panels')
panel = prop(panels, 'panel-1')
ensure_prop(panel, 'position', 'string', 'p=12;x=0;y=0')
ensure_prop(panel, 'length', 'uint', '100')
ensure_prop(panel, 'position-locked', 'bool', 'true')
ensure_prop(panel, 'size', 'uint', '48')
ensure_prop(panel, 'background-style', 'uint', '1')
ensure_prop(panel, 'mode', 'int', '0')
ensure_prop(panel, 'disable-struts', 'bool', 'false')
ensure_prop(panel, 'nrows', 'uint', '1')
rgba = prop(panel, 'background-rgba')
if rgba is None:
    rgba = ET.SubElement(panel, 'property', {'name': 'background-rgba', 'type': 'array'})
rgba.set('type', 'array')
for child in list(rgba):
    rgba.remove(child)
for value in ('0.035000', '0.047000', '0.078000', '0.940000'):
    ET.SubElement(rgba, 'value', {'type': 'double', 'value': value})

plugins = prop(root, 'plugins')
plugin_ids = prop(panel, 'plugin-ids')
for child in list(plugin_ids):
    plugin_ids.remove(child)
# Flexible spacers on both sides keep the start menu and dock-like task list centered.
for plugin_id in (15, 20, 2, 21, 6, 5, 7, 1, 9):
    ET.SubElement(plugin_ids, 'value', {'type': 'int', 'value': str(plugin_id)})

separator = prop(plugins, 'plugin-15')
if separator is None:
    separator = ET.SubElement(plugins, 'property', {'name': 'plugin-15', 'type': 'string', 'value': 'separator'})
ensure_prop(separator, 'expand', 'bool', 'true')
ensure_prop(separator, 'style', 'uint', '0')
right_separator = prop(plugins, 'plugin-21')
if right_separator is None:
    right_separator = ET.SubElement(plugins, 'property', {'name': 'plugin-21', 'type': 'string', 'value': 'separator'})
ensure_prop(right_separator, 'expand', 'bool', 'true')
ensure_prop(right_separator, 'style', 'uint', '0')
menu = prop(plugins, 'plugin-20')
ensure_prop(menu, 'button-title', 'string', 'DC-Linux')
ensure_prop(menu, 'button-icon', 'string', '/usr/share/pixmaps/dc-linux.png')
save_tree(tree, panel_path)

# Set a dark, blue-night background for newly created user profiles.
desktop_path = config_dir / 'xfce4-desktop.xml'
tree, root = load_xml(desktop_path)
backdrop = prop(root, 'backdrop')
ensure_prop(backdrop, 'single-workspace-mode', 'bool', 'true')
ensure_prop(backdrop, 'single-workspace-number', 'int', '0')
screen = ensure_prop(backdrop, 'screen0', 'empty')
monitor = ensure_prop(screen, 'monitor0', 'empty')
workspace = ensure_prop(monitor, 'workspace0', 'empty')
ensure_prop(workspace, 'last-image', 'string', '/usr/share/backgrounds/dc-linux-default.png')
ensure_prop(workspace, 'last-single-image', 'string', '/usr/share/backgrounds/dc-linux-default.png')
ensure_prop(workspace, 'image-style', 'int', '5')
save_tree(tree, desktop_path)

# Also set system-wide defaults for users whose profiles are not copied from /etc/skel.
xdg_xsettings = ROOT / 'etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml'
if xdg_xsettings.exists():
    tree, root = load_xml(xdg_xsettings)
    net = prop(root, 'Net')
    ensure_prop(net, 'ThemeName', 'string', 'mx-matcha-dark')
    ensure_prop(net, 'IconThemeName', 'string', 'Papirus-mxbluedark')
    save_tree(tree, xdg_xsettings)

# Brand the visible OS name while retaining Debian/MX compatibility identifiers.
os_release = ROOT / 'etc/os-release'
lines = os_release.read_text().splitlines()
updates = {
    'NAME': '"DC-Linux"',
    'PRETTY_NAME': '"DC-Linux 1.0 (basado en MX Linux 25.3 / Debian 13)"',
    'DC_LINUX_VERSION': '"1.0"',
    'DC_LINUX_BASE': '"MX Linux 25.3 (Debian GNU/Linux 13)"',
}
seen = set()
out = []
for line in lines:
    key = line.split('=', 1)[0] if '=' in line else ''
    if key in updates:
        out.append(f'{key}={updates[key]}')
        seen.add(key)
    else:
        out.append(line)
for key, value in updates.items():
    if key not in seen:
        out.append(f'{key}={value}')
os_release.write_text('\n'.join(out) + '\n')

lsb = ROOT / 'etc/lsb-release'
if lsb.exists():
    data = lsb.read_text()
    data = data.replace('PRETTY_NAME="MX 25.3 Infinity"', 'PRETTY_NAME="DC-Linux 1.0 (basado en MX Linux 25.3)"')
    data = data.replace('DISTRIB_DESCRIPTION="MX 25.3 Infinity"', 'DISTRIB_DESCRIPTION="DC-Linux 1.0 (basado en MX Linux 25.3)"')
    lsb.write_text(data)

issue = ROOT / 'etc/issue'
issue.write_text('DC-Linux 1.0 (basado en MX Linux 25.3)\\n \\l\n')
issue_net = ROOT / 'etc/issue.net'
issue_net.write_text('DC-Linux 1.0 (basado en MX Linux 25.3)\n')

# Install concise provenance in the running system and on the boot medium.
readme = '''DC-Linux 1.0\n\nSistema en vivo basado en MX Linux 25.3 Xfce x64 y Debian GNU/Linux 13.\nInterfaz configurada con tema oscuro, barra inferior centrada e identidad visual DC.\n\nArranque desde USB/DVD y seleccione la sesión en vivo. El instalador incluido\nproviene de la base MX Linux. Se mantienen los componentes y avisos de licencia\nde los proyectos base. Esta remasterización no es una edición oficial de MX Linux.\n'''
doc_dir = ROOT / 'usr/share/doc/dc-linux'
doc_dir.mkdir(parents=True, exist_ok=True)
(doc_dir / 'README').write_text(readme)
(ISO_TREE / 'README-DC-Linux.txt').write_text(readme)

# Replace user-facing base-image text in boot menus, preserving kernel/initrd paths.
replacements = {
    'Welcome to MX Linux!': 'Welcome to DC-Linux 1.0 (based on MX Linux 25.3)!',
    'MX-25.3_Xfce_x64': 'DC-Linux_1.0_x64',
    'MX-25.3 Xfce x64': 'DC-Linux 1.0 x64',
    'MX-25.3_Xfce': 'DC-Linux_1.0',
    'MX-25.3 Xfce': 'DC-Linux 1.0',
    'MX-25.3': 'DC-Linux 1.0',
    'Welcome to MX-25.3_Xfce (Infinity)!': 'Welcome to DC-Linux 1.0!',
    'DC-Linux_1.0_x64 (Infinity)': 'DC-Linux 1.0 x64 (based on MX Linux 25.3)',
    'DC-Linux_1.0 (Infinity)': 'DC-Linux 1.0 (based on MX Linux 25.3)',
    'DC-Linux_1.0_x64': 'DC-Linux 1.0 x64',
    'DC-Linux_1.0': 'DC-Linux 1.0',
    ' (Infinity)': ' (based on MX Linux 25.3)',
}
text_roots = [
    ISO_TREE / 'boot/grub',
    ISO_TREE / 'boot/isolinux',
    ISO_TREE / 'boot/syslinux',
]
for base in text_roots:
    for path in base.rglob('*'):
        if not path.is_file() or path.is_symlink():
            continue
        try:
            text = path.read_text(encoding='utf-8')
        except (UnicodeDecodeError, OSError):
            continue
        updated = text
        for old, new in replacements.items():
            updated = updated.replace(old, new)
        if updated != text:
            path.write_text(updated, encoding='utf-8')

for name in ('.disk/info', 'version'):
    (ISO_TREE / name).write_text('DC-Linux 1.0 x64 (basado en MX Linux 25.3, Debian 13)\n')

print('DC-Linux desktop and boot branding applied.')
