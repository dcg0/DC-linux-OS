#!/usr/bin/env python3
"""Apply the requested clock, empty desktop, red cursor and centered launchers to DC-Linux rootfs."""
from pathlib import Path
import shutil
import subprocess
import xml.etree.ElementTree as ET

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path('/workspace/rootfs')
SKEL = ROOT / 'etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml'
XDG = ROOT / 'etc/xdg/xfce4/xfconf/xfce-perchannel-xml'
USER = ROOT / 'home/DC/.config/xfce4/xfconf/xfce-perchannel-xml'
USER_PANEL = ROOT / 'home/DC/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml'


def child_prop(parent, name):
    for node in parent.findall('property'):
        if node.get('name') == name:
            return node
    return None


def ensure_prop(parent, name, typ='empty', value=None):
    node = child_prop(parent, name)
    if node is None:
        node = ET.SubElement(parent, 'property', {'name': name})
    node.set('type', typ)
    if value is None:
        node.attrib.pop('value', None)
    else:
        node.set('value', str(value))
    return node


def save_xml(tree, path):
    path.parent.mkdir(parents=True, exist_ok=True)
    ET.indent(tree, space='  ')
    tree.write(path, encoding='UTF-8', xml_declaration=True)


def set_channel_prop(path, channel, parent_name, name, typ, value):
    if path.exists():
        tree = ET.parse(path)
        root = tree.getroot()
    else:
        root = ET.Element('channel', {'name': channel, 'version': '1.0'})
        tree = ET.ElementTree(root)
    parent = child_prop(root, parent_name)
    if parent is None:
        parent = ET.SubElement(root, 'property', {'name': parent_name, 'type': 'empty'})
    ensure_prop(parent, name, typ, value)
    save_xml(tree, path)


def set_desktop_icons_none(path):
    tree = ET.parse(path)
    root = tree.getroot()
    desktop_icons = child_prop(root, 'desktop-icons')
    if desktop_icons is None:
        desktop_icons = ET.SubElement(root, 'property', {'name': 'desktop-icons', 'type': 'empty'})
    ensure_prop(desktop_icons, 'style', 'int', 0)
    # Explicitly hide every common built-in item as well; style=0 hides normal files and launchers too.
    file_icons = child_prop(desktop_icons, 'file-icons')
    if file_icons is None:
        file_icons = ET.SubElement(desktop_icons, 'property', {'name': 'file-icons', 'type': 'empty'})
    for item in ('show-home', 'show-filesystem', 'show-trash', 'show-removable'):
        ensure_prop(file_icons, item, 'bool', 'false')
    save_xml(tree, path)


