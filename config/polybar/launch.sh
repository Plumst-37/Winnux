#!/usr/bin/env bash
CONFIG_DIR="${HOME}/.config/lumade"

# Terminar instancias previas de polybar
pkill -x polybar 2>/dev/null || true
while pgrep -u "$UID" -x polybar >/dev/null; do sleep 0.2; done

# Asegurar enlace de colores por defecto
if [ ! -e "${CONFIG_DIR}/polybar/colors.ini" ]; then
    ln -sf "${CONFIG_DIR}/polybar/colors-dark.ini" "${CONFIG_DIR}/polybar/colors.ini"
fi

# Lanzar en todos los monitores conectados
if command -v xrandr >/dev/null 2>&1; then
    for m in $(xrandr --query | grep " connected" | cut -d" " -f1); do
        MONITOR="$m" polybar --config="${CONFIG_DIR}/polybar/config.ini" luma >/dev/null 2>&1 &
    done
else
    polybar --config="${CONFIG_DIR}/polybar/config.ini" luma >/dev/null 2>&1 &
fi
