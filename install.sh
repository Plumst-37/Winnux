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
            cpupower vkbasalt
            # Performance extras
            libvulkan1 mesa-vulkan-drivers libgl1-mesa-dri
            amdgpu-pro-icd  # AMD proprietary Vulkan ICD (optional)
            intel-icd       # Intel Vulkan ICD
            # Kernel tuning
            linux-tools-common linux-tools-$(uname -r)  # cpupower, turbostat
            # Monitoring
            radeontop nvtop intel-gpu-tools
            # Audio low latency
            pipewire-audio pipewire-pulse wireplumber libpipewire-0.3-modules libspa-0.2-modules
            # Compression for shader cache
            zstd lz4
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
            cpupower vkbasalt
            # Performance extras
            lib32-vulkan-icd-loader
            vulkan-radeon vulkan-intel
            amdvlk  # AMD proprietary Vulkan driver
            # Kernel tuning
            linux-tools  # cpupower, turbostat
            # Monitoring
            radeontop nvtop intel-gpu-tools
            # Audio low latency
            pipewire pipewire-pulse wireplumber libpipewire spa-plugins
            # Compression
            zstd lz4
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
            cpupower vkbasalt
            # Performance extras
            vulkan-loader.i686 mesa-dri-drivers.i686 mesa-vulkan-drivers.i686
            vulkan-tools vulkan-headers
            amdvlk intel-media-driver
            # Kernel tuning
            kernel-tools  # cpupower, turbostat
            # Monitoring
            radeontop nvtop intel-gpu-tools
            # Audio low latency
            pipewire pipewire-pulseaudio wireplumber
            # Compression
            zstd lz4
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
            cpupower vkbasalt
            # Performance extras
            libvulkan1-32bit
            Mesa-dri-32bit Mesa-dri-nouveau-32bit libvulkan_intel-32bit libvulkan_radeon-32bit libvulkan_nouveau-32bit
            vulkan-headers vulkan-loader
            amdvlk intel-media-driver
            # Kernel tuning
            kernel-tools  # cpupower, turbostat
            # Monitoring
            radeontop nvtop intel-gpu-tools
            # Audio low latency
            pipewire pipewire-pulseaudio wireplumber
            # Compression
            zstd lz4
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
mkdir -p "${CONFIG_DEST}" "${BIN_DEST}" "${HOME}/.config/xfce4/xfconf/xfce-perchannel-xml" "${HOME}/.config/xfce4/panel" "${HOME}/.config/Thunar" "${HOME}/.config/gtk-3.0" "${HOME}/.themes" "${CONFIG_DEST}/sysctl"
cp -rf "${SCRIPT_DIR}/wallpapers" "${CONFIG_DEST}/"
[ -f "${SCRIPT_DIR}/config/winnux-profiles.json" ] && cp -f "${SCRIPT_DIR}/config/winnux-profiles.json" "${CONFIG_DEST}/winnux-profiles.json"
[ -f "${SCRIPT_DIR}/config/sysctl/99-winnux-gaming.conf" ] && cp -f "${SCRIPT_DIR}/config/sysctl/99-winnux-gaming.conf" "${CONFIG_DEST}/sysctl/99-winnux-gaming.conf"

# Udev rules para gaming (render nodes, mandos, etc.)
if [ -f "${SCRIPT_DIR}/config/udev/99-winnux-gaming.rules" ]; then
    sudo cp -f "${SCRIPT_DIR}/config/udev/99-winnux-gaming.rules" /etc/udev/rules.d/99-winnux-gaming.rules
    sudo udevadm control --reload-rules && sudo udevadm trigger
fi

