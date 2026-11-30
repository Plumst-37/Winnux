#!/usr/bin/env bash
set -e

REPO_URL="https://github.com/Plumst-37/Winnux.git"
TAR_URL="https://github.com/Plumst-37/Winnux/archive/refs/heads/main.tar.gz"

if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
else
    SCRIPT_DIR=""
fi

# Soporte de instalación en 1 línea (curl -fsSL ... | bash)
if [ -z "$SCRIPT_DIR" ] || [ ! -d "${SCRIPT_DIR}/config" ] || [ ! -d "${SCRIPT_DIR}/bin" ]; then
    SRC_DIR="${HOME}/.local/share/lumade-src"
    echo -e "\033[1;35m╔══════════════════════════════════════════════════════════╗\033[0m"
    echo -e "\033[1;35m║\033[0m   \033[1;37m✨ LumaDE — Instalador Universal Multi-Distro ✨\033[0m      \033[1;35m║\033[0m"
    echo -e "\033[1;35m╚══════════════════════════════════════════════════════════╝\033[0m"
    echo "[+] Descargando LumaDE en ${SRC_DIR}..."

    if ! command -v git >/dev/null 2>&1 && ! command -v curl >/dev/null 2>&1; then
        if command -v apt-get >/dev/null 2>&1; then
            sudo apt-get update -qq && sudo apt-get install -y git curl
        elif command -v pacman >/dev/null 2>&1; then
            sudo pacman -Sy --noconfirm --needed git curl
        elif command -v dnf >/dev/null 2>&1; then
            sudo dnf install -y git curl
        elif command -v zypper >/dev/null 2>&1; then
            sudo zypper --non-interactive install git curl
        fi
    fi

    rm -rf "$SRC_DIR"
    mkdir -p "$(dirname "$SRC_DIR")"
    if command -v git >/dev/null 2>&1; then
        git clone --depth 1 "$REPO_URL" "$SRC_DIR"
    elif command -v curl >/dev/null 2>&1; then
        mkdir -p "$SRC_DIR"
        curl -fsSL "$TAR_URL" | tar -xz -C "$SRC_DIR" --strip-components=1
    elif command -v wget >/dev/null 2>&1; then
        mkdir -p "$SRC_DIR"
        wget -qO- "$TAR_URL" | tar -xz -C "$SRC_DIR" --strip-components=1
    else
        echo "[✗] Error: se requiere git, curl o wget para descargar LumaDE."
        exit 1
    fi

    chmod +x "${SRC_DIR}/install.sh"
    exec bash "${SRC_DIR}/install.sh" "$@"
fi

CONFIG_DEST="${HOME}/.config/lumade"
THEME_DEST="${HOME}/.themes"
BIN_DEST="${HOME}/.local/bin"

echo -e "\033[1;35m╔══════════════════════════════════════════════════════════╗\033[0m"
echo -e "\033[1;35m║\033[0m        \033[1;37m✨ Instalador Multi-Distro de LumaDE ✨\033[0m          \033[1;35m║\033[0m"
echo -e "\033[1;35m╚══════════════════════════════════════════════════════════╝\033[0m"

# 1. Detectar distribución (/etc/os-release) e instalar dependencias
detect_distro() {
    if [ -r /etc/os-release ]; then
        # shellcheck disable=SC1091
        . /etc/os-release
        echo "${ID:-unknown} ${ID_LIKE:-}"
    else
        echo "unknown"
    fi
}

