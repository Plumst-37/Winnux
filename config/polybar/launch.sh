#!/usr/bin/env bash
CONFIG_DIR="${HOME}/.config/winnux"

# Bloqueo exclusivo para evitar lanzamientos simultáneos que dupliquen la barra
exec 9>/tmp/winnux-polybar.lock
flock -x 9

# Terminar cualquier instancia previa de polybar de forma limpia
pkill -x polybar 2>/dev/null || true
for _ in 1 2 3 4 5; do
    pgrep -u "$UID" -x polybar >/dev/null || break
    sleep 0.2
done
pkill -9 -x polybar 2>/dev/null || true

if [ ! -e "${CONFIG_DIR}/polybar/colors.ini" ]; then
    ln -sf "${CONFIG_DIR}/polybar/colors-dark.ini" "${CONFIG_DIR}/polybar/colors.ini"
fi

# Escalado adaptativo del Dock según resolución del monitor principal
if command -v xrandr >/dev/null 2>&1 && command -v gsettings >/dev/null 2>&1; then
    H=$(xrandr --query 2>/dev/null | awk '/ connected/{for(i=1;i<=NF;i++) if($i ~ /^[0-9]+x[0-9]+\+/){split($i,a,"[x+]"); print a[2]; exit}}')
    if [ -n "$H" ]; then
        if [ "$H" -le 800 ]; then
            gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ icon-size 42 2>/dev/null || true
        elif [ "$H" -le 1100 ]; then
            gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ icon-size 48 2>/dev/null || true
        else
            gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ icon-size 56 2>/dev/null || true
        fi
    fi
fi

# Lanzar exactamente UNA barra por cada monitor activo único
if command -v xrandr >/dev/null 2>&1; then
    MONITORS=$(xrandr --listactivemonitors 2>/dev/null | awk 'NR>1{print $NF}' | awk '!seen[$0]++')
    if [ -z "$MONITORS" ]; then
        MONITORS=$(xrandr --query | awk '/ connected/{print $1}' | awk '!seen[$0]++')
    fi
    for m in $MONITORS; do
        MONITOR="$m" polybar --config="${CONFIG_DIR}/polybar/config.ini" winnux >/dev/null 2>&1 9>&- &
    done
else
    polybar --config="${CONFIG_DIR}/polybar/config.ini" winnux >/dev/null 2>&1 9>&- &
fi