# Entorno WhiteSur + Plank inferior + panel superior nativo y limpieza de autostart heredado
rm -rf "${CONFIG_DEST}/polybar" "${BIN_DEST}/winnux-bar-watch" "${HOME}/.local/share/plank/themes/Winnux-Glass" "${HOME}/.themes/Winnux-Dark" "${HOME}/.themes/Winnux-Light"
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
Name=Winnux WhiteSur Desktop & Dock
Exec=sh -c 'sleep 1.5; command -v plank >/dev/null 2>&1 && { pkill -x plank 2>/dev/null || true; plank >/dev/null 2>&1 & }; command -v xcape >/dev/null 2>&1 && { pkill -x xcape 2>/dev/null || true; xcape -t 500 -e "Super_L=F12" >/dev/null 2>&1 & }; command -v winnux-launchpad >/dev/null 2>&1 && { winnux-launchpad --daemon >/dev/null 2>&1 & }; command -v winnux-control >/dev/null 2>&1 && { winnux-control --daemon >/dev/null 2>&1 & }; command -v winnux-displays-watch >/dev/null 2>&1 && { winnux-displays-watch >/dev/null 2>&1 & }'
OnlyShowIn=Winnux;XFCE;
X-XFCE-Autostart-Override=true
EOF

# WhiteSur-gtk-theme, WhiteSur-icon-theme y WhiteSur-wallpapers
if [ ! -d "${HOME}/.themes/WhiteSur-Dark" ] && command -v git >/dev/null 2>&1 && command -v sassc >/dev/null 2>&1; then
    ws_tmp="$(mktemp -d)"
    if git clone --depth 1 https://github.com/vinceliuice/WhiteSur-gtk-theme.git "${ws_tmp}/ws" >/dev/null 2>&1; then
        "${ws_tmp}/ws/install.sh" -c dark -c light -l >/dev/null 2>&1 || true
        "${ws_tmp}/ws/tweaks.sh" -F -c dark -c light >/dev/null 2>&1 || true
    fi
    rm -rf "$ws_tmp"
fi
if [ -d "${HOME}/.themes/WhiteSur-Dark/plank" ]; then
    mkdir -p "${HOME}/.local/share/plank/themes"
    cp -rf "${HOME}/.themes/WhiteSur-Dark/plank" "${HOME}/.local/share/plank/themes/WhiteSur-Dark"
    [ -d "${HOME}/.themes/WhiteSur-Light/plank" ] && cp -rf "${HOME}/.themes/WhiteSur-Light/plank" "${HOME}/.local/share/plank/themes/WhiteSur-Light"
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

# ──────────────────────────────────────────────────────────────────────────────
# OPTIMIZACIÓN SISTEMA OPERATIVO — Ligereza y fluidez
# ──────────────────────────────────────────────────────────────────────────────

# Desactivar servicios systemd innecesarios para ahorrar RAM/CPU
echo "[+] Optimizando servicios systemd..."
SERVICES_TO_DISABLE=(
    "bluetooth.service"           # Bluetooth (se activa bajo demanda via dbus)
    "cups.service"                # Impresión (la mayoría no usa impresora)
    "cups-browsed.service"
    "avahi-daemon.service"        # mDNS/DNS-SD (local network discovery)
    "avahi-daemon.socket"
    "ModemManager.service"        # Modems 3G/4G (poco común en desktop)
    "accounts-daemon.service"     # User accounts (systemd-logind lo maneja)
    "packagekit.service"          # Software updates (manual via apt/dnf/pacman)
    "upower.service"              # Power management (xfce4-power-manager lo hace)
    "colord.service"              # Color management (solo para impresión profesional)
    "fwupd.service"               # Firmware updates (manual)
    "boltd.service"               # Thunderbolt (solo si hay hardware)
    "gdm.service"                 # GDM (usamos SDDM/lightdm o startx)
    "plymouth-quit-wait.service"  # Boot splash wait
    "systemd-timesyncd.service"   # NTP (usar chrony o ntpdate manual)
    "man-db.timer"                # Man page index (manual)
    "apt-daily.timer"             # Auto updates (manual)
    "apt-daily-upgrade.timer"
    "logrotate.timer"
    "fstrim.timer"                # SSD trim (systemd lo hace en boot)
    "motd-news.timer"             # Ubuntu motd spam
)
for svc in "${SERVICES_TO_DISABLE[@]}"; do
    systemctl is-enabled "$svc" >/dev/null 2>&1 && sudo systemctl disable "$svc" 2>/dev/null || true
    systemctl is-active "$svc" >/dev/null 2>&1 && sudo systemctl stop "$svc" 2>/dev/null || true
