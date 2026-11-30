#!/usr/bin/env bash
set -e

echo "Desinstalando Winnux..."
sudo rm -f /usr/share/xsessions/winnux.desktop
sudo rm -f /usr/local/bin/winnux-session /usr/local/bin/winnux-spotlight /usr/local/bin/winnux-power /usr/local/bin/winnux-theme /usr/local/bin/winnux-screenshot
rm -rf "${HOME}/.config/winnux"
rm -rf "${HOME}/.themes/Winnux-Dark" "${HOME}/.themes/Winnux-Light"
rm -f "${HOME}/.local/bin/winnux-spotlight" "${HOME}/.local/bin/winnux-power" "${HOME}/.local/bin/winnux-theme" "${HOME}/.local/bin/winnux-screenshot"
echo "Winnux desinstalado. Tus demás entornos (como KDE Plasma) siguen intactos."