install_lumade_packages() {
    local distro_info
    distro_info="$(detect_distro)"

    if echo "$distro_info" | grep -qiE 'debian|ubuntu|mint|pop' || command -v apt-get >/dev/null 2>&1; then
        echo "[1/5] Detectado sistema Debian/Ubuntu (${distro_info%% *}) via apt-get..."
        local core_pkgs=(
            openbox picom polybar rofi dunst feh nemo xfce4-terminal
            papirus-icon-theme network-manager-gnome pavucontrol xdotool
            brightnessctl playerctl xfce4-power-manager scrot xclip
            lxappearance arandr xfce4-taskmanager mousepad ristretto
            galculator blueman python3-gi python3-cairo gir1.2-gtk-3.0
            python3-pyside6.qtquick python3-pyside6.qtqml
            fonts-jetbrains-mono wmctrl x11-xserver-utils xinput
        )
        local opt_pkgs=(
            plank lxpolkit i3lock fonts-font-awesome fonts-inter fonts-dejavu redshift xcape
            icoutils gamemode wine wine32 wine64 winetricks dxvk libfaudio0 vulkan-tools mesa-vulkan-drivers
        )
        local missing=()
        for pkg in "${core_pkgs[@]}"; do
            dpkg -s "$pkg" >/dev/null 2>&1 || missing+=("$pkg")
        done
        if [ ${#missing[@]} -gt 0 ]; then
            sudo apt-get update -qq || true
            echo "Instalando paquetes base: ${missing[*]}"
            sudo apt-get install -y "${missing[@]}"
        fi
        for pkg in "${opt_pkgs[@]}"; do
            if ! dpkg -s "$pkg" >/dev/null 2>&1; then
                sudo apt-get install -y "$pkg" >/dev/null 2>&1 || true
            fi
        done

    elif echo "$distro_info" | grep -qiE 'arch|manjaro|endeavouros' || command -v pacman >/dev/null 2>&1; then
        echo "[1/5] Detectado sistema Arch Linux (${distro_info%% *}) via pacman..."
        local core_pkgs=(
            openbox picom polybar rofi dunst feh nemo xfce4-terminal
            papirus-icon-theme ttf-font-awesome ttf-jetbrains-mono ttf-dejavu
            network-manager-applet pavucontrol xdotool brightnessctl playerctl
            xfce4-power-manager scrot xclip lxappearance arandr xfce4-taskmanager
            mousepad ristretto galculator blueman python-gobject python-cairo
            gtk3 qt6-declarative wmctrl xorg-xsetroot xorg-xset xorg-xinput
        )
        local opt_pkgs=(
            plank lxsession polkit-gnome i3lock inter-font redshift xcape
            icoutils gamemode lib32-gamemode wine winetricks faudio lib32-faudio vulkan-icd-loader lib32-vulkan-icd-loader
        )
        sudo pacman -Sy --noconfirm --needed "${core_pkgs[@]}"
        for pkg in "${opt_pkgs[@]}"; do
            sudo pacman -S --noconfirm --needed "$pkg" >/dev/null 2>&1 || true
        done

    elif echo "$distro_info" | grep -qiE 'fedora|nobara|rhel' || command -v dnf >/dev/null 2>&1; then
        echo "[1/5] Detectado sistema Fedora (${distro_info%% *}) via dnf..."
        local core_pkgs=(
            openbox picom polybar rofi dunst feh nemo xfce4-terminal
            papirus-icon-theme fontawesome-fonts jetbrains-mono-fonts dejavu-sans-fonts
            NetworkManager-applet pavucontrol xdotool brightnessctl playerctl
            xfce4-power-manager scrot xclip lxappearance arandr xfce4-taskmanager
            mousepad ristretto galculator blueman python3-gobject python3-cairo
            gtk3 qt6-qtdeclarative wmctrl xsetroot xset xinput
        )
        local opt_pkgs=(
            plank lxpolkit polkit-gnome i3lock rsms-inter-fonts redshift xcape
            icoutils gamemode wine winetricks vulkan-loader vulkan-tools
        )
        sudo dnf install -y "${core_pkgs[@]}"
        for pkg in "${opt_pkgs[@]}"; do
            sudo dnf install -y "$pkg" >/dev/null 2>&1 || true
        done

    elif command -v zypper >/dev/null 2>&1; then
        echo "[1/5] Detectado sistema openSUSE (zypper)..."
        local core_pkgs=(
            openbox picom polybar rofi dunst feh nemo xfce4-terminal
            papirus-icon-theme fontawesome-fonts dejavu-fonts NetworkManager-applet
            pavucontrol xdotool brightnessctl playerctl xfce4-power-manager
            scrot xclip lxappearance arandr xfce4-taskmanager mousepad ristretto
            galculator blueman python3-tk wmctrl xsetroot xset xinput
        )
        local opt_pkgs=(
            plank lxpolkit polkit-gnome i3lock inter-fonts redshift
            icoutils gamemode wine winetricks vulkan-tools python3-gobject python3-cairo gtk3 libqt6-qtdeclarative
        )
        sudo zypper --non-interactive install --no-recommends "${core_pkgs[@]}" || true
        for pkg in "${opt_pkgs[@]}"; do
            sudo zypper --non-interactive install --no-recommends "$pkg" >/dev/null 2>&1 || true
        done
    else
        echo "[!] Gestor de paquetes no reconocido; asegúrate de tener openbox, picom, polybar, rofi, dunst, feh, nemo y xfce4-terminal."
    fi
}

install_lumade_packages

# Verificar dependencias esenciales antes de instalar archivos
for req in openbox polybar rofi nemo python3; do
    if ! command -v "$req" >/dev/null 2>&1; then
        echo "[✗] Falta la dependencia obligatoria: $req"
        exit 1
    fi
done

# Respaldo automático de configuraciones previas
BACKUP_DIR="${HOME}/.config/lumade-backup-$(date +%F_%H%M%S)"
if [ -d "${CONFIG_DEST}" ] || [ -f "${HOME}/.config/gtk-3.0/gtk.css" ]; then
    mkdir -p "$BACKUP_DIR"
    cp -a "${CONFIG_DEST}" "$BACKUP_DIR/" 2>/dev/null || true
    cp -a "${HOME}/.config/gtk-3.0" "$BACKUP_DIR/" 2>/dev/null || true
    cp -a "${HOME}/.config/xfce4/terminal" "$BACKUP_DIR/" 2>/dev/null || true
    echo "[+] Respaldo previo guardado en ${BACKUP_DIR}"
fi

# 2. Generar wallpapers morados
echo "[2/5] Preparando fondos de pantalla..."
python3 "${SCRIPT_DIR}/wallpapers/generate_wallpapers.py"

# 3. Copiar configuraciones de usuario
echo "[3/5] Instalando configuraciones en ${CONFIG_DEST}..."
mkdir -p "${CONFIG_DEST}" "${THEME_DEST}" "${BIN_DEST}" "${HOME}/.config/gtk-3.0"

cp -r "${SCRIPT_DIR}/config/"* "${CONFIG_DEST}/"
cp -r "${SCRIPT_DIR}/wallpapers" "${CONFIG_DEST}/"
chmod +x "${CONFIG_DEST}/polybar/launch.sh"

# Aplicar CSS unificado de Nemo/GTK3 y Terminal
mkdir -p "${HOME}/.config/gtk-3.0" "${HOME}/.config/xfce4/terminal"
[ -f "${SCRIPT_DIR}/config/gtk-3.0/gtk.css" ] && cp "${SCRIPT_DIR}/config/gtk-3.0/gtk.css" "${HOME}/.config/gtk-3.0/gtk.css"
[ -f "${SCRIPT_DIR}/config/xfce4/terminal/terminalrc" ] && cp "${SCRIPT_DIR}/config/xfce4/terminal/terminalrc" "${HOME}/.config/xfce4/terminal/terminalrc"

# Enlaces de color por defecto (Dark)
ln -sf "${CONFIG_DEST}/polybar/colors-dark.ini" "${CONFIG_DEST}/polybar/colors.ini"
ln -sf "${CONFIG_DEST}/rofi/colors-dark.rasi" "${CONFIG_DEST}/rofi/colors.rasi"

# Estado inicial
if [ ! -f "${CONFIG_DEST}/state.conf" ]; then
    cat > "${CONFIG_DEST}/state.conf" <<EOF
THEME="dark"
EFFECTS="auto"
EOF
fi

# Temas Openbox (asegurar iconos XBM de semáforo)
for t in Luma-Dark Luma-Light; do
    cp -r "${SCRIPT_DIR}/themes/${t}" "${THEME_DEST}/"
    for icon in iconify.xbm max.xbm max_toggled.xbm; do
        cp "${THEME_DEST}/${t}/openbox-3/close.xbm" "${THEME_DEST}/${t}/openbox-3/${icon}"
    done
done

# GTK-3.0 (solo crear si no existe para no pisar configuración de KDE, o configurar suavemente)
if [ ! -f "${HOME}/.config/gtk-3.0/settings.ini" ]; then
    cat > "${HOME}/.config/gtk-3.0/settings.ini" <<EOF
[Settings]
gtk-theme-name=Adwaita-dark
gtk-icon-theme-name=Papirus-Dark
gtk-font-name=Inter 10
gtk-application-prefer-dark-theme=1
EOF
fi

# Configurar Nemo como gestor de archivos por defecto con estilo limpio macOS
xdg-mime default nemo.desktop inode/directory application/x-gnome-saved-search 2>/dev/null || true
# Tema Plank estilo cristal morado (Luma-Glass)
PLANK_THEMES="${HOME}/.local/share/plank/themes"
mkdir -p "${PLANK_THEMES}"
cp -r "${SCRIPT_DIR}/themes/plank/Luma-Glass" "${PLANK_THEMES}/"

if command -v gsettings >/dev/null 2>&1; then
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ theme 'Luma-Glass' 2>/dev/null || true
    gsettings set org.nemo.preferences start-with-menu-bar false 2>/dev/null || true
    gsettings set org.nemo.preferences start-with-sidebar true 2>/dev/null || true
    gsettings set org.nemo.preferences show-location-entry false 2>/dev/null || true
    gsettings set org.nemo.preferences default-folder-viewer 'icon-view' 2>/dev/null || true
    gsettings set org.nemo.desktop show-desktop-icons true 2>/dev/null || true
    gsettings set org.nemo.desktop home-icon-visible false 2>/dev/null || true
    gsettings set org.nemo.desktop computer-icon-visible false 2>/dev/null || true
    gsettings set org.nemo.desktop trash-icon-visible true 2>/dev/null || true
fi

# Configurar Plank (Dock estilo macOS) y accesos rápidos fijados
APP_DIR="${HOME}/.local/share/applications"
mkdir -p "${APP_DIR}"

cat > "${APP_DIR}/luma-launchpad.desktop" <<EOF
[Desktop Entry]
Name=Launchpad
Comment=Todas las aplicaciones
Exec=luma-launchpad
Icon=view-app-grid-symbolic
Terminal=false
Type=Application
Categories=System;
OnlyShowIn=LumaDE;
EOF

cat > "${APP_DIR}/luma-control.desktop" <<EOF
[Desktop Entry]
Name=Centro de Control
Comment=Ajustes rápidos de LumaDE
Exec=luma-control
Icon=preferences-system
Terminal=false
Type=Application
Categories=Settings;
OnlyShowIn=LumaDE;
EOF

cat > "${APP_DIR}/luma-settings.desktop" <<EOF
[Desktop Entry]
Name=Configuración
Comment=Configuración completa del sistema LumaDE × Winnux
Exec=luma-settings
Icon=preferences-system
Terminal=false
Type=Application
Categories=Settings;System;
OnlyShowIn=LumaDE;
EOF

cat > "${APP_DIR}/luma-displays.desktop" <<EOF
[Desktop Entry]
Name=Pantallas y Monitores
Comment=Configurar doble pantalla y monitores
Exec=luma-displays
Icon=preferences-desktop-display
Terminal=false
Type=Application
Categories=Settings;
OnlyShowIn=LumaDE;
EOF

rm -f "${APP_DIR}/luma-vessel-exe.desktop" 2>/dev/null || true
cat > "${APP_DIR}/luma-winnux-exe.desktop" <<EOF
[Desktop Entry]
Name=Ejecutar con Winnux (Windows)
Comment=Abre programas y juegos de Windows (.exe, .msi) con Winnux
Exec=${BIN_DEST}/luma-win-run %f
Icon=wine
Terminal=false
Type=Application
MimeType=application/x-ms-dos-executable;application/x-msdownload;application/x-dosexec;application/vnd.microsoft.portable-executable;application/x-msi;application/x-ms-shortcut;application/x-bat;application/x-msdos-program;
NoDisplay=false
OnlyShowIn=LumaDE;
EOF

# Registrar asociación .exe/.msi/.bat/.lnk exclusivamente para LumaDE (sin afectar otros escritorios)
LUMA_MIME_LIST="${HOME}/.config/LumaDE-mimeapps.list"
mkdir -p "${HOME}/.config"
cat > "$LUMA_MIME_LIST" <<EOF
[Default Applications]
application/x-ms-dos-executable=luma-winnux-exe.desktop;
application/x-msdownload=luma-winnux-exe.desktop;
application/x-dosexec=luma-winnux-exe.desktop;
application/vnd.microsoft.portable-executable=luma-winnux-exe.desktop;
application/x-msi=luma-winnux-exe.desktop;
application/x-ms-shortcut=luma-winnux-exe.desktop;
application/x-bat=luma-winnux-exe.desktop;
application/x-msdos-program=luma-winnux-exe.desktop;
EOF
sed -i '/luma-winnux-exe\.desktop/d; /luma-vessel-exe\.desktop/d' "${HOME}/.config/mimeapps.list" "${HOME}/.local/share/applications/mimeapps.list" 2>/dev/null || true
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "${APP_DIR}" 2>/dev/null || true
if [ ! -f "${HOME}/.config/menus/applications.menu" ] && [ ! -f "/etc/xdg/menus/applications.menu" ] && [ -f "/etc/xdg/menus/gnome-applications.menu" ]; then
    mkdir -p "${HOME}/.config/menus"
    cp -f "/etc/xdg/menus/gnome-applications.menu" "${HOME}/.config/menus/applications.menu"
fi
command -v kbuildsycoca6 >/dev/null 2>&1 && kbuildsycoca6 --noincremental >/dev/null 2>&1 || true

if command -v gsettings >/dev/null 2>&1; then
    gsettings set org.cinnamon.desktop.default-applications.terminal exec 'xfce4-terminal' 2>/dev/null || true
    gsettings set org.cinnamon.desktop.default-applications.terminal exec-arg '-x' 2>/dev/null || true
fi

# Acción de menú contextual en Nemo: "Enviar al escritorio"
NEMO_ACTIONS_DIR="${HOME}/.local/share/nemo/actions"
mkdir -p "${NEMO_ACTIONS_DIR}"
cat > "${NEMO_ACTIONS_DIR}/luma-send-to-desktop.nemo_action" <<EOF
[Nemo Action]
Name=Enviar al escritorio
Comment=Crea un acceso directo en el escritorio
Exec=${BIN_DEST}/luma-send-to-desktop %F
Icon-Name=user-desktop
Selection=any
Extensions=any;
EOF

PLANK_LAUNCHERS="${HOME}/.config/plank/dock1/launchers"
mkdir -p "${PLANK_LAUNCHERS}"
if [ ! -f "${PLANK_LAUNCHERS}/01-luma-launchpad.dockitem" ]; then
    rm -f "${PLANK_LAUNCHERS}"/*.dockitem
    add_dock_item() {
        local prefix="$1"
        local desktop_path="$2"
        local name
        name="$(basename "$desktop_path")"
        [ -f "$desktop_path" ] && printf "[PlankDockItemPreferences]\nLauncher=file://%s\n" "$desktop_path" > "${PLANK_LAUNCHERS}/${prefix}-${name%.desktop}.dockitem"
    }
    add_dock_item "01" "${APP_DIR}/luma-launchpad.desktop"
    add_dock_item "02" "/usr/share/applications/nemo.desktop"
    for browser in brave-browser.desktop google-chrome.desktop chromium.desktop firefox.desktop firefox-esr.desktop; do
        if [ -f "/usr/share/applications/${browser}" ]; then
            add_dock_item "03" "/usr/share/applications/${browser}"
            break
        fi
    done
    add_dock_item "04" "/usr/share/applications/xfce4-terminal.desktop"
fi

# Tema Plank estilo cristal morado (Luma-Glass)
PLANK_THEMES="${HOME}/.local/share/plank/themes"
mkdir -p "${PLANK_THEMES}"
cp -r "${SCRIPT_DIR}/themes/plank/Luma-Glass" "${PLANK_THEMES}/"

if command -v gsettings >/dev/null 2>&1; then
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ theme 'Luma-Glass' 2>/dev/null || true
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ position 'bottom' 2>/dev/null || true
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ alignment 'center' 2>/dev/null || true
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ icon-size 44 2>/dev/null || true
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ zoom-enabled true 2>/dev/null || true
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ zoom-percent 135 2>/dev/null || true
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ hide-mode 'intelligent' 2>/dev/null || true
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ hide-delay 450 2>/dev/null || true
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ unhide-delay 0 2>/dev/null || true
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ zoom-percent 140 2>/dev/null || true
    gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ pressure-reveal false 2>/dev/null || true
    DOCK_ITEMS_LIST=$(find "${PLANK_LAUNCHERS}" -maxdepth 1 -name '*.dockitem' -printf "'%f', " 2>/dev/null | sort | sed 's/, $//')
    if [ -n "$DOCK_ITEMS_LIST" ]; then
        gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ dock-items "[${DOCK_ITEMS_LIST}]" 2>/dev/null || true
    fi
fi

# 4. Instalar comandos y sesión
echo "[4/5] Instalando scripts en ${BIN_DEST} y sesión del sistema..."
find "${SCRIPT_DIR}/bin" -maxdepth 1 -type f -exec cp {} "${BIN_DEST}/" \;
chmod +x "${BIN_DEST}/luma-"*

# Añadir ~/.local/bin al PATH si hace falta y también enlazar en /usr/local/bin para la sesión global
sudo mkdir -p /usr/local/bin /usr/share/xsessions
sudo cp "${SCRIPT_DIR}/session/luma-session" /usr/local/bin/luma-session
sudo chmod +x /usr/local/bin/luma-session
for cmd in luma-spotlight luma-launchpad luma-control luma-audio luma-wifi luma-bt luma-windows luma-wifi-status luma-vol-status luma-battery-status luma-power luma-theme luma-screenshot luma-help luma-welcome luma-displays luma-displays-watch luma-clipd luma-clipboard; do
    if [ -f "${SCRIPT_DIR}/bin/${cmd}" ]; then
        sudo cp "${SCRIPT_DIR}/bin/${cmd}" "/usr/local/bin/${cmd}"
        sudo chmod +x "/usr/local/bin/${cmd}"
    fi
done

sudo cp "${SCRIPT_DIR}/session/lumade.desktop" /usr/share/xsessions/lumade.desktop

# Instalar tema de inicio de sesión SDDM (Luma-Login) si SDDM está presente
if [ -d /usr/share/sddm/themes ]; then
    cp "${CONFIG_DEST}/wallpapers/luma-dark.png" "${SCRIPT_DIR}/themes/sddm/Luma-Login/background.png" 2>/dev/null || true
    sudo rm -rf /usr/share/sddm/themes/Luma-Login
    sudo cp -r "${SCRIPT_DIR}/themes/sddm/Luma-Login" /usr/share/sddm/themes/Luma-Login
    sudo mkdir -p /etc/sddm.conf.d
    sudo rm -f /etc/sddm.conf.d/kde_settings.conf /etc/sddm.conf.d/20-lumade.conf
    printf "[Theme]\nCurrent=Luma-Login\n" | sudo tee /etc/sddm.conf.d/99-lumade.conf >/dev/null
fi

# Instalar tema de GRUB (Luma-GRUB) si GRUB está presente (Debian/Ubuntu/Arch/Fedora/openSUSE)
GRUB_DIR=""
[ -d /boot/grub ] && GRUB_DIR="/boot/grub"
[ -z "$GRUB_DIR" ] && [ -d /boot/grub2 ] && GRUB_DIR="/boot/grub2"
if [ -n "$GRUB_DIR" ]; then
    cp "${CONFIG_DEST}/wallpapers/luma-dark.png" "${SCRIPT_DIR}/themes/grub/Luma-GRUB/background.png" 2>/dev/null || true
    sudo mkdir -p "${GRUB_DIR}/themes"
    sudo rm -rf "${GRUB_DIR}/themes/Luma-GRUB"
    sudo cp -r "${SCRIPT_DIR}/themes/grub/Luma-GRUB" "${GRUB_DIR}/themes/Luma-GRUB"
    if [ -f /etc/default/grub ]; then
        sudo sed -i '/^GRUB_THEME=/d' /etc/default/grub
        echo "GRUB_THEME=\"${GRUB_DIR}/themes/Luma-GRUB/theme.txt\"" | sudo tee -a /etc/default/grub >/dev/null
        if command -v update-grub >/dev/null 2>&1; then
            sudo update-grub >/dev/null 2>&1 || true
        elif command -v grub2-mkconfig >/dev/null 2>&1; then
            [ -f /boot/grub2/grub.cfg ] && sudo grub2-mkconfig -o /boot/grub2/grub.cfg >/dev/null 2>&1 || true
            [ -f /boot/efi/EFI/fedora/grub.cfg ] && sudo grub2-mkconfig -o /boot/efi/EFI/fedora/grub.cfg >/dev/null 2>&1 || true
        elif command -v grub-mkconfig >/dev/null 2>&1; then
            [ -f /boot/grub/grub.cfg ] && sudo grub-mkconfig -o /boot/grub/grub.cfg >/dev/null 2>&1 || true
        fi
    fi
fi

echo "[5/5] ¡LumaDE instalado correctamente!"
echo "Cierra sesión y elige 'LumaDE' en la pantalla de inicio de sesión (SDDM/LightDM)."