done

# Mask servicios que no deben iniciar nunca
SERVICES_TO_MASK=(
    "systemd-resolved.service"    # Usamos systemd-networkd o NetworkManager
    "systemd-networkd-wait-online.service"
)
for svc in "${SERVICES_TO_MASK[@]}"; do
    sudo systemctl mask "$svc" 2>/dev/null || true
done

# Habilitar servicios útiles
SERVICES_TO_ENABLE=(
    "fstrim.service"              # SSD TRIM semanal
    "systemd-oomd.service"        # Out-of-memory killer (kernel 5.13+)
    "zram-generator.service"      # ZRAM swap comprimido (si está instalado)
    "earlyoom.service"            # OOM killer userspace (fallback)
)
for svc in "${SERVICES_TO_ENABLE[@]}"; do
    if systemctl list-unit-files | grep -q "^$svc"; then
        sudo systemctl enable "$svc" 2>/dev/null || true
    fi
done

# ──────────────────────────────────────────────────────────────────────────────
# ZRAM / SWAP COMPRIMIDO — RAM efectiva multiplicada
# ──────────────────────────────────────────────────────────────────────────────
if command -v zramctl >/dev/null 2>&1 || [ -f /etc/systemd/zram-generator.conf ]; then
    echo "[+] Configurando ZRAM (swap comprimido en RAM)..."
    sudo mkdir -p /etc/systemd
    cat | sudo tee /etc/systemd/zram-generator.conf >/dev/null <<'ZRAMEOF'
[zram0]
zram-size = min(ram / 2, 4096)    # Máximo 4GB o mitad de RAM
compression-algorithm = zstd      # Mejor ratio que lz4
swap-priority = 100               # Prioridad alta para usar ZRAM primero
fs-type = swap
ZRAMEOF
    sudo systemctl daemon-reload
    sudo systemctl start systemd-zram-setup@zram0.service 2>/dev/null || true
fi

# ──────────────────────────────────────────────────────────────────────────────
# JOURNALD — Limitar logs para ahorrar disco y I/O
# ──────────────────────────────────────────────────────────────────────────────
echo "[+] Configurando journald (logs limitados)..."
sudo mkdir -p /etc/systemd/journald.conf.d
cat | sudo tee /etc/systemd/journald.conf.d/99-winnux.conf >/dev/null <<'JOURNALEOF'
[Journal]
SystemMaxUse=200M
SystemMaxFileSize=50M
RuntimeMaxUse=100M
RuntimeMaxFileSize=25M
MaxRetentionSec=2week
MaxFileSec=1week
ForwardToSyslog=no
ForwardToKMsg=no
ForwardToConsole=no
ForwardToWall=no
Compress=yes
SyncIntervalSec=30
RateLimitIntervalSec=30s
RateLimitBurst=10000
JOURNALEOF
sudo systemctl restart systemd-journald 2>/dev/null || true

# ──────────────────────────────────────────────────────────────────────────────
# I/O SCHEDULER — NVMe=none, SSD=mq-deadline, HDD=bfq
# ──────────────────────────────────────────────────────────────────────────────
echo "[+] Configurando I/O schedulers..."
cat | sudo tee /etc/udev/rules.d/60-winnux-io-scheduler.rules >/dev/null <<'IOEOF'
# NVMe - none (no scheduler, kernel handles directly)
ACTION=="add|change", KERNEL=="nvme[0-9]*", ATTR{queue/scheduler}="none"
# SSD SATA - mq-deadline (low latency)
ACTION=="add|change", KERNEL=="sd[a-z]", ATTR{queue/rotational}=="0", ATTR{queue/scheduler}="mq-deadline"
# HDD - bfq (fair queuing for desktop responsiveness)
ACTION=="add|change", KERNEL=="sd[a-z]", ATTR{queue/rotational}=="1", ATTR{queue/scheduler}="bfq"
# eMMC/SD - mq-deadline
ACTION=="add|change", KERNEL=="mmcblk[0-9]*", ATTR{queue/scheduler}="mq-deadline"
IOEOF
sudo udevadm control --reload-rules && sudo udevadm trigger 2>/dev/null || true

