#!/usr/bin/env bash
set -euo pipefail

RETROPIE_URL='https://github.com/RetroPie/RetroPie-Setup.git'
export LANG=es_MX.UTF-8
export LANGUAGE=es_MX:es:es_ES

if [[ ${EUID:-$(id -u)} -eq 0 ]]; then
    echo 'Ejecuta este complemento desde tu cuenta normal; sudo pedirá autorización cuando haga falta.' >&2
    exit 1
fi
if [[ ! -r /proc/mounts ]] || awk '$2 == "/live/linux" && $3 == "squashfs" { found=1 } END { exit !found }' /proc/mounts; then
    echo 'Este complemento es para el sistema instalado, no para la sesión Live.' >&2
    exit 1
fi
if [[ "$(uname -m)" != x86_64 ]]; then
    echo 'Este complemento está preparado para MX Linux/Debian x86_64.' >&2
    exit 1
fi
if [[ ! -r /etc/os-release ]]; then
    echo 'No se puede identificar la distribución.' >&2
    exit 1
fi
# shellcheck disable=SC1091
. /etc/os-release
case " ${ID:-} ${ID_LIKE:-} " in
    *debian*|*mx*|*antix*) ;;
    *) echo 'Se requiere MX Linux o una distribución basada en Debian.' >&2; exit 1 ;;
esac
command -v sudo >/dev/null || { echo 'Falta sudo; solicita asistencia al administrador.' >&2; exit 1; }
command -v apt-get >/dev/null || { echo 'No se encontró APT.' >&2; exit 1; }

APP_PACKAGES=(
    libreoffice
    libreoffice-l10n-es
    libreoffice-help-es
    thunderbird
    thunderbird-l10n-es-mx
    default-jdk
    vlc
    vlc-l10n
)
OPTIONAL_LANGUAGE_PACKAGES=(hunspell-es)
RETROPIE_PREREQUISITES=(git dialog unzip xmlstarlet)

cat <<'INFO'
Complemento opcional de aplicaciones de DC-Linux

Desde los repositorios APT configurados y firmados por la distribución:
- LibreOffice con traducción y ayuda en español
- Thunderbird con paquete de idioma español de México
- Java JDK predeterminado de la distribución
- VLC

RetroPie se descarga aparte desde su configurador oficial. La guía oficial cubre Ubuntu y distribuciones basadas en Debian, pero no certifica MX Linux 25/Debian 13; su instalación puede fallar o requerir compilación prolongada. No incluye ROMs ni BIOS.

Se requiere conexión a Internet, autorización administrativa mediante sudo y espacio libre suficiente (se recomiendan al menos 4 GB para las aplicaciones y más espacio si se compila RetroPie).
INFO
read -r -p '¿Descargar e instalar ahora LibreOffice, Thunderbird, Java JDK y VLC? [s/N] ' answer
[[ "$answer" =~ ^[sS]$ ]] || { echo 'No se instaló ninguna aplicación.'; exit 0; }

sudo -v
sudo apt-get update

missing=()
for package in "${APP_PACKAGES[@]}"; do
    candidate=$(apt-cache policy "$package" 2>/dev/null | awk '/Candidate:/ {print $2; exit}')
    if [[ -z "$candidate" || "$candidate" == '(none)' ]]; then missing+=("$package"); fi
done
if (( ${#missing[@]} )); then
    printf 'Faltan paquetes en los repositorios APT configurados: %s\n' "${missing[*]}" >&2
    echo 'No se instalará un subconjunto incompleto; revisa la red y las fuentes oficiales de la distribución.' >&2
    exit 1
fi
for package in "${OPTIONAL_LANGUAGE_PACKAGES[@]}"; do
    candidate=$(apt-cache policy "$package" 2>/dev/null | awk '/Candidate:/ {print $2; exit}')
    [[ -z "$candidate" || "$candidate" == '(none)' ]] || APP_PACKAGES+=("$package")
done

sudo apt-get install "${APP_PACKAGES[@]}"

echo
read -r -p '¿Descargar ahora RetroPie-Setup desde su repositorio oficial y abrir su menú? [s/N] ' retropie_answer
[[ "$retropie_answer" =~ ^[sS]$ ]] || { echo 'RetroPie no se descargó; puedes repetir este complemento desde el menú.'; exit 0; }

sudo apt-get install "${RETROPIE_PREREQUISITES[@]}"
RETROPIE_DIR="$HOME/RetroPie-Setup"
if [[ -e "$RETROPIE_DIR" ]]; then
    if [[ ! -d "$RETROPIE_DIR/.git" ]]; then
        echo "La ruta $RETROPIE_DIR ya existe y no parece ser el repositorio oficial; no se sobrescribirá." >&2
        exit 1
    fi
    origin=$(git -C "$RETROPIE_DIR" remote get-url origin 2>/dev/null || true)
    if [[ "$origin" != "$RETROPIE_URL" ]]; then
        echo 'La carpeta existente no apunta al repositorio oficial de RetroPie; no se modificará.' >&2
        exit 1
    fi
    if [[ -n "$(git -C "$RETROPIE_DIR" status --porcelain)" ]]; then
        echo 'El repositorio RetroPie existente tiene cambios locales; no se actualizará.' >&2
        exit 1
    fi
    git -C "$RETROPIE_DIR" pull --ff-only
else
    git clone --depth=1 "$RETROPIE_URL" "$RETROPIE_DIR"
fi
printf 'Código oficial descargado en: %s\n' "$RETROPIE_DIR"
printf 'Commit descargado: %s\n' "$(git -C "$RETROPIE_DIR" rev-parse --short HEAD)"
read -r -p 'La compatibilidad con MX/Debian 13 no está certificada. ¿Abrir el configurador oficial con autorización sudo? [s/N] ' launch_answer
if [[ "$launch_answer" =~ ^[sS]$ ]]; then
    (cd "$RETROPIE_DIR" && sudo ./retropie_setup.sh)
else
    echo 'Cuando quieras, revisa la guía oficial: https://retropie.org.uk/docs/Debian/'
fi
