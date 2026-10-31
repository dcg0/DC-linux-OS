#!/usr/bin/env bash
# Menú interactivo predeterminado de DC-Linux.
[[ -t 0 && -t 1 ]] || exit 0

if [[ -t 1 && ${TERM:-dumb} != dumb ]]; then
    C_RESET=$'\033[0m'
    C_BOLD=$'\033[1m'
    C_CYAN=$'\033[1;36m'
    C_BLUE=$'\033[1;34m'
    C_GREEN=$'\033[1;32m'
    C_YELLOW=$'\033[1;33m'
    C_MAGENTA=$'\033[1;35m'
    C_RED=$'\033[1;31m'
    C_DIM=$'\033[2m'
else
    C_RESET='' C_BOLD='' C_CYAN='' C_BLUE='' C_GREEN='' C_YELLOW='' C_MAGENTA='' C_RED='' C_DIM=''
fi

clear_screen() {
    if command -v clear >/dev/null 2>&1; then clear 2>/dev/null || printf '\033[2J\033[H'; else printf '\033[2J\033[H'; fi
}

header() {
    clear_screen
    printf '%s\n' "${C_CYAN}╔══════════════════════════════════════════════════╗${C_RESET}"
    printf '%s\n' "${C_CYAN}║${C_RESET}  ${C_BOLD}${C_BLUE}D C - L I N U X${C_RESET}   ${C_MAGENTA}Terminal de control${C_RESET}           ${C_CYAN}║${C_RESET}"
    printf '%s\n' "${C_CYAN}╚══════════════════════════════════════════════════╝${C_RESET}"
    if [[ -n ${1:-} ]]; then printf '\n  %s%s%s\n\n' "$C_YELLOW" "$1" "$C_RESET"; fi
}

pause() {
    printf '\n%b' "$C_DIM"
    read -r -p 'Presiona Enter para continuar… ' _
    printf '%b' "$C_RESET"
}

run_system() {
    header 'INFORMACIÓN DEL EQUIPO'
    if command -v neofetch >/dev/null 2>&1; then
        neofetch
    else
        printf '%s\n' "${C_RED}Neofetch no está disponible.${C_RESET}"
    fi
    pause
}

run_update() {
    header 'ACTUALIZAR SISTEMA'
    printf '%s\n' 'Se actualizarán los índices y se instalarán actualizaciones disponibles.'
    printf '%s\n' "${C_YELLOW}En modo Live, los cambios se pierden al reiniciar; en una instalación persisten.${C_RESET}"
    printf '\n'
    read -r -p '¿Continuar? [s/N]: ' answer
    [[ "$answer" =~ ^([sS]|[sS][iI])$ ]] || return
    if ! command -v apt >/dev/null 2>&1; then
        printf '%s\n' "${C_RED}APT no está disponible en este sistema.${C_RESET}"
        pause
        return
    fi
    if command -v sudo >/dev/null 2>&1; then
        sudo apt update && sudo apt upgrade
    else
        apt update && apt upgrade
    fi
    pause
}

run_ranger() {
    if command -v ranger >/dev/null 2>&1; then
        ranger
    else
        header 'RANGER — ARCHIVOS'
        printf '%s\n' "${C_RED}Ranger no está instalado. Instálalo con: sudo apt install ranger${C_RESET}"
        pause
    fi
}