def add_panel(panel_path):
    tree = ET.parse(panel_path)
    root = tree.getroot()
    panels = child_prop(root, 'panels')
    if panels is None:
        panels = ET.SubElement(root, 'property', {'name': 'panels', 'type': 'array'})
    panel1 = child_prop(panels, 'panel-1')
    if panel1 is None:
        panel1 = ET.SubElement(panels, 'property', {'name': 'panel-1', 'type': 'empty'})
    plugin_ids = child_prop(panel1, 'plugin-ids')
    if plugin_ids is None:
        plugin_ids = ET.SubElement(panel1, 'property', {'name': 'plugin-ids', 'type': 'array'})
    plugin_ids.set('type', 'array')
    for value in list(plugin_ids):
        plugin_ids.remove(value)
    # Use one full-width panel. Three flexible spaces before the launcher group and two after
    # compensate for the right-side tray width while keeping the icons centered on screen.
    for plugin_id in (15, 22, 23, 20, 2, 21, 24, 6, 5, 7, 1, 9):
        ET.SubElement(plugin_ids, 'value', {'type': 'int', 'value': str(plugin_id)})
    ensure_prop(panel1, 'position', 'string', 'p=12;x=0;y=0')
    ensure_prop(panel1, 'length', 'uint', 100)
    ensure_prop(panel1, 'position-locked', 'bool', 'true')
    ensure_prop(panel1, 'size', 'uint', 48)
    ensure_prop(panel1, 'background-style', 'uint', 1)
    ensure_prop(panel1, 'mode', 'int', 0)
    ensure_prop(panel1, 'disable-struts', 'bool', 'false')
    ensure_prop(panel1, 'nrows', 'uint', 1)

    for node in list(panels.findall('property')):
        if node.get('name') == 'panel-2':
            panels.remove(node)
    for node in list(panels.findall('value')):
        if node.get('type') == 'int' and node.get('value') == '2':
            panels.remove(node)

    plugins = child_prop(root, 'plugins')
    if plugins is not None:
        clock = child_prop(plugins, 'plugin-1')
        if clock is not None:
            ensure_prop(clock, 'digital-time-format', 'string', '%I:%M %p')
        for separator_id in ('plugin-15', 'plugin-21', 'plugin-22', 'plugin-23', 'plugin-24'):
            separator = child_prop(plugins, separator_id)
            if separator is None:
                separator = ET.SubElement(plugins, 'property', {'name': separator_id, 'type': 'string', 'value': 'separator'})
            ensure_prop(separator, 'expand', 'bool', 'true')
            ensure_prop(separator, 'style', 'uint', 0)
        menu = child_prop(plugins, 'plugin-20')
        if menu is not None:
            ensure_prop(menu, 'button-title', 'string', 'DC-Linux')
        # plugin-2 (docklike), plugin-20 (Whisker Menu) and right-side tray plugins
        # remain defined here; the panel-1 plugin-id array determines placement.
    save_xml(tree, panel_path)


def make_cursor_png(path):
    scale = 4
    w = h = 24
    pts = [(2, 1), (2, 18), (6, 14), (9, 22), (13, 20), (10, 13), (17, 13)]
    scaled = [(x * scale, y * scale) for x, y in pts]
    mask = Image.new('L', (w * scale, h * scale), 0)
    ImageDraw.Draw(mask).polygon(scaled, fill=220)
    blur = mask.filter(ImageFilter.GaussianBlur(3.3 * scale))
    glow = Image.new('RGBA', mask.size, (255, 20, 64, 0))
    glow.putalpha(blur.point(lambda a: int(a * 0.62)))
    base = Image.new('RGBA', mask.size, (0, 0, 0, 0))
    base.alpha_composite(glow)
    draw = ImageDraw.Draw(base)
    draw.polygon(scaled, fill=(255, 30, 75, 255), outline=(8, 8, 18, 255), width=6)
    # A slim highlight keeps the standard-size red arrow legible over both light and dark wallpaper.
    inset = [(x + 1.0, y + 1.0) for x, y in scaled]
    draw.line(inset + [inset[0]], fill=(255, 225, 232, 235), width=2, joint='curve')
    base = base.resize((w, h), Image.Resampling.LANCZOS)
    base.save(path, 'PNG', optimize=True)


def install_cursor():
    theme = ROOT / 'usr/share/icons/RedCursor'
    cursors = theme / 'cursors'
    cursors.mkdir(parents=True, exist_ok=True)
    (theme / 'index.theme').write_text(
        '[Icon Theme]\nName=RedCursor\nComment=Standard-size neon red cursor for DC-Linux\nInherits=Adwaita\n',
        encoding='utf-8'
    )
    png = ROOT / 'tmp/dc-linux-red-cursor.png'
    cfg = ROOT / 'tmp/dc-linux-red-cursor.cfg'
    png.parent.mkdir(parents=True, exist_ok=True)
    make_cursor_png(png)
    cfg.write_text('24 2 2 /tmp/dc-linux-red-cursor.png\n', encoding='utf-8')
    subprocess.run(
        ['chroot', str(ROOT), '/usr/bin/xcursorgen', '/tmp/dc-linux-red-cursor.cfg',
         '/usr/share/icons/RedCursor/cursors/left_ptr'],
        check=True
    )
    png.unlink()
    cfg.unlink()
    for alias in ('default', 'arrow', 'top_left_arrow'):
        path = cursors / alias
        if path.exists() or path.is_symlink():
            path.unlink()
        path.symlink_to('left_ptr')
    for path in (theme / 'index.theme', cursors / 'left_ptr'):
        path.chmod(0o644)