# ──────────────────────────────────────────────────────────────────────────────
# CPU GOVERNOR DEFAULT — schedutil (kernel 5.18+) / ondemand
# ──────────────────────────────────────────────────────────────────────────────
echo "[+] Configurando CPU governor por defecto..."
cat | sudo tee /etc/systemd/system/winnux-cpu-governor.service >/dev/null <<'CPUEOF'
[Unit]
Description=Winnux CPU Governor Optimization
After=multi-user.target
DefaultDependencies=no

[Service]
Type=oneshot
ExecStart=/bin/bash -c 'for cpu in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do [ -f "$cpu" ] && echo "schedutil" > "$cpu" 2>/dev/null || echo "ondemand" > "$cpu" 2>/dev/null || true; done'
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
CPUEOF
sudo systemctl daemon-reload
sudo systemctl enable winnux-cpu-governor.service 2>/dev/null || true
sudo systemctl start winnux-cpu-governor.service 2>/dev/null || true

# ──────────────────────────────────────────────────────────────────────────────
# XFCE AUTOSTART — Desactivar servicios pesados innecesarios
# ──────────────────────────────────────────────────────────────────────────────
echo "[+] Optimizando autostart XFCE..."
mkdir -p "${HOME}/.config/autostart"

# Desactivar: xfce4-power-manager (usar systemd/logind), xfce4-volumed-pulse (pipewire),
# gnome-keyring (usar kwallet/polkit), polkit-gnome (usar systemd), update-notifier
DISABLE_AUTOSTART=(
    "xfce4-power-manager"
    "xfce4-volumed-pulse"
    "gnome-keyring-daemon"
    "polkit-gnome-authentication-agent-1"
    "update-notifier"
    "nm-applet"           # Ya lo ocultamos arriba
    "blueman-applet"      # Ya lo ocultamos arriba
    "pulseaudio"          # Usamos pipewire
    "pulseaudio-desktop"
    "at-spi-dbus-bus"     # Accesibilidad (solo si se necesita)
    "orca"                # Screen reader
    "vino-server"         # VNC server
)
for app in "${DISABLE_AUTOSTART[@]}"; do
    cat > "${HOME}/.config/autostart/${app}.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=${app}
Hidden=true
EOF
done

# ──────────────────────────────────────────────────────────────────────────────
# PRELOAD / PRELINK — Carga anticipada de librerías comunes
# ──────────────────────────────────────────────────────────────────────────────
if command -v preload >/dev/null 2>&1; then
    echo "[+] Configurando preload (carga anticipada)..."
    sudo systemctl enable preload 2>/dev/null || true
    sudo systemctl start preload 2>/dev/null || true
fi

# ──────────────────────────────────────────────────────────────────────────────
# FONT CACHE — Regenerar cache de fuentes optimizado
# ──────────────────────────────────────────────────────────────────────────────
echo "[+] Optimizando cache de fuentes..."
fc-cache -fr >/dev/null 2>&1 || true

# ──────────────────────────────────────────────────────────────────────────────
# GTK MODULES — Desactivar módulos innecesarios
# ──────────────────────────────────────────────────────────────────────────────
mkdir -p "${HOME}/.config/gtk-3.0"
if [ ! -f "${HOME}/.config/gtk-3.0/settings.ini" ]; then
    cat > "${HOME}/.config/gtk-3.0/settings.ini" <<'GTKEOF'