network_menu() {
    while :; do
        header 'REDES Y CONEXIONES'
        printf '  %b1%b  Estado de red e IP\n' "$C_GREEN" "$C_RESET"
        printf '  %b2%b  Buscar redes Wi-Fi\n' "$C_GREEN" "$C_RESET"
        printf '  %b3%b  Configurar conexiones (nmtui)\n' "$C_GREEN" "$C_RESET"
        printf '  %b4%b  Probar conexión a Internet\n' "$C_GREEN" "$C_RESET"
        printf '  %b0%b  Volver\n\n' "$C_YELLOW" "$C_RESET"
        read -r -p 'Elige una opción: ' choice || return
        case "$choice" in
            1)
                header 'ESTADO DE RED'
                if command -v nmcli >/dev/null 2>&1; then
                    nmcli general status 2>&1
                    nmcli device status 2>&1
                else
                    printf '%s\n' 'NetworkManager/nmcli no está disponible.'
                fi
                printf '\nDirecciones IP:\n'
                ip -brief address 2>&1
                pause
                ;;
            2)
                header 'REDES WI-FI'
                if command -v nmcli >/dev/null 2>&1; then nmcli device wifi list 2>&1; else printf '%s\n' 'nmcli no está disponible.'; fi
                pause
                ;;
            3)
                header 'CONFIGURAR CONEXIÓN'
                if command -v nmtui >/dev/null 2>&1; then
                    nmtui
                else
                    printf '%s\n' 'nmtui no está instalado; prueba con el icono de red del panel.'
                    pause
                fi
                ;;
            4)
                header 'PRUEBA DE INTERNET'
                printf '%s\n' 'Prueba de conectividad IP:'
                ping -c 3 -W 2 1.1.1.1 2>&1
                printf '\n%s\n' 'Prueba de resolución DNS:'
                getent hosts deb.debian.org 2>&1 || true
                pause
                ;;
            0|q|Q) return ;;
            *) printf '%s\n' "${C_RED}Opción no válida.${C_RESET}"; sleep 1 ;;
        esac
    done
}

alias_menu() {
    local alias_file="${HOME}/.bash_aliases"
    while :; do
        header 'ALIAS DE TERMINAL'
        printf '  %b1%b  Ver alias configurados\n' "$C_GREEN" "$C_RESET"
        printf '  %b2%b  Editar archivo de alias con nano\n' "$C_GREEN" "$C_RESET"
        printf '  %b0%b  Volver\n\n' "$C_YELLOW" "$C_RESET"
        read -r -p 'Elige una opción: ' choice || return
        case "$choice" in
            1)
                header 'ALIAS CONFIGURADOS'
                if [[ -f "$alias_file" ]]; then sed -n '1,200p' "$alias_file"; else printf '%s\n' 'Aún no hay un archivo ~/.bash_aliases.'; fi
                pause
                ;;
            2)
                mkdir -p "$(dirname "$alias_file")"
                touch "$alias_file"
                if command -v nano >/dev/null 2>&1; then nano "$alias_file"; else vi "$alias_file"; fi
                printf '\n%s\n' 'Los cambios se cargarán al volver al prompt o al abrir otro terminal.'
                pause
                ;;
            0|q|Q) return ;;
            *) printf '%s\n' "${C_RED}Opción no válida.${C_RESET}"; sleep 1 ;;
        esac
    done
}

main_menu() {
    while :; do
        header 'MENÚ PRINCIPAL'
        printf '  %b1%b  Actualizar sistema\n' "$C_GREEN" "$C_RESET"
        printf '  %b2%b  Sistema — Neofetch con logo DC\n' "$C_GREEN" "$C_RESET"
        printf '  %b3%b  Ranger — explorar archivos\n' "$C_GREEN" "$C_RESET"
        printf '  %b4%b  Redes — estado, Wi-Fi y configuración\n' "$C_GREEN" "$C_RESET"
        printf '  %b5%b  Alias — ver o editar comandos rápidos\n' "$C_GREEN" "$C_RESET"
        printf '  %b0%b  Salir del menú y usar el prompt\n\n' "$C_YELLOW" "$C_RESET"
        printf '%b%s%b\n' "$C_DIM" 'Selecciona el número de una opción.' "$C_RESET"
        read -r -p 'Opción: ' choice || return
        case "$choice" in
            1) run_update ;;
            2) run_system ;;
            3) run_ranger ;;
            4) network_menu ;;
            5) alias_menu ;;
            0|q|Q) printf '\n%s\n' 'Menú cerrado. Ya puedes usar la línea de comandos.'; return ;;
            *) printf '%s\n' "${C_RED}Opción no válida.${C_RESET}"; sleep 1 ;;
        esac
    done
}

main_menu
