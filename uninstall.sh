#!/usr/bin/env bash
set -e

echo "Desinstalando Winnux..."
sudo rm -f /usr/share/xsessions/winnux.desktop /usr/local/bin/winnux-session
sudo rm -f /usr/local/bin/winnux-*
rm -f "${HOME}/.local/bin/winnux-"*
rm -f "${HOME}/.local/share/applications/winnux-"*.desktop
rm -f "${HOME}/.config/Winnux-mimeapps.list" "${XDG_CONFIG_HOME:-${HOME}/.config}/winnux-mimeapps.list"
rm -rf "${HOME}/.config/winnux" "${HOME}/.themes/Winnux-Dark" "${HOME}/.themes/Winnux-Light"
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "${HOME}/.local/share/applications" 2>/dev/null || true
echo "Winnux desinstalado correctamente. Tus demás entornos de escritorio siguen intactos."
