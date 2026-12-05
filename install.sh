#!/usr/bin/env bash
set -e

REPO_URL="https://github.com/Plumst-37/Winnux.git"
TAR_URL="https://github.com/Plumst-37/Winnux/archive/refs/heads/main.tar.gz"

detect_distro() (
    if [ -r /etc/os-release ]; then
        # shellcheck disable=SC1091
        . /etc/os-release
        echo "${ID:-unknown} ${ID_LIKE:-}"
    else
        echo "unknown"
    fi
)

detect_package_manager() {
    local family
    local -a families
    read -r -a families <<< "$1"
    # Prefer the distribution ID, then each family listed in ID_LIKE.
    for family in "${families[@]}"; do
        case "$family" in
            debian|ubuntu|linuxmint|pop|zorin) echo apt-get; return ;;
            arch|archlinux|manjaro|endeavouros|cachyos) echo pacman; return ;;
            fedora|nobara|rhel|ultramarine) echo dnf; return ;;
            opensuse*|suse) echo zypper; return ;;
        esac
    done
    local manager
    for manager in apt-get pacman dnf zypper; do
        if command -v "$manager" >/dev/null 2>&1; then
            echo "$manager"
            return
        fi
    done
}

if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
else
    SCRIPT_DIR=""
fi

# Soporte de instalación en 1 línea (curl -fsSL ... | bash)
if [ -z "$SCRIPT_DIR" ] || [ ! -d "${SCRIPT_DIR}/config" ] || [ ! -d "${SCRIPT_DIR}/bin" ]; then
    SRC_DIR="${HOME}/.local/share/winnux-src"
    echo -e "\033[1;35m╔══════════════════════════════════════════════════════════╗\033[0m"
    echo -e "\033[1;35m║\033[0m    \033[1;37m✨ Winnux — Escritorio XFCE 4 + Apps Windows ✨\033[0m      \033[1;35m║\033[0m"
    echo -e "\033[1;35m╚══════════════════════════════════════════════════════════╝\033[0m"
    echo "[+] Descargando Winnux en ${SRC_DIR}..."

    if ! command -v git >/dev/null 2>&1 && ! command -v curl >/dev/null 2>&1; then
        bootstrap_manager="$(detect_package_manager "$(detect_distro)")"
        if [ "$bootstrap_manager" = apt-get ]; then
            sudo apt-get update -qq && sudo apt-get install -y git curl
        elif [ "$bootstrap_manager" = pacman ]; then
            if ! sudo pacman -S --noconfirm --needed git curl; then
                echo "[!] No se pudo instalar Git o curl. Si el catálogo está desactualizado, actualiza Arch con sudo pacman -Syu y vuelve a ejecutar el instalador."
                exit 1
            fi
        elif [ "$bootstrap_manager" = dnf ]; then
            sudo dnf install -y git curl
        elif [ "$bootstrap_manager" = zypper ]; then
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
        echo "[✗] Error: se requiere git, curl o wget para descargar Winnux."
        exit 1
    fi

    chmod +x "${SRC_DIR}/install.sh"
    exec bash "${SRC_DIR}/install.sh" "$@"
fi

CONFIG_DEST="${HOME}/.config/winnux"
BIN_DEST="${HOME}/.local/bin"

echo -e "\033[1;35m╔══════════════════════════════════════════════════════════╗\033[0m"
echo -e "\033[1;35m║\033[0m    \033[1;37m✨ Instalador Multi-Distro de Winnux (XFCE 4) ✨\033[0m     \033[1;35m║\033[0m"
echo -e "\033[1;35m╚══════════════════════════════════════════════════════════╝\033[0m"

