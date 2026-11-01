# DC-Linux — variante ligera en español

Compilación experimental x86_64 basada en MX Linux 25.3 Xfce / Debian GNU/Linux 13. No es una edición oficial de esos proyectos. El repositorio es privado y la versión `v1.0-reloj-neon` permanece en borrador; no se publica al público.

## ISO recomendada

- **Archivo:** `DC-limux-OS.iso`
- **Tamaño:** 4,299,620,352 bytes (4.300 GB / 4.004 GiB)
- **SHA-256:** `82e4ca34053ae6e9139473dd9b266c189fcec98ae9f50a290c168ce8f66399d7`
- **SquashFS:** 4,222,185,472 bytes; SHA-256 `dc04f0625ff9e1b3aedc1b2162f061ee08e6760b7a4a90b6d8c9f182b6044353`

La imagen se entrega sin recomprimir en tres partes. Sus tamaños exactos son 1,572,864,000; 1,572,864,000 y 1,153,892,352 bytes. Descarga las tres partes junto con `release-manifest-ligera-es.json`, `SHA256SUMS-ligera-es`, `DC-limux-OS.iso.sha256` y `iso_release.py`. La guía [Descarga](../docs/DESCARGA.md) explica cómo reconstruir y comprobar la ISO.

## Cambios de esta variante

- Español de México (`es_MX.UTF-8`) como idioma predeterminado, teclado latinoamericano y Firefox con español de México solicitado y página de inicio `https://gooey.ai/2/LMDoj`. Algunas cadenas técnicas o de terceros pueden permanecer sin traducir.
- Reloj de 12 horas con AM/PM; horas rojas, minutos azules y fecha verde. Se conservan el tema oscuro, el fondo, los lanzadores centrados, el escritorio sin iconos y el puntero rojo neón de tamaño normal.
- Sin cuentas personales preconfiguradas, sin contraseña compartida y sin inicio automático; `root` bloqueado. LightDM ofrece manualmente una sesión invitada temporal para el sistema en vivo, y el instalador permite crear la cuenta personal.
- La clave privada DKMS queda fuera de la ISO; el certificado público permanece. APT y Firefox mantienen sus actualizaciones por los canales configurados.
- Se conservan Arduino IDE 2.3.10, FreeCAD 1.0.2, balenaEtcher 2.1.9, GNOME Boxes/QEMU y Wine. LibreOffice, Thunderbird, Java JDK, VLC y RetroPie se ofrecen en el complemento postinstalación; requiere confirmación del usuario y RetroPie una confirmación adicional. No se incluyen ROMs ni BIOS.
- El primer inicio instalado muestra una sola vez el aviso en español con el botón «Descargar e instalar»; no aparece en la sesión en vivo. El complemento también queda disponible desde el menú.

La reducción frente a la ISO segura anterior es de 282,132,480 bytes (6.16 %). La validación verificó la suma del ISO, el contenido SquashFS completo y entradas de arranque BIOS/UEFI. No se probó el arranque real en hardware o máquina virtual, el arranque seguro, la instalación en disco ni el funcionamiento de cada aplicación en todo equipo.

## Complemento postinstalación

El archivo `dc-linux-complemento-es.tar.gz` y su checksum `dc-linux-complemento-es.tar.gz.sha256` ofrecen el instalador descargable. Las cuatro aplicaciones APT requieren confirmación y autorización `sudo`. RetroPie se descarga desde el repositorio oficial y su compatibilidad con MX Linux 25/Debian 13 no está certificada.

## Artefactos históricos preservados

No se reemplazaron ni se eliminaron las ISO o archivos anteriores. La variante segura anterior permanece disponible en el borrador privado, con su tamaño y SHA-256 originales:

| Archivo histórico | Tamaño | SHA-256 |
| --- | ---: | --- |
| `DC-Linux-1.0-x86_64-reloj-24h-colores-cursor-neon-seguro.iso` | 4,581,752,832 bytes | `b07bb48d68d068f06fdf72f30f422832b7b6fe6912634151a1d3e71dfaa57c78` |
| `DC-Linux-1.0-x86_64-reloj-24h-colores-cursor-neon.iso` | 4,538,105,856 bytes | `df93fdc85fc43933c0e1891ebac1372da2436137796cc16dd10f2875963a277d` |

La segunda ISO histórica, anterior al hardening, contiene la clave privada DKMS previa: consérvala solo como archivo histórico y no la redistribuyas. Sus assets y los de la variante segura permanecen en el borrador sin sobrescritura.

Consulta [Validación](../docs/VALIDACION.md), [Compilación](../docs/COMPILACION.md), [Componentes](../docs/COMPONENTES.md) y [avisos/licencias](../NOTICE.md). No se asigna una licencia global nueva al conjunto.