[Settings]
gtk-application-prefer-dark-theme=true
gtk-theme-name=WhiteSur-Dark
gtk-icon-theme-name=WhiteSur-dark
gtk-font-name=Inter 10
gtk-cursor-theme-name=WhiteSur-cursors
gtk-cursor-theme-size=24
gtk-toolbar-style=GTK_TOOLBAR_ICONS
gtk-toolbar-icon-size=GTK_ICON_SIZE_SMALL_TOOLBAR
gtk-button-images=0
gtk-menu-images=0
gtk-enable-event-sounds=0
gtk-enable-input-feedback-sounds=0
gtk-enable-animations=0
gtk-xft-antialias=1
gtk-xft-hinting=1
gtk-xft-hintstyle=hintslight
gtk-xft-rgba=rgb
# Módulos GTK a cargar (vacío = ninguno)
gtk-modules=
GTKEOF
fi

# ──────────────────────────────────────────────────────────────────────────────
# SWAPPINESS RUNTIME — Aplicar ahora sin reiniciar
# ──────────────────────────────────────────────────────────────────────────────
echo 1 | sudo tee /proc/sys/vm/swappiness >/dev/null 2>&1 || true
echo 200 | sudo tee /proc/sys/vm/watermark_scale_factor >/dev/null 2>&1 || true
echo 25 | sudo tee /proc/sys/vm/vfs_cache_pressure >/dev/null 2>&1 || true

# vkBasalt config para CAS Sharpening (mejora nitidez en Vulkan/DXVK)
mkdir -p "${HOME}/.config/vkBasalt"
if [ ! -f "${HOME}/.config/vkBasalt/vkBasalt.conf" ]; then
    cat > "${HOME}/.config/vkBasalt/vkBasalt.conf" <<'VKBA'
# vkBasalt configuration for Winnux
# CAS (Contrast Adaptive Sharpening) - mejora nitidez sin costo de rendimiento
enable = true
cas = true
casSharpness = 0.4
# FSR (FidelityFX Super Resolution) - upscaling espacial
fsr = false
fsrSharpness = 0.0
# Configuración por defecto para DXVK/VKD3D
# Para activar FSR global: export ENABLE_VKBASALT=1 VKD3D_CONFIG=fsr
VKBA
fi

# ──────────────────────────────────────────────────────────────────────────────
# Steam + Proton integración completa (100% compatibilidad biblioteca Steam)
# ──────────────────────────────────────────────────────────────────────────────
# Steam runtime y Proton config
mkdir -p "${HOME}/.steam/steam/compatibilitytools.d"
mkdir -p "${HOME}/.local/share/Steam/compatibilitytools.d"