install_winnux_packages() {
    local distro_info manager
    distro_info="$(detect_distro)"
    manager="$(detect_package_manager "$distro_info")"

    if [ "$manager" = apt-get ]; then
        echo "[1/5] Detectado sistema Debian/Ubuntu (${distro_info%% *}) via apt-get..."
        local core_pkgs=(
            xfce4-session xfwm4 xfce4-panel xfce4-settings xfdesktop4
            xfce4-whiskermenu-plugin xfce4-genmon-plugin xfce4-pulseaudio-plugin polybar plank
            xfce4-notifyd xfce4-screenshooter xfce4-taskmanager xfce4-terminal
            thunar thunar-archive-plugin nautilus mousepad ristretto galculator
            papirus-icon-theme network-manager network-manager-gnome pavucontrol blueman bluez
            xcape brightnessctl python3-gi python3-cairo gir1.2-gtk-3.0 python3-tk wmctrl x11-xserver-utils xinput
        )
        local opt_pkgs=(
            fonts-inter fonts-dejavu fonts-font-awesome icoutils binutils gamemode switcheroo-control
            wine winetricks dxvk libfaudio0 vulkan-tools mesa-vulkan-drivers libgl1-mesa-dri mangohud
        )
        local architecture
        architecture="$(dpkg --print-architecture)"
        case "$architecture" in
            amd64)
                opt_pkgs+=(wine64)
                if ! dpkg --print-foreign-architectures | grep -qx i386; then
                    echo "[+] Habilitando paquetes i386 para Wine de 32 bits."
                    sudo dpkg --add-architecture i386 || echo "[!] No se pudo habilitar i386."
                fi
                if dpkg --print-foreign-architectures | grep -qx i386; then
                    opt_pkgs+=(wine32:i386 libvulkan1:i386 mesa-vulkan-drivers:i386 libgl1-mesa-dri:i386 mangohud:i386)
                fi
                ;;
            i386) opt_pkgs+=(wine32) ;;
        esac
        sudo apt-get update -qq || true
        if apt-cache show dxvk >/dev/null 2>&1; then
            case "$architecture" in
                amd64)
                    opt_pkgs+=(dxvk-wine64)
                    if dpkg --print-foreign-architectures | grep -qx i386; then
                        opt_pkgs+=(dxvk-wine32:i386)
                    fi
                    ;;
                i386) opt_pkgs+=(dxvk-wine32) ;;
            esac
        fi
        local missing=()
        for pkg in "${core_pkgs[@]}"; do
            dpkg -s "$pkg" >/dev/null 2>&1 || missing+=("$pkg")
        done
        if [ ${#missing[@]} -gt 0 ]; then
            echo "Instalando XFCE 4 y herramientas base..."
            sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "${missing[@]}"
        fi
        for pkg in "${opt_pkgs[@]}"; do
            if [ "$(dpkg-query -W -f='${db:Status-Status}' "$pkg" 2>/dev/null)" != installed ] &&
               ! sudo DEBIAN_FRONTEND=noninteractive apt-get install -y "$pkg" >/dev/null 2>&1; then
                case "$pkg" in
                    wine|wine64|wine32*|dxvk-wine*|libvulkan1:i386|mesa-vulkan-drivers*|libgl1-mesa-dri*)
                        echo "[!] No se pudo instalar $pkg. La compatibilidad de Windows puede quedar limitada."
                        ;;
                esac
            fi
        done

    elif [ "$manager" = pacman ]; then
        echo "[1/5] Detectado sistema Arch Linux (${distro_info%% *}) via pacman..."
        local core_pkgs=(
            xfce4 xfce4-whiskermenu-plugin xfce4-genmon-plugin xfce4-pulseaudio-plugin
            xfce4-notifyd xfce4-screenshooter xfce4-taskmanager xfce4-terminal
            thunar thunar-archive-plugin nautilus mousepad ristretto galculator
            papirus-icon-theme network-manager-applet pavucontrol blueman
            python-gobject python-cairo gtk3 tk wmctrl xorg-xsetroot xorg-xset xorg-xinput
        )
        local opt_pkgs=(
            inter-font ttf-dejavu ttf-font-awesome icoutils binutils gamemode switcheroo-control
            wine winetricks vulkan-icd-loader vulkan-tools mangohud
        )
        # Refreshing the package catalog without a full system upgrade is unsupported on Arch.
        if ! sudo pacman -S --noconfirm --needed "${core_pkgs[@]}"; then
            echo "[!] No se pudieron instalar las dependencias base. Si el catálogo está desactualizado, actualiza Arch con sudo pacman -Syu y vuelve a ejecutar el instalador."
            return 1
        fi
        if [ "$(uname -m)" = x86_64 ]; then
            if pacman-conf --repo-list | grep -qx multilib; then
                opt_pkgs+=(lib32-gamemode lib32-vulkan-icd-loader lib32-mangohud)
                local driver
                for driver in mesa vulkan-intel vulkan-radeon vulkan-nouveau nvidia-utils; do
                    if pacman -Qq "$driver" >/dev/null 2>&1; then
                        opt_pkgs+=("lib32-$driver")
                    fi
                done
            else
                echo "[!] Multilib no está habilitado. Las bibliotecas gráficas de 32 bits pueden faltar."
            fi
        fi
        for pkg in "${opt_pkgs[@]}"; do
            if ! sudo pacman -S --noconfirm --needed "$pkg" >/dev/null 2>&1; then
                case "$pkg" in
                    wine|*vulkan*|lib32-mesa|lib32-nvidia-utils)
                        echo "[!] No se pudo instalar $pkg. La compatibilidad de Windows puede quedar limitada."
                        ;;
                esac
            fi
        done

    elif [ "$manager" = dnf ]; then
        echo "[1/5] Detectado sistema Fedora (${distro_info%% *}) via dnf..."
        local core_pkgs=(
            xfce4-session xfwm4 xfce4-panel xfce4-settings xfdesktop thunar
            xfce4-whiskermenu-plugin xfce4-genmon-plugin xfce4-pulseaudio-plugin polybar plank
            xfce4-notifyd xfce4-screenshooter xfce4-taskmanager xfce4-terminal
            mousepad ristretto galculator papirus-icon-theme NetworkManager-applet
            pavucontrol blueman bluez xcape brightnessctl python3-gobject python3-cairo gtk3 python3-tkinter wmctrl xset xinput
        )
        local opt_pkgs=(
            rsms-inter-fonts dejavu-sans-fonts fontawesome-fonts icoutils binutils gamemode switcheroo-control
            wine winetricks vulkan-loader vulkan-tools mesa-dri-drivers mesa-vulkan-drivers mangohud
        )
        if [ "$(uname -m)" = x86_64 ]; then
            opt_pkgs+=(vulkan-loader.i686 mesa-dri-drivers.i686 mesa-vulkan-drivers.i686)
        fi
        sudo dnf install -y "${core_pkgs[@]}"
        for pkg in "${opt_pkgs[@]}"; do
            if ! sudo dnf install -y "$pkg" >/dev/null 2>&1; then
                case "$pkg" in
                    wine|vulkan-loader*|mesa-dri-drivers*|mesa-vulkan-drivers*)
                        echo "[!] No se pudo instalar $pkg. La compatibilidad de Windows puede quedar limitada."
                        ;;
                esac
            fi
        done

    elif [ "$manager" = zypper ]; then
        echo "[1/5] Detectado sistema openSUSE (${distro_info%% *}) via zypper..."
        local core_pkgs=(
            patterns-xfce-xfce xfce4-whiskermenu-plugin xfce4-genmon-plugin polybar plank
            xfce4-pulseaudio-plugin xfce4-notifyd xfce4-screenshooter xfce4-taskmanager
            xfce4-terminal thunar mousepad ristretto galculator papirus-icon-theme
            NetworkManager-applet pavucontrol blueman bluez xcape brightnessctl
            python3-gobject python3-cairo gtk3 python3-tk wmctrl xset xinput
        )
        local opt_pkgs=(
            inter-fonts dejavu-fonts fontawesome-fonts icoutils binutils gamemode switcheroo-control wine winetricks vulkan-tools
        )
        if [ "$(uname -m)" = x86_64 ]; then
            opt_pkgs+=(libvulkan1-32bit)
            local driver
            for driver in Mesa-dri Mesa-dri-nouveau libvulkan_intel libvulkan_radeon libvulkan_nouveau; do
                if rpm -q "$driver" >/dev/null 2>&1; then
                    opt_pkgs+=("$driver-32bit")
                fi
            done
        fi
        sudo zypper --non-interactive install --no-recommends "${core_pkgs[@]}" || true
        for pkg in "${opt_pkgs[@]}"; do
            if ! sudo zypper --non-interactive install --no-recommends "$pkg" >/dev/null 2>&1; then
                case "$pkg" in
                    wine|*-32bit)
                        echo "[!] No se pudo instalar $pkg. La compatibilidad de Windows puede quedar limitada."
                        ;;
                esac
            fi
        done
    else
        echo "[!] Gestor de paquetes no reconocido; asegúrate de tener xfce4, thunar, wine y python3-gi."
    fi
}

