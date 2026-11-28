#!/usr/bin/env bash
set -e

echo "Desinstalando LumaDE..."
sudo rm -f /usr/share/xsessions/lumade.desktop
sudo rm -f /usr/local/bin/luma-session /usr/local/bin/luma-spotlight /usr/local/bin/luma-power /usr/local/bin/luma-theme /usr/local/bin/luma-screenshot
rm -rf "${HOME}/.config/lumade"
rm -rf "${HOME}/.themes/Luma-Dark" "${HOME}/.themes/Luma-Light"
rm -f "${HOME}/.local/bin/luma-spotlight" "${HOME}/.local/bin/luma-power" "${HOME}/.local/bin/luma-theme" "${HOME}/.local/bin/luma-screenshot"
echo "LumaDE desinstalado. Tus demás entornos (como KDE Plasma) siguen intactos."