# Proton-GE (latest) auto-instalado si no hay Proton oficial
if command -v curl >/dev/null 2>&1 && [ ! -d "${HOME}/.steam/steam/compatibilitytools.d/GE-Proton"* ]; then
    GE_PROTON_URL=$(curl -s https://api.github.com/repos/GloriousEggroll/proton-ge-custom/releases/latest | grep "browser_download_url.*tar.gz" | cut -d '"' -f 4 | head -1)
    if [ -n "$GE_PROTON_URL" ]; then
        echo "[+] Descargando Proton-GE para compatibilidad Steam total..."
        curl -L "$GE_PROTON_URL" | tar -xz -C "${HOME}/.steam/steam/compatibilitytools.d/" 2>/dev/null || true
    fi
fi

# ──────────────────────────────────────────────────────────────────────────────
# Protontricks + Proton-GE auto-update script (mejor que competencia)
# ──────────────────────────────────────────────────────────────────────────────
cat > "${HOME}/.local/bin/winnux-proton-update" <<'PROTONUPDATE'
#!/usr/bin/env bash
# winnux-proton-update - Actualiza Proton-GE y gestiona prefixes de Steam
set -euo pipefail
COMPAT_DIR="${HOME}/.steam/steam/compatibilitytools.d"
mkdir -p "$COMPAT_DIR"

echo "[Winnux] Buscando Proton-GE más reciente..."
GE_PROTON_URL=$(curl -s https://api.github.com/repos/GloriousEggroll/proton-ge-custom/releases/latest | grep "browser_download_url.*tar.gz" | cut -d '"' -f 4 | head -1)
if [ -z "$GE_PROTON_URL" ]; then
    echo "[!] No se pudo obtener URL de Proton-GE"
    exit 1
fi

LATEST_VERSION=$(basename "$GE_PROTON_URL" .tar.gz)
if [ -d "$COMPAT_DIR/$LATEST_VERSION" ]; then
    echo "[✓] Ya tienes la última versión: $LATEST_VERSION"
else
    echo "[+] Descargando $LATEST_VERSION..."
    curl -L "$GE_PROTON_URL" | tar -xz -C "$COMPAT_DIR/" 2>/dev/null
    echo "[✓] Proton-GE actualizado a $LATEST_VERSION"
fi

# Limpiar versiones antiguas (mantener últimas 3)
ls -1t "$COMPAT_DIR"/GE-Proton* 2>/dev/null | tail -n +4 | xargs -r rm -rf

# Mostrar versiones disponibles
echo ""
echo "Versiones Proton disponibles:"
ls -1 "$COMPAT_DIR" 2>/dev/null | grep -E "^(GE-Proton|Proton-)" | sort -V
PROTONUPDATE
chmod +x "${HOME}/.local/bin/winnux-proton-update"

# Steam desktop entry fix para Wayland/X11 híbrido + launch options optimizadas
mkdir -p "${HOME}/.local/share/applications"
cat > "${HOME}/.local/share/applications/steam-winnux.desktop" <<'EOF'
[Desktop Entry]
Name=Steam (Winnux)
Comment=Juegos de Windows via Steam + Proton-GE
Exec=env STEAM_COMPAT_DATA_PATH="${HOME}/.steam/steam/steamapps/compatdata" STEAM_COMPAT_CLIENT_INSTALL_PATH="${HOME}/.steam/steam" GDK_BACKEND=x11 steam %U
Icon=steam
Terminal=false
Type=Application
Categories=Game;
StartupWMClass=steam
MimeType=x-scheme-handler/steam;
Actions=UpdateProton;ProtonTricks;

[Desktop Action UpdateProton]
Name=Actualizar Proton-GE
Exec=winnux-proton-update
Terminal=true

[Desktop Action ProtonTricks]
Name=Configurar Prefijos (Protontricks)
Exec=xfce4-terminal -e protontricks
Terminal=false
EOF

# Steam launch options globales optimizados (via winnux-settings)
mkdir -p "${HOME}/.config/winnux"
if [ ! -f "${HOME}/.config/winnux/steam-launch-options.conf" ]; then
    cat > "${HOME}/.config/winnux/steam-launch-options.conf" <<'EOF'
# Opciones de lanzamiento Steam optimizadas por Winnux
# Añade a Propiedades > Opciones de lanzamiento de cada juego:
#   %command% se reemplaza por el ejecutable del juego

# DXVK/VKD3D optimizado
DXVK_ASYNC=1 VKD3D_CONFIG=dxr11,multi_queue

# FSR/CAS global
WINE_FULLSCREEN_FSR=1 WINE_FULLSCREEN_FSR_STRENGTH=0

# Latencia mínima
DXVK_LATENCY=1 __GL_SYNC_TO_VBLANK=0 __GL_THREADED_OPTIMIZATIONS=1

# GameMode
gamemoderun

# Ejemplo completo:
# DXVK_ASYNC=1 VKD3D_CONFIG=dxr11,multi_queue WINE_FULLSCREEN_FSR=1 WINE_FULLSCREEN_FSR_STRENGTH=0 DXVK_LATENCY=1 __GL_SYNC_TO_VBLANK=0 __GL_THREADED_OPTIMIZATIONS=1 gamemoderun %command%
EOF
fi

# ──────────────────────────────────────────────────────────────────────────────
# Documentos locales con programas Windows (100% - .docx, .pdf, .xlsx, etc.)
# ──────────────────────────────────────────────────────────────────────────────
# winnux-doc-handler: abre documentos con la app Windows correcta instalada en Wine
cat > "${HOME}/.local/bin/winnux-doc-handler" <<'DOCHANDLER'
#!/usr/bin/env bash
# winnux-doc-handler - Abre documentos con programas Windows instalados en Wine
# Uso: winnux-doc-handler archivo.docx

set -euo pipefail
FILE="${1:-}"
[ -f "$FILE" ] || { echo "Uso: winnux-doc-handler <archivo>"; exit 1; }

EXT="${FILE##*.}"
EXT="${EXT,,}"

# ──────────────────────────────────────────────────────────────────────────────
# 1. Buscar en TODOS los prefijos Wine conocidos
# ──────────────────────────────────────────────────────────────────────────────
WINE_PREFIXES=(
    "${HOME}/.local/share/winnux/wineprefix"
    "${HOME}/.local/share/winnux/wineprefix-dxvk"
    "${HOME}/.wine"
    "${WINEPREFIX:-}"
)

# ──────────────────────────────────────────────────────────────────────────────
# 2. Mapeo extensión → candidatos de ejecutable (busca recursivamente en Program Files)
# ──────────────────────────────────────────────────────────────────────────────
get_app_candidates() {
    local ext="$1"
    case "$ext" in
        doc|docx|rtf|odt)
            echo "WINWORD.EXE WORDPAD.EXE"
            ;;
        xls|xlsx|csv|ods)
            echo "EXCEL.EXE"
            ;;
        ppt|pptx|odp)
            echo "POWERPNT.EXE"
            ;;
        pdf)
            echo "Acrobat.exe AcroRd32.exe PDFXCview.exe SumatraPDF.exe"
            ;;
        txt|md|log|ini|cfg|conf)
            echo "notepad++.exe NOTEPAD.EXE"
            ;;
        *)
            return 1
            ;;
    esac
}