install_winnux_packages

for req in startxfce4 xfwm4 xfce4-panel thunar python3; do
    if ! command -v "$req" >/dev/null 2>&1; then
        echo "[✗] Falta la dependencia obligatoria: $req"
        exit 1
    fi
done

echo "[2/5] Preparando fondos de pantalla..."
python3 "${SCRIPT_DIR}/wallpapers/generate_wallpapers.py"

echo "[3/5] Configurando escritorio XFCE 4 optimizado y Thunar..."
mkdir -p "${CONFIG_DEST}" "${BIN_DEST}" "${HOME}/.config/xfce4/xfconf/xfce-perchannel-xml" "${HOME}/.config/xfce4/panel" "${HOME}/.config/Thunar" "${HOME}/.config/gtk-3.0" "${HOME}/.themes"
cp -rf "${SCRIPT_DIR}/wallpapers" "${CONFIG_DEST}/"
[ -f "${SCRIPT_DIR}/config/winnux-profiles.json" ] && cp -f "${SCRIPT_DIR}/config/winnux-profiles.json" "${CONFIG_DEST}/winnux-profiles.json"

# Barra inferior Polybar (cápsula flotante) y limpieza de autostart heredado
mkdir -p "${CONFIG_DEST}/polybar"
cp -f "${SCRIPT_DIR}/config/polybar/"*.ini "${SCRIPT_DIR}/config/polybar/launch.sh" "${CONFIG_DEST}/polybar/"
chmod +x "${CONFIG_DEST}/polybar/launch.sh"
[ -e "${CONFIG_DEST}/polybar/colors.ini" ] || ln -sf "${CONFIG_DEST}/polybar/colors-dark.ini" "${CONFIG_DEST}/polybar/colors.ini"
mkdir -p "${HOME}/.local/share/plank/themes/Winnux-Glass"
[ -f "${SCRIPT_DIR}/themes/plank/Winnux-Glass/dock.theme" ] && cp -f "${SCRIPT_DIR}/themes/plank/Winnux-Glass/dock.theme" "${HOME}/.local/share/plank/themes/Winnux-Glass/dock.theme"
mkdir -p "${HOME}/.config/autostart"
rm -f "${HOME}/.config/autostart/polybar.desktop" "${HOME}/.config/autostart/plank.desktop"
cat > "${HOME}/.config/autostart/nm-applet.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Network
Hidden=true
EOF
cat > "${HOME}/.config/autostart/blueman.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Bluetooth Manager
Hidden=true
EOF
cat > "${HOME}/.config/autostart/winnux-desktop.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Winnux Desktop Bar & Dock
Exec=sh -c 'sleep 1.5; pkill -x xfce4-panel 2>/dev/null || true; "${CONFIG_DEST}/polybar/launch.sh"; command -v plank >/dev/null 2>&1 && { pkill -x plank 2>/dev/null || true; plank >/dev/null 2>&1 & }; command -v xcape >/dev/null 2>&1 && { pkill -x xcape 2>/dev/null || true; xcape -e "Super_L=F12" >/dev/null 2>&1 & }; command -v winnux-control >/dev/null 2>&1 && { winnux-control --daemon >/dev/null 2>&1 & }; command -v winnux-bar-watch >/dev/null 2>&1 && { pkill -x winnux-bar-watch 2>/dev/null || true; winnux-bar-watch >/dev/null 2>&1 & }; if [ -f "${CONFIG_DEST}/wallpapers/winnux-dark.png" ] && command -v xfconf-query >/dev/null 2>&1; then for p in \$(xfconf-query -c xfce4-desktop -l 2>/dev/null | grep -E "/(last-image|last-single-image|image-path)\$"); do c="\$(xfconf-query -c xfce4-desktop -p "\$p" 2>/dev/null || true)"; [ -z "\$c" ] || [[ "\$c" == */usr/share/* ]] && xfconf-query -c xfce4-desktop -p "\$p" -s "${CONFIG_DEST}/wallpapers/winnux-dark.png" 2>/dev/null || true; done; fi'
OnlyShowIn=Winnux;XFCE;
X-XFCE-Autostart-Override=true
EOF

