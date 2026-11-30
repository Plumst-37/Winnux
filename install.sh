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
    SRC_DIR="${HOME}/.local/share/winnux-src"
    echo -e "\033[1;35m╔══════════════════════════════════════════════════════════╗\033[0m"
    echo -e "\033[1;35m║\033[0m    \033[1;37m✨ Winnux — Escritorio XFCE 4 + Apps Windows ✨\033[0m      \033[1;35m║\033[0m"
    echo -e "\033[1;35m╚══════════════════════════════════════════════════════════╝\033[0m"
    echo "[+] Descargando Winnux en ${SRC_DIR}..."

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

detect_distro() {
    if [ -r /etc/os-release ]; then
        # shellcheck disable=SC1091
        . /etc/os-release
        echo "${ID:-unknown} ${ID_LIKE:-}"
    else
        echo "unknown"
    fi
}

install_winnux_packages() {
    local distro_info
    distro_info="$(detect_distro)"

    if echo "$distro_info" | grep -qiE 'debian|ubuntu|mint|pop' || command -v apt-get >/dev/null 2>&1; then
        echo "[1/5] Detectado sistema Debian/Ubuntu (${distro_info%% *}) via apt-get..."
        local core_pkgs=(
            xfce4-session xfwm4 xfce4-panel xfce4-settings xfdesktop4
            xfce4-whiskermenu-plugin xfce4-genmon-plugin xfce4-pulseaudio-plugin
            xfce4-notifyd xfce4-screenshooter xfce4-taskmanager xfce4-terminal
            thunar thunar-archive-plugin mousepad ristretto galculator
            papirus-icon-theme network-manager-gnome pavucontrol blueman
            python3-gi python3-cairo gir1.2-gtk-3.0 python3-tk wmctrl x11-xserver-utils xinput
        )
        local opt_pkgs=(
            fonts-inter fonts-dejavu fonts-font-awesome icoutils gamemode switcheroo-control
            wine winetricks dxvk libfaudio0 vulkan-tools mesa-vulkan-drivers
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
                    opt_pkgs+=(wine32:i386 libvulkan1:i386 mesa-vulkan-drivers:i386)
                fi
                ;;
            i386) opt_pkgs+=(wine32) ;;
        esac
        sudo apt-get update -qq || true
        local missing=()
        for pkg in "${core_pkgs[@]}"; do
            dpkg -s "$pkg" >/dev/null 2>&1 || missing+=("$pkg")
        done
        if [ ${#missing[@]} -gt 0 ]; then
            echo "Instalando XFCE 4 y herramientas base..."
            sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "${missing[@]}"
        fi
        for pkg in "${opt_pkgs[@]}"; do
            if ! dpkg -s "$pkg" >/dev/null 2>&1 && ! sudo DEBIAN_FRONTEND=noninteractive apt-get install -y "$pkg" >/dev/null 2>&1; then
                case "$pkg" in
                    wine|wine64|wine32*|libvulkan1:i386|mesa-vulkan-drivers:i386)
                        echo "[!] No se pudo instalar $pkg. La compatibilidad de Windows puede quedar limitada."
                        ;;
                esac
            fi
        done

    elif echo "$distro_info" | grep -qiE 'arch|manjaro|endeavouros' || command -v pacman >/dev/null 2>&1; then
        echo "[1/5] Detectado sistema Arch Linux (${distro_info%% *}) via pacman..."
        local core_pkgs=(
            xfce4 xfce4-whiskermenu-plugin xfce4-genmon-plugin xfce4-pulseaudio-plugin
            xfce4-notifyd xfce4-screenshooter xfce4-taskmanager xfce4-terminal
            thunar thunar-archive-plugin mousepad ristretto galculator
            papirus-icon-theme network-manager-applet pavucontrol blueman
            python-gobject python-cairo gtk3 tk wmctrl xorg-xsetroot xorg-xset xorg-xinput
        )
        local opt_pkgs=(
            inter-font ttf-dejavu ttf-font-awesome icoutils gamemode switcheroo-control lib32-gamemode
            wine winetricks faudio lib32-faudio vulkan-icd-loader lib32-vulkan-icd-loader
        )
        sudo pacman -Sy --noconfirm --needed "${core_pkgs[@]}"
        for pkg in "${opt_pkgs[@]}"; do
            sudo pacman -S --noconfirm --needed "$pkg" >/dev/null 2>&1 || true
        done

    elif echo "$distro_info" | grep -qiE 'fedora|nobara|rhel' || command -v dnf >/dev/null 2>&1; then
        echo "[1/5] Detectado sistema Fedora (${distro_info%% *}) via dnf..."
        local core_pkgs=(
            xfce4-session xfwm4 xfce4-panel xfce4-settings xfdesktop thunar
            xfce4-whiskermenu-plugin xfce4-genmon-plugin xfce4-pulseaudio-plugin
            xfce4-notifyd xfce4-screenshooter xfce4-taskmanager xfce4-terminal
            mousepad ristretto galculator papirus-icon-theme NetworkManager-applet
            pavucontrol blueman python3-gobject python3-cairo gtk3 python3-tkinter wmctrl xset xinput
        )
        local opt_pkgs=(
            rsms-inter-fonts dejavu-sans-fonts fontawesome-fonts icoutils gamemode switcheroo-control
            wine winetricks vulkan-loader vulkan-tools
        )
        sudo dnf install -y "${core_pkgs[@]}"
        for pkg in "${opt_pkgs[@]}"; do
            sudo dnf install -y "$pkg" >/dev/null 2>&1 || true
        done

    elif command -v zypper >/dev/null 2>&1; then
        echo "[1/5] Detectado sistema openSUSE (${distro_info%% *}) via zypper..."
        local core_pkgs=(
            patterns-xfce-xfce xfce4-whiskermenu-plugin xfce4-genmon-plugin
            xfce4-pulseaudio-plugin xfce4-notifyd xfce4-screenshooter xfce4-taskmanager
            xfce4-terminal thunar mousepad ristretto galculator papirus-icon-theme
            NetworkManager-applet pavucontrol blueman python3-gobject python3-cairo
            gtk3 python3-tk wmctrl xset xinput
        )
        local opt_pkgs=(
            inter-fonts dejavu-fonts fontawesome-fonts icoutils gamemode switcheroo-control wine winetricks vulkan-tools
        )
        sudo zypper --non-interactive install --no-recommends "${core_pkgs[@]}" || true
        for pkg in "${opt_pkgs[@]}"; do
            sudo zypper --non-interactive install --no-recommends "$pkg" >/dev/null 2>&1 || true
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
mkdir -p "${CONFIG_DEST}" "${BIN_DEST}" "${HOME}/.config/xfce4/xfconf/xfce-perchannel-xml" "${HOME}/.config/xfce4/panel" "${HOME}/.config/Thunar" "${HOME}/.config/gtk-3.0"
cp -rf "${SCRIPT_DIR}/wallpapers" "${CONFIG_DEST}/"

# Respaldar configuración XFCE previa si existía
if [ -d "${HOME}/.config/xfce4/xfconf/xfce-perchannel-xml" ] && [ ! -f "${HOME}/.config/xfce4/.winnux_configured" ]; then
    cp -a "${HOME}/.config/xfce4" "${HOME}/.config/xfce4-backup-$(date +%F_%H%M%S)" 2>/dev/null || true
fi
cp -f "${SCRIPT_DIR}/config/xfce4/xfconf/xfce-perchannel-xml/"*.xml "${HOME}/.config/xfce4/xfconf/xfce-perchannel-xml/"
[ -d "${SCRIPT_DIR}/config/xfce4/panel" ] && cp -rf "${SCRIPT_DIR}/config/xfce4/panel/"* "${HOME}/.config/xfce4/panel/" 2>/dev/null || true
touch "${HOME}/.config/xfce4/.winnux_configured"

[ -f "${SCRIPT_DIR}/config/Thunar/uca.xml" ] && cp -f "${SCRIPT_DIR}/config/Thunar/uca.xml" "${HOME}/.config/Thunar/uca.xml"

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
Exec=${BIN_DEST}/winnux-win-run %f
Icon=wine
Terminal=false
Type=Application
MimeType=application/x-ms-dos-executable;application/x-msdownload;application/x-dosexec;application/vnd.microsoft.portable-executable;application/x-msi;application/x-ms-shortcut;application/x-bat;application/x-msdos-program;
NoDisplay=false
OnlyShowIn=Winnux;XFCE;
EOF

mkdir -p "${HOME}/.config"
cat > "${HOME}/.config/Winnux-mimeapps.list" <<EOF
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
find "${SCRIPT_DIR}/bin" -maxdepth 1 -type f -exec cp -f {} "${BIN_DEST}/" \;
chmod +x "${BIN_DEST}/winnux-"*

sudo mkdir -p /usr/local/bin /usr/share/xsessions
sudo cp -f "${SCRIPT_DIR}/session/winnux-session" /usr/local/bin/winnux-session
sudo chmod +x /usr/local/bin/winnux-session
sudo find "${SCRIPT_DIR}/bin" -maxdepth 1 -type f -exec cp -f {} /usr/local/bin/ \;
sudo chmod +x /usr/local/bin/winnux-*
sudo cp -f "${SCRIPT_DIR}/session/winnux.desktop" /usr/share/xsessions/winnux.desktop

# No modificar SDDM ni GRUB para evitar pantallas negras al reiniciar
if [ -f /etc/sddm.conf.d/99-lumade.conf ] && grep -q "Luma-Login" /etc/sddm.conf.d/99-lumade.conf 2>/dev/null; then
    sudo rm -f /etc/sddm.conf.d/99-lumade.conf 2>/dev/null || true
fi

echo "[5/5] ¡Winnux (XFCE 4 Optimizado) instalado correctamente!"
echo "Cierra sesión y elige 'Winnux' en tu pantalla de inicio de sesión."