# ──────────────────────────────────────────────────────────────────────────────
# 3. Buscar ejecutable en todos los prefijos (recursivo, case-insensitive)
# ──────────────────────────────────────────────────────────────────────────────
find_wine_app() {
    local candidates="$1"
    local prefix
    for prefix in "${WINE_PREFIXES[@]}"; do
        [ -d "${prefix}/drive_c" ] || continue
        # Buscar recursivamente en Program Files y Windows
        for exe in $candidates; do
            find "${prefix}/drive_c" -type f -iname "$exe" 2>/dev/null | head -1 | while read -r found; do
                echo "$found"
                return 0
            done
            [ -n "$found" ] && return 0
        done
    done
    return 1
}

# ──────────────────────────────────────────────────────────────────────────────
# 4. Consultar base de datos de apps registradas (winapps.db) por categoría
# ──────────────────────────────────────────────────────────────────────────────
find_registered_app() {
    local ext="$1"
    local db="${HOME}/.local/share/winnux/winapps.db"
    [ -f "$db" ] || return 1

    # Mapear extensión a palabras clave de búsqueda en nombre de app
    local keywords
    case "$ext" in
        doc|docx|rtf|odt) keywords="word\|writer\|office\|wordpad" ;;
        xls|xlsx|csv|ods) keywords="excel\|calc\|spreadsheet\|office" ;;
        ppt|pptx|odp)     keywords="powerpoint\|impress\|presentation\|office" ;;
        pdf)              keywords="acrobat\|reader\|pdf\|sumatra\|foxit\|tracker" ;;
        txt|md|log|ini|cfg|conf) keywords="notepad\+\+\|notepad\|editor" ;;
        *) return 1 ;;
    esac

    # Buscar en DB: nombre|ruta|...|categoria (campo 6)
    grep -iE "$keywords" "$db" 2>/dev/null | while IFS='|' read -r name path rest; do
        [ -f "$path" ] && { echo "$path"; return 0; }
    done
    return 1
}