# Tema de ventanas XFWM4 unificado (Winnux-Dark / Winnux-Light) y WhiteSur-gtk-theme
[ -d "${SCRIPT_DIR}/themes/Winnux-Dark" ] && cp -rf "${SCRIPT_DIR}/themes/Winnux-Dark" "${HOME}/.themes/"
[ -d "${SCRIPT_DIR}/themes/Winnux-Light" ] && cp -rf "${SCRIPT_DIR}/themes/Winnux-Light" "${HOME}/.themes/"
if [ ! -d "${HOME}/.themes/WhiteSur-Dark" ] && command -v git >/dev/null 2>&1 && command -v sassc >/dev/null 2>&1; then
    ws_tmp="$(mktemp -d)"
    if git clone --depth 1 https://github.com/vinceliuice/WhiteSur-gtk-theme.git "${ws_tmp}/ws" >/dev/null 2>&1; then
        "${ws_tmp}/ws/install.sh" -c dark -c light -l >/dev/null 2>&1 || true
    fi
    rm -rf "$ws_tmp"
fi

# Respaldar configuración XFCE previa si existía
if [ -d "${HOME}/.config/xfce4/xfconf/xfce-perchannel-xml" ] && [ ! -f "${HOME}/.config/xfce4/.winnux_configured" ]; then
    cp -a "${HOME}/.config/xfce4" "${HOME}/.config/xfce4-backup-$(date +%F_%H%M%S)" 2>/dev/null || true