def main():
    # Enlarge the live Conky clock; keep it dynamic and strictly 24-hour, with hour/minute/date colors.
    conky = ROOT / 'usr/share/dc-linux/conky-clock.conf'
    text = conky.read_text(encoding='utf-8')
    text = text.replace('minimum_width = 260,', 'minimum_width = 360,')
    text = text.replace('maximum_width = 260,', 'maximum_width = 360,')
    text = text.replace("${alignc}${font Noto Sans:size=42}${color2}${time %H:%M}${color}\n${voffset 5}${alignc}${font Noto Sans:size=10}${color1}${time %d/%m/%Y}${color}",
                        "${alignc}${font Noto Sans:size=62}${color FF304E}${time %H}${color EAF2FF}:${color 258FFF}${time %M}${color}\n${voffset 8}${alignc}${font Noto Sans:size=18}${color 34E85F}${time %d/%m/%Y}${color}")
    if '%H' not in text or '%M' not in text or '%d/%m/%Y' not in text or 'size=62' not in text:
        raise SystemExit('Could not apply or verify the requested Conky clock format.')
    conky.write_text(text, encoding='utf-8')

    set_desktop_icons_none(SKEL / 'xfce4-desktop.xml')
    add_panel(SKEL / 'xfce4-panel.xml')
    set_channel_prop(SKEL / 'xsettings.xml', 'xsettings', 'Gtk', 'CursorThemeName', 'string', 'RedCursor')
    set_channel_prop(SKEL / 'xsettings.xml', 'xsettings', 'Gtk', 'CursorThemeSize', 'int', 24)

    # Set system-wide defaults as well as the new-account skeleton.
    XDG.mkdir(parents=True, exist_ok=True)
    xdg_desktop = XDG / 'xfce4-desktop.xml'
    if not xdg_desktop.exists():
        shutil.copy2(SKEL / 'xfce4-desktop.xml', xdg_desktop)
    set_desktop_icons_none(xdg_desktop)
    xdg_panel = XDG / 'xfce4-panel.xml'
    if not xdg_panel.exists():
        shutil.copy2(SKEL / 'xfce4-panel.xml', xdg_panel)
    add_panel(xdg_panel)
    set_channel_prop(XDG / 'xsettings.xml', 'xsettings', 'Gtk', 'CursorThemeName', 'string', 'RedCursor')
    set_channel_prop(XDG / 'xsettings.xml', 'xsettings', 'Gtk', 'CursorThemeSize', 'int', 24)

    # Also configure the pre-existing DC account so existing sessions don't override the defaults.
    USER.mkdir(parents=True, exist_ok=True)
    user_desktop = USER / 'xfce4-desktop.xml'
    if not user_desktop.exists():
        shutil.copy2(SKEL / 'xfce4-desktop.xml', user_desktop)
    set_desktop_icons_none(user_desktop)
    if not USER_PANEL.exists():
        shutil.copy2(SKEL / 'xfce4-panel.xml', USER_PANEL)
    add_panel(USER_PANEL)
    set_channel_prop(USER / 'xsettings.xml', 'xsettings', 'Gtk', 'CursorThemeName', 'string', 'RedCursor')
    set_channel_prop(USER / 'xsettings.xml', 'xsettings', 'Gtk', 'CursorThemeSize', 'int', 24)
    for path in (user_desktop, USER_PANEL, USER / 'xsettings.xml'):
        subprocess.run(['chown', '1001:1001', str(path)], check=True)
        path.chmod(0o644)

    install_cursor()
    print('Desktop defaults applied: 24-hour larger colored clock, no desktop icons, centered launcher panel, standard RedCursor at 24px.')


if __name__ == '__main__':
    main()