# ──────────────────────────────────────────────────────────────────────────────
# ESTRATEGIA DE BÚSQUEDA (orden de prioridad):
#   1. App registrada en winapps.db que coincida con la extensión
#   2. Búsqueda recursiva en TODOS los prefijos Wine
#   3. Fallback: wine start /unix (usa asociaciones de archivo de Windows)
# ──────────────────────────────────────────────────────────────────────────────

CANDIDATES=$(get_app_candidates "$EXT") || CANDIDATES=""

# 1. Prioridad: app registrada conocida
APP_PATH=$(find_registered_app "$EXT")

# 2. Si no hay registrada, buscar en todos los prefijos
if [ -z "${APP_PATH:-}" ] && [ -n "$CANDIDATES" ]; then
    APP_PATH=$(find_wine_app "$CANDIDATES")
fi

# 3. Fallback final: wine start /unix (deja que Windows elija)
if [ -z "${APP_PATH:-}" ]; then
    exec wine start /unix "$FILE" 2>/dev/null
    exit $?
fi

FILE_WIN=$(winepath -w "$FILE" 2>/dev/null) || FILE_WIN="$FILE"
exec wine "$APP_PATH" "$FILE_WIN" 2>/dev/null
DOCHANDLER
chmod +x "${HOME}/.local/bin/winnux-doc-handler"

# Desktop entry para manejo de documentos
cat > "${HOME}/.local/share/applications/winnux-doc-handler.desktop" <<'EOF'
[Desktop Entry]
Name=Abrir con Winnux (Windows)
Comment=Abre documentos con programas Windows instalados
Exec=winnux-doc-handler %f
Icon=wine
Terminal=false
Type=Application
MimeType=application/msword;application/vnd.openxmlformats-officedocument.wordprocessingml.document;application/vnd.oasis.opendocument.text;application/rtf;application/vnd.ms-excel;application/vnd.openxmlformats-officedocument.spreadsheetml.sheet;application/vnd.oasis.opendocument.spreadsheet;text/csv;application/vnd.ms-powerpoint;application/vnd.openxmlformats-officedocument.presentationml.presentation;application/vnd.oasis.opendocument.presentation;application/pdf;text/plain;text/markdown;
NoDisplay=true
OnlyShowIn=XFCE;
EOF

# ──────────────────────────────────────────────────────────────────────────────
# Lanzadores e integración de doble clic Windows (.exe/.msi/.bat/.lnk) aislada a Winnux
# ──────────────────────────────────────────────────────────────────────────────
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

# Documentos → winnux-doc-handler (abre con app Windows instalada)
application/msword=winnux-doc-handler.desktop;
application/vnd.openxmlformats-officedocument.wordprocessingml.document=winnux-doc-handler.desktop;
application/vnd.oasis.opendocument.text=winnux-doc-handler.desktop;
application/rtf=winnux-doc-handler.desktop;
application/vnd.ms-excel=winnux-doc-handler.desktop;
application/vnd.openxmlformats-officedocument.spreadsheetml.sheet=winnux-doc-handler.desktop;
application/vnd.oasis.opendocument.spreadsheet=winnux-doc-handler.desktop;
text/csv=winnux-doc-handler.desktop;
application/vnd.ms-powerpoint=winnux-doc-handler.desktop;
application/vnd.openxmlformats-officedocument.presentationml.presentation=winnux-doc-handler.desktop;
application/vnd.oasis.opendocument.presentation=winnux-doc-handler.desktop;
application/pdf=winnux-doc-handler.desktop;
text/plain=winnux-doc-handler.desktop;
text/markdown=winnux-doc-handler.desktop;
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

# Guardar versión de Winnux instalada
WNX_VERSION="$(cd "${SCRIPT_DIR}" && git describe --tags --always 2>/dev/null || date +%Y.%m.%d)"
echo "${WNX_VERSION}" > "${CONFIG_DEST}/version"

echo "[5/5] ¡Winnux (XFCE 4 Optimizado) instalado correctamente!"
echo "Cierra sesión y elige 'Winnux' en tu pantalla de inicio de sesión."