fi
cp -f "${SCRIPT_DIR}/config/xfce4/xfconf/xfce-perchannel-xml/"*.xml "${HOME}/.config/xfce4/xfconf/xfce-perchannel-xml/"
[ -d "${SCRIPT_DIR}/config/xfce4/panel" ] && cp -rf "${SCRIPT_DIR}/config/xfce4/panel/"* "${HOME}/.config/xfce4/panel/" 2>/dev/null || true
touch "${HOME}/.config/xfce4/.winnux_configured"

[ -f "${SCRIPT_DIR}/config/Thunar/uca.xml" ] && cp -f "${SCRIPT_DIR}/config/Thunar/uca.xml" "${HOME}/.config/Thunar/uca.xml"
if command -v nautilus >/dev/null 2>&1; then
    xdg-mime default org.gnome.Nautilus.desktop inode/directory 2>/dev/null || true
    echo "FileManager=nautilus" > "${HOME}/.config/xfce4/helpers.rc"
fi

if [ ! -f "${CONFIG_DEST}/state.conf" ]; then
    cat > "${CONFIG_DEST}/state.conf" <<EOF
THEME="dark"
EFFECTS="auto"
EOF
fi

# Iconos Winnux y CSS moderno para barra inferior en XFCE Panel
mkdir -p "${HOME}/.local/share/icons/hicolor/scalable/apps"
[ -f "${SCRIPT_DIR}/config/icons/winnux-start.svg" ] && cp -f "${SCRIPT_DIR}/config/icons/winnux-start.svg" "${HOME}/.local/share/icons/hicolor/scalable/apps/winnux-start.svg"
[ -f "${SCRIPT_DIR}/config/icons/winnux-corner.svg" ] && cp -f "${SCRIPT_DIR}/config/icons/winnux-corner.svg" "${HOME}/.local/share/icons/hicolor/scalable/apps/winnux-corner.svg"
gtk-update-icon-cache -f -t "${HOME}/.local/share/icons/hicolor" 2>/dev/null || true
sed -i "s|value=\"winnux-start\"|value=\"${HOME}/.local/share/icons/hicolor/scalable/apps/winnux-start.svg\"|" "${HOME}/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml"
[ -f "${HOME}/.config/xfce4/panel/launcher-11/winnux-control.desktop" ] && sed -i "s|^Icon=winnux-corner$|Icon=${HOME}/.local/share/icons/hicolor/scalable/apps/winnux-corner.svg|" "${HOME}/.config/xfce4/panel/launcher-11/winnux-control.desktop"

if [ -f "${SCRIPT_DIR}/config/gtk-3.0/gtk.css" ]; then
    cp -f "${SCRIPT_DIR}/config/gtk-3.0/gtk.css" "${HOME}/.config/gtk-3.0/gtk.css"
fi

