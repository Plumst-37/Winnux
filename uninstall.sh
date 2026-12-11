#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STATE_DIR="${XDG_STATE_HOME:-${HOME}/.local/state}/winnux"
MANIFEST_FILE="${STATE_DIR}/manifest.json"
DRY_RUN=0
USER_ONLY=0
FORCE=0

for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=1 ;;
        --user-only) USER_ONLY=1 ;;
        --force) FORCE=1 ;;
        --help|-h)
            cat <<'USAGE'
Uso: ./uninstall.sh [opciones]
  --dry-run     Muestra qué se eliminaría o restauraría sin hacer cambios
  --user-only   Solo revierte archivos en $HOME (sin usar sudo)
  --force       Sobrescribe archivos aunque hayan sido modificados tras instalar
USAGE
            exit 0
            ;;
    esac
done

echo "Desinstalando Winnux..."
echo "Protegidos (no se eliminan): prefijos Wine (~/.wine, ~/.local/share/winnux), Steam/juegos y datos personales."

STATE_HELPER=""
for cand in \
    "${SCRIPT_DIR}/bin/winnux-install-state" \
    "${STATE_DIR}/winnux-install-state" \
    "${HOME}/.local/bin/winnux-install-state"; do
    if [ -f "$cand" ]; then
        STATE_HELPER="$cand"
        break
    fi
done

if [ -f "$MANIFEST_FILE" ] && [ -n "$STATE_HELPER" ]; then
    args=("restore" "$MANIFEST_FILE")
    [ "$USER_ONLY" -eq 1 ] && args+=("--user-only")
    [ "$DRY_RUN" -eq 1 ] && args+=("--dry-run")
    [ "$FORCE" -eq 1 ] && args+=("--force")
    python3 "$STATE_HELPER" "${args[@]}"
else
    echo "[!] No se encontró manifiesto de respaldo previo (${MANIFEST_FILE})."
    echo "[!] Modo heredado: solo se eliminarán archivos propios de Winnux; los ajustes previos no respaldados no se sobreescriben."
    run_rm() {
        if [ "$DRY_RUN" -eq 1 ]; then
            echo "[dry-run] rm -rf $*"
        else
            rm -rf "$@"
        fi
    }
    if [ "$USER_ONLY" -eq 0 ] && [ "${WINNUX_SKIP_SUDO:-0}" != "1" ]; then
        if [ "$DRY_RUN" -eq 1 ]; then
            echo "[dry-run] sudo rm -f /usr/share/xsessions/winnux.desktop /usr/local/bin/winnux-*"
        else
            sudo rm -f /usr/share/xsessions/winnux.desktop /usr/local/bin/winnux-*
        fi
        echo "[i] Archivos de sistema opcionales que puedes revisar/eliminar manualmente si existieran:"
        for sf in \
            /etc/sysctl.d/99-winnux-gaming.conf \
            /etc/udev/rules.d/99-winnux-gaming.rules \
            /etc/udev/rules.d/60-winnux-io-scheduler.rules \
            /etc/systemd/journald.conf.d/99-winnux.conf \
            /etc/systemd/system/winnux-latencyflex.service \
            /etc/environment.d/99-winnux-latencyflex.conf; do
            [ -e "$sf" ] && echo "    - $sf"
        done
    fi
    run_rm "${HOME}/.local/bin/winnux-"*
    run_rm "${HOME}/.local/share/applications/winnux-"*.desktop
    run_rm "${HOME}/.config/Winnux-mimeapps.list" "${XDG_CONFIG_HOME:-${HOME}/.config}/winnux-mimeapps.list"
    run_rm "${HOME}/.config/autostart/winnux-desktop.desktop"
    run_rm "${HOME}/.themes/Winnux-Dark" "${HOME}/.themes/Winnux-Light"
    for bdir in "${HOME}/.config"/xfce4-backup-*; do
        [ -d "$bdir" ] && echo "[i] Respaldo XFCE encontrado: $bdir"
    done
fi

if [ "$DRY_RUN" -eq 0 ]; then
    rm -rf "${HOME}/.config/winnux"
    command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "${HOME}/.local/share/applications" 2>/dev/null || true
fi

echo "Winnux desinstalado. Tus prefijos Wine, juegos y datos personales siguen intactos."
