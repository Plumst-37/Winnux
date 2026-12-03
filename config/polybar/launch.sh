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

# Una sola barra, siempre en el monitor principal (o el inferior solo si están apilados verticalmente)
PRIMARY=""
if command -v xrandr >/dev/null 2>&1; then
    PRIMARY=$(xrandr --query 2>/dev/null | awk '
        / connected/{
            name=$1; is_p=0; geom=""
            for(i=1;i<=NF;i++){
                if($i=="primary") is_p=1
                if($i~/^[0-9]+x[0-9]+\+[0-9]+\+[0-9]+$/) geom=$i
            }
            if(geom!=""){
                split(geom,a,"[x+]")
                mons[NR]=name; y[NR]=a[4]; bot[NR]=a[4]+a[2]; p[NR]=is_p
                if(is_p){ p_name=name; p_bot=a[4]+a[2] }
            }
        }
        END{
            chosen=p_name
            for(i in mons){
                if(chosen==""){ chosen=mons[i]; p_bot=bot[i] }
                if(p_name!="" && y[i] >= p_bot){
                    if(bot[i] > max_b){ max_b=bot[i]; below=mons[i] }
                }
            }
            print (below != "" ? below : chosen)
        }')
fi
if [ -n "$PRIMARY" ]; then
    MONITOR="$PRIMARY" polybar --config="${CONFIG_DIR}/polybar/config.ini" winnux >/dev/null 2>&1 9>&- &
else
    polybar --config="${CONFIG_DIR}/polybar/config.ini" winnux >/dev/null 2>&1 9>&- &
fi
command -v xfdesktop >/dev/null 2>&1 && xfdesktop --reload >/dev/null 2>&1 9>&- &