# Lanzadores e integración de doble clic Windows (.exe/.msi/.bat/.lnk) aislada a Winnux
APP_DIR="${HOME}/.local/share/applications"
mkdir -p "${APP_DIR}"
install -m 644 "${SCRIPT_DIR}/config/applications/winnux-programas.desktop" "${APP_DIR}/winnux-programas.desktop"

cat > "${APP_DIR}/winnux-settings.desktop" <<EOF
[Desktop Entry]
Name=Configuración Winnux
Comment=Configuración completa del sistema Winnux
Exec=winnux-settings
Icon=preferences-system
Terminal=false
Type=Application
Categories=Settings;System;
OnlyShowIn=Winnux;XFCE;
EOF

rm -f "${APP_DIR}/luma-vessel-exe.desktop" "${APP_DIR}/luma-winnux-exe.desktop" 2>/dev/null || true
cat > "${APP_DIR}/winnux-winnux-exe.desktop" <<EOF
[Desktop Entry]
Name=Ejecutar con Winnux (Windows)
Comment=Abre programas y juegos de Windows (.exe, .msi) con Winnux
Exec=winnux-win-run -- %f
Icon=wine
Terminal=false
Type=Application
MimeType=application/x-ms-dos-executable;application/x-msdownload;application/x-dosexec;application/vnd.microsoft.portable-executable;application/x-msi;application/x-ms-shortcut;application/x-bat;application/x-msdos-program;
NoDisplay=false
OnlyShowIn=XFCE;
EOF

mkdir -p "${XDG_CONFIG_HOME:-${HOME}/.config}"
cat > "${XDG_CONFIG_HOME:-${HOME}/.config}/winnux-mimeapps.list" <<EOF
[Default Applications]
application/x-ms-dos-executable=winnux-winnux-exe.desktop;
application/x-msdownload=winnux-winnux-exe.desktop;
application/x-dosexec=winnux-winnux-exe.desktop;
application/vnd.microsoft.portable-executable=winnux-winnux-exe.desktop;
application/x-msi=winnux-winnux-exe.desktop;
application/x-ms-shortcut=winnux-winnux-exe.desktop;
application/x-bat=winnux-winnux-exe.desktop;
application/x-msdos-program=winnux-winnux-exe.desktop;
EOF
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "${APP_DIR}" 2>/dev/null || true

echo "[4/5] Instalando comandos y sesión Winnux (XFCE 4)..."

publish_executable() {
    local source="$1" destination="$2" staging
    shift 2
    staging=$("$@" mktemp "$(dirname "$destination")/.winnux-new.XXXXXXXX") || return 1
    if ! "$@" install -m 755 -- "$source" "$staging" ||
       ! "$@" mv -fT -- "$staging" "$destination"; then
        "$@" rm -f -- "$staging"
        return 1
    fi
}

sudo mkdir -p /usr/local/bin /usr/share/xsessions
for command_file in "${SCRIPT_DIR}/bin"/winnux-*; do
    [ -f "$command_file" ] || continue
    publish_executable "$command_file" "${BIN_DEST}/${command_file##*/}"
    publish_executable "$command_file" "/usr/local/bin/${command_file##*/}" sudo
done
publish_executable "${SCRIPT_DIR}/tools/winnux-frametimes.py" "${BIN_DEST}/winnux-frametimes"
publish_executable "${SCRIPT_DIR}/tools/winnux-frametimes.py" /usr/local/bin/winnux-frametimes sudo
publish_executable "${SCRIPT_DIR}/session/winnux-session" /usr/local/bin/winnux-session sudo
sudo cp -f "${SCRIPT_DIR}/session/winnux.desktop" /usr/share/xsessions/winnux.desktop

# No modificar SDDM ni GRUB para evitar pantallas negras al reiniciar
if [ -f /etc/sddm.conf.d/99-lumade.conf ] && grep -q "Luma-Login" /etc/sddm.conf.d/99-lumade.conf 2>/dev/null; then
    sudo rm -f /etc/sddm.conf.d/99-lumade.conf 2>/dev/null || true
fi

echo "[5/5] ¡Winnux (XFCE 4 Optimizado) instalado correctamente!"
echo "Cierra sesión y elige 'Winnux' en tu pantalla de inicio de sesión."
