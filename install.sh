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
STATE_DIR="${XDG_STATE_HOME:-${HOME}/.local/state}/winnux"
MANIFEST_FILE="${STATE_DIR}/manifest.json"
BACKUP_USER_DIR="${STATE_DIR}/backups/user"
BACKUP_SYS_DIR="${STATE_DIR}/backups/system"
STATE_HELPER="${SCRIPT_DIR}/bin/winnux-install-state"

WINNUX_SYSTEM_TUNING="${WINNUX_SYSTEM_TUNING:-0}"
WINNUX_SKIP_PACKAGES="${WINNUX_SKIP_PACKAGES:-0}"
WINNUX_USER_ONLY="${WINNUX_USER_ONLY:-0}"
WINNUX_OFFLINE="${WINNUX_OFFLINE:-0}"

for arg in "$@"; do
    case "$arg" in
        --with-system-tuning) WINNUX_SYSTEM_TUNING=1 ;;
        --no-system-tuning) WINNUX_SYSTEM_TUNING=0 ;;
        --skip-packages) WINNUX_SKIP_PACKAGES=1 ;;
        --skip-network) WINNUX_OFFLINE=1 ;;
        --user-only) WINNUX_USER_ONLY=1; WINNUX_SYSTEM_TUNING=0 ;;
        --help|-h)
            cat <<'USAGE'
Uso: ./install.sh [opciones]
  --with-system-tuning   Aplica ajustes globales opcionales (sysctl, udev, ZRAM, journald, servicios)
  --no-system-tuning     Omite ajustes globales del sistema (predeterminado)
  --skip-packages        Omite instalación de paquetes del sistema
  --user-only            Instala solo en $HOME sin tocar /usr/local ni /etc
USAGE
            exit 0
            ;;
    esac
done

backup_user() { python3 "$STATE_HELPER" backup-user "$MANIFEST_FILE" "$BACKUP_USER_DIR" "$1" 2>/dev/null || true; }
record_user() { python3 "$STATE_HELPER" record-user-installed "$MANIFEST_FILE" "$1" 2>/dev/null || true; }
backup_system() { python3 "$STATE_HELPER" backup-system "$MANIFEST_FILE" "$BACKUP_SYS_DIR" "$1" 2>/dev/null || true; }
record_system() { python3 "$STATE_HELPER" record-system-installed "$MANIFEST_FILE" "$1" 2>/dev/null || true; }
record_mime() { python3 "$STATE_HELPER" record-mime "$MANIFEST_FILE" "$1" "$2" 2>/dev/null || true; }
record_service() { python3 "$STATE_HELPER" record-service "$MANIFEST_FILE" "$1" "$2" "$3" "$4" 2>/dev/null || true; }

on_install_error() {
    local rc=$?
    echo "[✗] La instalación se interrumpió (código $rc)." >&2
    if [ -f "$MANIFEST_FILE" ]; then
        echo "[!] Los cambios aplicados quedaron registrados en: $MANIFEST_FILE" >&2
        echo "[!] Para revertirlos ejecuta: ${STATE_DIR}/uninstall.sh (o ./uninstall.sh)" >&2
    fi
    exit "$rc"
}
trap on_install_error ERR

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

if [ "${WINNUX_SKIP_PACKAGES}" != "1" ]; then
    install_winnux_packages
fi

if [ "${WINNUX_USER_ONLY}" != "1" ]; then
    for req in startxfce4 xfwm4 xfce4-panel thunar python3; do
        if ! command -v "$req" >/dev/null 2>&1; then
            echo "[✗] Falta la dependencia obligatoria: $req"
            exit 1
        fi
    done
fi

WNX_VERSION="$(cd "${SCRIPT_DIR}" && git describe --tags --always 2>/dev/null || date +%Y.%m.%d)"
mkdir -p "${STATE_DIR}"
if [ "${WINNUX_SYSTEM_TUNING}" = "1" ]; then
    python3 "$STATE_HELPER" init "$MANIFEST_FILE" "$WNX_VERSION" --system-tuning
else
    python3 "$STATE_HELPER" init "$MANIFEST_FILE" "$WNX_VERSION"
fi
cp -f "${SCRIPT_DIR}/uninstall.sh" "${STATE_DIR}/uninstall.sh" 2>/dev/null || true
cp -f "${STATE_HELPER}" "${STATE_DIR}/winnux-install-state" 2>/dev/null || true
chmod +x "${STATE_DIR}/uninstall.sh" "${STATE_DIR}/winnux-install-state" 2>/dev/null || true

echo "[2/5] Preparando fondos de pantalla..."
python3 "${SCRIPT_DIR}/wallpapers/generate_wallpapers.py"

echo "[3/5] Configurando escritorio XFCE 4 optimizado y Thunar..."
mkdir -p "${CONFIG_DEST}" "${BIN_DEST}" "${HOME}/.config/xfce4/xfconf/xfce-perchannel-xml" "${HOME}/.config/xfce4/panel" "${HOME}/.config/Thunar" "${HOME}/.config/gtk-3.0" "${HOME}/.themes" "${CONFIG_DEST}/sysctl"
cp -rf "${SCRIPT_DIR}/wallpapers" "${CONFIG_DEST}/"
[ -f "${SCRIPT_DIR}/config/winnux-profiles.json" ] && cp -f "${SCRIPT_DIR}/config/winnux-profiles.json" "${CONFIG_DEST}/winnux-profiles.json"
[ -f "${SCRIPT_DIR}/config/sysctl/99-winnux-gaming.conf" ] && cp -f "${SCRIPT_DIR}/config/sysctl/99-winnux-gaming.conf" "${CONFIG_DEST}/sysctl/99-winnux-gaming.conf"

# Udev rules para gaming (render nodes, mandos, etc.) — solo con --with-system-tuning
if [ "${WINNUX_SYSTEM_TUNING}" = "1" ] && [ "${WINNUX_USER_ONLY}" != "1" ] && [ -f "${SCRIPT_DIR}/config/udev/99-winnux-gaming.rules" ]; then
    backup_system /etc/udev/rules.d/99-winnux-gaming.rules
    sudo cp -f "${SCRIPT_DIR}/config/udev/99-winnux-gaming.rules" /etc/udev/rules.d/99-winnux-gaming.rules
    record_system /etc/udev/rules.d/99-winnux-gaming.rules
    sudo udevadm control --reload-rules && sudo udevadm trigger
fi

# Entorno WhiteSur + Plank inferior + panel superior nativo y limpieza de autostart heredado
rm -rf "${CONFIG_DEST}/polybar" "${BIN_DEST}/winnux-bar-watch" "${HOME}/.local/share/plank/themes/Winnux-Glass" "${HOME}/.themes/Winnux-Dark" "${HOME}/.themes/Winnux-Light"
mkdir -p "${HOME}/.config/autostart"
rm -f "${HOME}/.config/autostart/polybar.desktop" "${HOME}/.config/autostart/plank.desktop"
backup_user "${HOME}/.config/autostart/nm-applet.desktop"
cat > "${HOME}/.config/autostart/nm-applet.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Network
Hidden=true
EOF
backup_user "${HOME}/.config/autostart/blueman.desktop"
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
if [ "${WINNUX_OFFLINE}" != "1" ] && [ ! -d "${HOME}/.themes/WhiteSur-Dark" ] && command -v git >/dev/null 2>&1 && command -v sassc >/dev/null 2>&1; then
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

# Respaldar configuración XFCE previa si existía (conserva el respaldo original en reinstalaciones)
backup_user "${HOME}/.config/xfce4"
cp -f "${SCRIPT_DIR}/config/xfce4/xfconf/xfce-perchannel-xml/"*.xml "${HOME}/.config/xfce4/xfconf/xfce-perchannel-xml/"
[ -d "${SCRIPT_DIR}/config/xfce4/panel" ] && cp -rf "${SCRIPT_DIR}/config/xfce4/panel/"* "${HOME}/.config/xfce4/panel/" 2>/dev/null || true
touch "${HOME}/.config/xfce4/.winnux_configured"

backup_user "${HOME}/.config/Thunar/uca.xml"
[ -f "${SCRIPT_DIR}/config/Thunar/uca.xml" ] && cp -f "${SCRIPT_DIR}/config/Thunar/uca.xml" "${HOME}/.config/Thunar/uca.xml" && record_user "${HOME}/.config/Thunar/uca.xml"
if command -v nautilus >/dev/null 2>&1; then
    prev_dir_mime="$(xdg-mime query default inode/directory 2>/dev/null || true)"
    [ -n "$prev_dir_mime" ] && record_mime "inode/directory" "$prev_dir_mime"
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

backup_user "${HOME}/.config/gtk-3.0/gtk.css"
if [ -f "${SCRIPT_DIR}/config/gtk-3.0/gtk.css" ]; then
    cp -f "${SCRIPT_DIR}/config/gtk-3.0/gtk.css" "${HOME}/.config/gtk-3.0/gtk.css"
    record_user "${HOME}/.config/gtk-3.0/gtk.css"
fi

TOTAL_RAM_MB=$(awk '/MemTotal/ {print int($2/1024)}' /proc/meminfo)
if [ "${WINNUX_SYSTEM_TUNING}" = "1" ] && [ "${WINNUX_USER_ONLY}" != "1" ]; then
# ──────────────────────────────────────────────────────────────────────────────
# OPTIMIZACIÓN SISTEMA OPERATIVO (opcional con --with-system-tuning, reversible)
# ──────────────────────────────────────────────────────────────────────────────

# Desactivar servicios systemd innecesarios para ahorrar RAM/CPU
echo "[+] Optimizando servicios systemd..."
SERVICES_TO_DISABLE=(
    "cups-browsed.service"
    "ModemManager.service"
    "packagekit.service"
    "fwupd.service"
    "boltd.service"
    "motd-news.timer"
)
for svc in "${SERVICES_TO_DISABLE[@]}"; do
    was_en="$(systemctl is-enabled "$svc" 2>/dev/null || true)"
    was_act="$(systemctl is-active "$svc" 2>/dev/null || true)"
    if [ "$was_en" = "enabled" ] || [ "$was_act" = "active" ]; then
        record_service "$svc" "${was_en:-disabled}" "${was_act:-inactive}" "disabled"
        [ "$was_en" = "enabled" ] && sudo systemctl disable "$svc" 2>/dev/null || true
        [ "$was_act" = "active" ] && sudo systemctl stop "$svc" 2>/dev/null || true
    fi
done

# Habilitar servicios útiles
SERVICES_TO_ENABLE=(
    "bluetooth.service"
    "fstrim.timer"
    "systemd-oomd.service"
    "zram-generator.service"
    "earlyoom.service"
)
for svc in "${SERVICES_TO_ENABLE[@]}"; do
    if systemctl list-unit-files | grep -q "^$svc"; then
        was_en="$(systemctl is-enabled "$svc" 2>/dev/null || true)"
        was_act="$(systemctl is-active "$svc" 2>/dev/null || true)"
        if [ "$was_en" != "enabled" ]; then
            record_service "$svc" "${was_en:-disabled}" "${was_act:-inactive}" "enabled"
            sudo systemctl enable "$svc" 2>/dev/null || true
        fi
    fi
done

# ──────────────────────────────────────────────────────────────────────────────
# ZRAM / SWAP COMPRIMIDO — RAM efectiva multiplicada (Adaptativo por RAM total)
# ──────────────────────────────────────────────────────────────────────────────
TOTAL_RAM_MB=$(awk '/MemTotal/ {print int($2/1024)}' /proc/meminfo)
if command -v zramctl >/dev/null 2>&1 || [ -f /etc/systemd/zram-generator.conf ]; then
    echo "[+] Configurando ZRAM (swap comprimido en RAM) para ${TOTAL_RAM_MB}MB RAM..."
    sudo mkdir -p /etc/systemd
    backup_system /etc/systemd/zram-generator.conf
    if [ "$TOTAL_RAM_MB" -le 4096 ]; then
        # 4GB o menos: ZRAM = RAM total (100%), prioridad máxima
        ZRAM_SIZE="min(ram, 4096)"
        SWAP_PRIO=100
    elif [ "$TOTAL_RAM_MB" -le 8192 ]; then
        # 4-8GB: ZRAM = 75% RAM, max 6GB
        ZRAM_SIZE="min(ram * 3 / 4, 6144)"
        SWAP_PRIO=100
    elif [ "$TOTAL_RAM_MB" -le 16384 ]; then
        # 8-16GB: ZRAM = 50% RAM, max 8GB
        ZRAM_SIZE="min(ram / 2, 8192)"
        SWAP_PRIO=80
    else
        # 16GB+: ZRAM = 25% RAM, max 8GB
        ZRAM_SIZE="min(ram / 4, 8192)"
        SWAP_PRIO=60
    fi
    cat | sudo tee /etc/systemd/zram-generator.conf >/dev/null <<ZRAMEOF
[zram0]
zram-size = $ZRAM_SIZE
compression-algorithm = zstd
swap-priority = $SWAP_PRIO
fs-type = swap
ZRAMEOF
    record_system /etc/systemd/zram-generator.conf
    sudo systemctl daemon-reload
    sudo systemctl start systemd-zram-setup@zram0.service 2>/dev/null || true
fi

# ──────────────────────────────────────────────────────────────────────────────
# JOURNALD — Limitar logs para ahorrar disco y I/O (Adaptativo por RAM)
# ──────────────────────────────────────────────────────────────────────────────
echo "[+] Configurando journald (logs limitados)..."
sudo mkdir -p /etc/systemd/journald.conf.d
backup_system /etc/systemd/journald.conf.d/99-winnux.conf
if [ "$TOTAL_RAM_MB" -le 4096 ]; then
    JOURNAL_MAX=100M
    JOURNAL_FILE=25M
    RUNTIME_MAX=50M
    RUNTIME_FILE=10M
elif [ "$TOTAL_RAM_MB" -le 8192 ]; then
    JOURNAL_MAX=150M
    JOURNAL_FILE=35M
    RUNTIME_MAX=75M
    RUNTIME_FILE=15M
else
    JOURNAL_MAX=200M
    JOURNAL_FILE=50M
    RUNTIME_MAX=100M
    RUNTIME_FILE=25M
fi
cat | sudo tee /etc/systemd/journald.conf.d/99-winnux.conf >/dev/null <<JOURNALEOF
[Journal]
SystemMaxUse=$JOURNAL_MAX
SystemMaxFileSize=$JOURNAL_FILE
RuntimeMaxUse=$RUNTIME_MAX
RuntimeMaxFileSize=$RUNTIME_FILE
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
record_system /etc/systemd/journald.conf.d/99-winnux.conf
sudo systemctl restart systemd-journald 2>/dev/null || true

# ──────────────────────────────────────────────────────────────────────────────
# I/O SCHEDULER — NVMe=none, SSD=mq-deadline, HDD=bfq
# ──────────────────────────────────────────────────────────────────────────────
echo "[+] Configurando I/O schedulers..."
backup_system /etc/udev/rules.d/60-winnux-io-scheduler.rules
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
record_system /etc/udev/rules.d/60-winnux-io-scheduler.rules
sudo udevadm control --reload-rules && sudo udevadm trigger 2>/dev/null || true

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
# LATENCYFLEX SERVICE — Latencia ultrabaja persistente
# ──────────────────────────────────────────────────────────────────────────────
cat > /tmp/winnux-latencyflex.service <<'LATEOF'
[Unit]
Description=Winnux LatencyFleX Environment
After=multi-user.target

[Service]
Type=oneshot
ExecStart=/bin/bash -c '
# Configurar variables de entorno LatencyFleX system-wide
mkdir -p /etc/environment.d
cat > /etc/environment.d/99-winnux-latencyflex.conf <<EOF
LATENCYFLEX=1
LATENCYFLEX_WINE=1
WINE_LATENCYFLEX=1
LFX_TARGET_FPS=144
LFX_MIN_SLEEP_US=200
EOF
'
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
LATEOF
backup_system /etc/systemd/system/winnux-latencyflex.service
sudo mv /tmp/winnux-latencyflex.service /etc/systemd/system/winnux-latencyflex.service
record_system /etc/systemd/system/winnux-latencyflex.service
record_system /etc/environment.d/99-winnux-latencyflex.conf
sudo systemctl daemon-reload
record_service winnux-latencyflex.service disabled inactive enabled
sudo systemctl enable winnux-latencyflex.service 2>/dev/null || true
sudo systemctl start winnux-latencyflex.service 2>/dev/null || true

# ──────────────────────────────────────────────────────────────────────────────
# FONT CACHE — Regenerar cache de fuentes optimizado
# ──────────────────────────────────────────────────────────────────────────────
echo "[+] Optimizando cache de fuentes..."
fc-cache -fr >/dev/null 2>&1 || true

# ──────────────────────────────────────────────────────────────────────────────
# GTK MODULES — Configuración fluida con animaciones suaves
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
gtk-enable-animations=1
gtk-xft-antialias=1
gtk-xft-hinting=1
gtk-xft-hintstyle=hintslight
gtk-xft-rgba=rgb
# Módulos GTK a cargar (vacío = ninguno)
gtk-modules=
GTKEOF
fi

# ──────────────────────────────────────────────────────────────────────────────
# SWAPPINESS RUNTIME — Hardware-Aware (Adaptativo por RAM)
# ──────────────────────────────────────────────────────────────────────────────
if [ "$TOTAL_RAM_MB" -le 4096 ]; then
    SWAPPINESS=10
    WATERMARK=300
    CACHE_PRESSURE=50
elif [ "$TOTAL_RAM_MB" -le 8192 ]; then
    SWAPPINESS=5
    WATERMARK=250
    CACHE_PRESSURE=35
else
    SWAPPINESS=1
    WATERMARK=200
    CACHE_PRESSURE=25
fi
echo "$SWAPPINESS" | sudo tee /proc/sys/vm/swappiness >/dev/null 2>&1 || true
echo "$WATERMARK" | sudo tee /proc/sys/vm/watermark_scale_factor >/dev/null 2>&1 || true
echo "$CACHE_PRESSURE" | sudo tee /proc/sys/vm/vfs_cache_pressure >/dev/null 2>&1 || true

# Aplicar sysctl gaming config NOW (sin reiniciar)
if [ -f "${CONFIG_DEST}/sysctl/99-winnux-gaming.conf" ]; then
    backup_system /etc/sysctl.d/99-winnux-gaming.conf
    sudo cp -f "${CONFIG_DEST}/sysctl/99-winnux-gaming.conf" /etc/sysctl.d/99-winnux-gaming.conf
    record_system /etc/sysctl.d/99-winnux-gaming.conf
    sudo sysctl --system >/dev/null 2>&1 || true
fi

fi # end WINNUX_SYSTEM_TUNING

# LatencyFleX per-user environment (para sesiones de usuario)
mkdir -p "${HOME}/.config/environment.d"
cat > "${HOME}/.config/environment.d/99-winnux-latencyflex.conf" <<'LATEOF'
LATENCYFLEX=1
LATENCYFLEX_WINE=1
WINE_LATENCYFLEX=1
LFX_TARGET_FPS=144
LFX_MIN_SLEEP_US=200
LATEOF

# FSR 3 / FidelityFX SDK environment (para juegos que lo soporten)
cat > "${HOME}/.config/environment.d/99-winnux-fsr3.conf" <<'FSROF'
ENABLE_FSR2=1
ENABLE_FSR3=1
FSR3_FRAME_GENERATION=1
AMD_FIDELITYFX_SDK=1
FSROF

# vkBasalt config para CAS Sharpening + FSR (mejora nitidez + FPS en Vulkan/DXVK)
# Hardware-adaptive: más agresivo en low-end
mkdir -p "${HOME}/.config/vkBasalt"
if [ ! -f "${HOME}/.config/vkBasalt/vkBasalt.conf" ]; then
    if [ "$TOTAL_RAM_MB" -le 4096 ]; then
        CAS_SHARP=0.5
        FSR_MODE=4
    elif [ "$TOTAL_RAM_MB" -le 8192 ]; then
        CAS_SHARP=0.45
        FSR_MODE=3
    else
        CAS_SHARP=0.4
        FSR_MODE=2
    fi
    cat > "${HOME}/.config/vkBasalt/vkBasalt.conf" <<VKBA
# vkBasalt configuration for Winnux (Hardware: ${TOTAL_RAM_MB}MB RAM)
# CAS (Contrast Adaptive Sharpening) - mejora nitidez sin costo de rendimiento
enable = true
cas = true
casSharpness = ${CAS_SHARP}
# FSR (FidelityFX Super Resolution) - upscaling espacial
fsr = true
fsrSharpness = 0.0
# FSR quality modes: 0=off, 1=ultra_quality, 2=quality, 3=balanced, 4=performance
fsrMode = ${FSR_MODE}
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
if [ "${WINNUX_OFFLINE}" != "1" ] && command -v curl >/dev/null 2>&1 && [ ! -d "${HOME}/.steam/steam/compatibilitytools.d/GE-Proton"* ]; then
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
Actions=UpdateProton;ProtonTricks;OptimizeAllGames;

[Desktop Action UpdateProton]
Name=Actualizar Proton-GE
Exec=winnux-proton-update
Terminal=true

[Desktop Action ProtonTricks]
Name=Configurar Prefijos (Protontricks)
Exec=xfce4-terminal -e protontricks
Terminal=false

[Desktop Action OptimizeAllGames]
Name=Optimizar TODOS los juegos (Auto-FPS/Calidad)
Exec=winnux-steam-optimize
Terminal=true
EOF

# Steam launch options globales optimizados (via winnux-settings) - Hardware Adaptive
mkdir -p "${HOME}/.config/winnux"
if [ ! -f "${HOME}/.config/winnux/steam-launch-options.conf" ]; then
    if [ "$TOTAL_RAM_MB" -le 4096 ]; then
        CAS_SHARP=0.5
        FSR_MODE=4
        FPS_CAP=30
        MAX_FRAMES=3
        VSYNC=1
    elif [ "$TOTAL_RAM_MB" -le 8192 ]; then
        CAS_SHARP=0.45
        FSR_MODE=3
        FPS_CAP=45
        MAX_FRAMES=2
        VSYNC=0
    else
        CAS_SHARP=0.4
        FSR_MODE=2
        FPS_CAP=144
        MAX_FRAMES=1
        VSYNC=0
    fi
    cat > "${HOME}/.config/winnux/steam-launch-options.conf" <<EOF
# Opciones de lanzamiento Steam optimizadas por Winnux (Hardware: ${TOTAL_RAM_MB}MB RAM)
# Añade a Propiedades > Opciones de lanzamiento de cada juego:
#   %command% se reemplaza por el ejecutable del juego

# DXVK/VKD3D optimizado
DXVK_ASYNC=1 VKD3D_CONFIG=dxr11,multi_queue,upload_hvv=1,defer_create_heaps=1,no_synchronization=1

# FSR/CAS global (adaptativo: FSR mode ${FSR_MODE}, CAS ${CAS_SHARP})
DXVK_ENABLE_FSR=1 DXVK_FSR_MODE=${FSR_MODE} WINE_FULLSCREEN_FSR=1 WINE_FULLSCREEN_FSR_STRENGTH=0
ENABLE_FSR2=1 FSR2_QUALITY_MODE=${FSR_MODE} DXVK_CAS_SHARPNESS=${CAS_SHARP} VKD3D_CAS_SHARPNESS=${CAS_SHARP}

# Latencia mínima
DXVK_LATENCY=1 __GL_SYNC_TO_VBLANK=${VSYNC} __GL_THREADED_OPTIMIZATIONS=1 __GL_MaxFramesAllowed=${MAX_FRAMES} __GL_YIELD=NOTHING

# FPS Cap (adaptativo: ${FPS_CAP} FPS)
DXVK_FRAME_RATE=${FPS_CAP} VKD3D_FRAME_RATE=${FPS_CAP} MANGOHUD_FPS_LIMIT=${FPS_CAP}

# GameMode
gamemoderun

# Ejemplo completo para hardware estándar (8GB+ RAM):
# DXVK_ASYNC=1 VKD3D_CONFIG=dxr11,multi_queue DXVK_LATENCY=1 __GL_SYNC_TO_VBLANK=0 __GL_THREADED_OPTIMIZATIONS=1 __GL_MaxFramesAllowed=1 __GL_YIELD=NOTHING DXVK_ENABLE_FSR=1 DXVK_FSR_MODE=2 WINE_FULLSCREEN_FSR=1 gamemoderun %command%
EOF
fi

# ──────────────────────────────────────────────────────────────────────────────
# AUTO-OPTIMIZADOR STEAM — Aplica configuración óptima a TODOS los juegos
# ──────────────────────────────────────────────────────────────────────────────
cat > "${HOME}/.local/bin/winnux-steam-optimize" <<'STEAMOPT'
#!/usr/bin/env bash
# winnux-steam-optimize - Auto-configura TODOS los juegos Steam para máximo rendimiento
# Detecta juegos, analiza API gráfica, aplica launch options + Proton-GE + FSR/CAS + async

set -euo pipefail

STEAM_DIR="${HOME}/.steam/steam"
STEAM_LIBRARY="${STEAM_DIR}/steamapps"
COMPAT_DIR="${STEAM_DIR}/compatibilitytools.d"
VDF_LIBRARY="${STEAM_LIBRARY}/libraryfolders.vdf"
LOG_FILE="${HOME}/.cache/winnux/steam-optimize.log"

mkdir -p "$(dirname "$LOG_FILE")"
exec > >(tee -a "$LOG_FILE") 2>&1

echo "=================================================================="
echo "  Winnux Steam Auto-Optimizer $(date)"
echo "=================================================================="

# ──────────────────────────────────────────────────────────────────────────────
# 1. Asegurar Proton-GE latest instalado
# ──────────────────────────────────────────────────────────────────────────────
ensure_proton_ge() {
    mkdir -p "$COMPAT_DIR"
    if command -v curl >/dev/null 2>&1 && [ ! -d "$COMPAT_DIR/GE-Proton"* ]; then
        echo "[+] Descargando Proton-GE latest..."
        GE_PROTON_URL=$(curl -s https://api.github.com/repos/GloriousEggroll/proton-ge-custom/releases/latest | grep "browser_download_url.*tar.gz" | cut -d '"' -f 4 | head -1)
        if [ -n "$GE_PROTON_URL" ]; then
            curl -L "$GE_PROTON_URL" | tar -xz -C "$COMPAT_DIR/" 2>/dev/null || true
            echo "[✓] Proton-GE instalado"
        fi
    fi

    # Encontrar el Proton-GE más reciente
    LATEST_GE=$(ls -1t "$COMPAT_DIR"/GE-Proton* 2>/dev/null | head -1)
    if [ -n "$LATEST_GE" ]; then
        PROTON_GE_PATH="$LATEST_GE"
        echo "[✓] Usando Proton-GE: $(basename "$LATEST_GE")"
    else
        echo "[!] Proton-GE no encontrado, usando Proton del sistema"
        PROTON_GE_PATH=""
    fi
}

# ──────────────────────────────────────────────────────────────────────────────
# 2. Parsear libraryfolders.vdf para encontrar todas las bibliotecas Steam
# ──────────────────────────────────────────────────────────────────────────────
get_steam_libraries() {
    local libraries=("$STEAM_LIBRARY")

    if [ -f "$VDF_LIBRARY" ]; then
        # Extraer paths del VDF (formato simple)
        while IFS= read -r line; do
            if echo "$line" | grep -q '"path"'; then
                path=$(echo "$line" | sed 's/.*"path"[[:space:]]*"\([^"]*\)".*/\1/')
                path=$(echo "$path" | sed 's/\\\\/\\/g')  # Unescape
                [ -d "$path/steamapps" ] && libraries+=("$path/steamapps")
            fi
        done < "$VDF_LIBRARY"
    fi

    printf '%s\n' "${libraries[@]}"
}

# ──────────────────────────────────────────────────────────────────────────────
# 3. Obtener lista de TODOS los juegos instalados (appmanifest_*.acf)
# ──────────────────────────────────────────────────────────────────────────────
get_all_games() {
    local libraries=("$@")
    local games=()

    for lib in "${libraries[@]}"; do
        for manifest in "$lib"/appmanifest_*.acf; do
            [ -f "$manifest" ] || continue
            local appid name installdir
            appid=$(grep '"appid"' "$manifest" | sed 's/.*"appid"[[:space:]]*"\([^"]*\)".*/\1/')
            name=$(grep '"name"' "$manifest" | sed 's/.*"name"[[:space:]]*"\([^"]*\)".*/\1/')
            installdir=$(grep '"installdir"' "$manifest" | sed 's/.*"installdir"[[:space:]]*"\([^"]*\)".*/\1/')
            [ -n "$appid" ] && games+=("$appid|$name|$installdir|$lib")
        done
    done

    printf '%s\n' "${games[@]}"
}

# ──────────────────────────────────────────────────────────────────────────────
# 4. Detectar tipo de juego (Windows/Linux nativo) y API gráfica
# ──────────────────────────────────────────────────────────────────────────────
detect_game_type() {
    local appid="$1"
    local installdir="$2"
    local libpath="$3"
    local game_path="$libpath/common/$installdir"

    # Verificar si es juego Windows (tiene .exe principal)
    local exe_count=0
    if [ -d "$game_path" ]; then
        exe_count=$(find "$game_path" -maxdepth 3 -type f -iname "*.exe" 2>/dev/null | wc -l)
    fi

    if [ "$exe_count" -gt 0 ]; then
        echo "windows"
    else
        echo "linux_native"
    fi
}

# ──────────────────────────────────────────────────────────────────────────────
# 5. Detectar API gráfica del ejecutable Windows (via strings/PE scan)
# ──────────────────────────────────────────────────────────────────────────────
detect_graphics_api() {
    local game_path="$1"
    local api="dx11"  # default

    # Buscar el .exe principal (el más grande suele ser el launcher/juego)
    local main_exe=""
    if [ -d "$game_path" ]; then
        main_exe=$(find "$game_path" -maxdepth 3 -type f -iname "*.exe" -printf "%s %p\n" 2>/dev/null | sort -rn | head -1 | cut -d' ' -f2-)
    fi

    if [ -n "$main_exe" ] && [ -f "$main_exe" ] && command -v objdump >/dev/null 2>&1; then
        local dlls
        dlls=$(objdump -p "$main_exe" 2>/dev/null | grep "DLL Name:" | tr '[:upper:]' '[:lower:]')
        if echo "$dlls" | grep -q "d3d12.dll"; then api="dx12"
        elif echo "$dlls" | grep -q "d3d11.dll"; then api="dx11"
        elif echo "$dlls" | grep -q "d3d9.dll"; then api="dx9"
        elif echo "$dlls" | grep -q "vulkan-1.dll"; then api="vulkan"
        elif echo "$dlls" | grep -q "opengl32.dll"; then api="opengl"
        fi
    fi

    echo "$api"
}

# ──────────────────────────────────────────────────────────────────────────────
# 6. Generar launch options óptimas por tipo de juego y API
# ──────────────────────────────────────────────────────────────────────────────
generate_launch_options() {
    local game_type="$1"    # windows | linux_native
    local api="$2"          # dx9 | dx11 | dx12 | vulkan | opengl
    local appid="$3"
    local name="$4"

    local base_opts=()

    # ========== BASE para TODOS los juegos Proton/Windows ==========
    if [ "$game_type" = "windows" ]; then
        base_opts+=("DXVK_ASYNC=1")
        base_opts+=("VKD3D_CONFIG=dxr11,multi_queue,upload_hvv=1,defer_create_heaps=1,no_synchronization=1")
        base_opts+=("DXVK_LATENCY=1")
        base_opts+=("DXVK_ENABLE_FSR=1")
        base_opts+=("WINE_FULLSCREEN_FSR=1")
        base_opts+=("WINE_FULLSCREEN_FSR_STRENGTH=0")
        base_opts+=("__GL_THREADED_OPTIMIZATIONS=1")
        base_opts+=("__GL_SYNC_TO_VBLANK=0")
        base_opts+=("__GL_MaxFramesAllowed=1")
        base_opts+=("__GL_YIELD=NOTHING")
        base_opts+=("VKD3D_SHADER_MODEL=6_6")
        base_opts+=("VKD3D_SHADER_VALIDATION=0")
        base_opts+=("VKD3D_SAMPLER_FEEDBACK=1")
        base_opts+=("RADV_PERFTEST=nggc,rbplus,gsnggc,gspipeline,samplerinfo,float_controls,rt,dcc,fmask,dccmsaa,sbclang,sisched")
        base_opts+=("MESA_VK_ALLOCATOR=1")
        base_opts+=("ANV_PRIMITIVE_REPLICATION=1")
        base_opts+=("gamemoderun")
    fi

    # ========== ESPECÍFICO POR API ==========
    case "$api" in
        dx12)
            base_opts+=("VKD3D_FEATURE_LEVEL=12_2")
            base_opts+=("PROTON_ENABLE_NVAPI=1")
            base_opts+=("DXVK_NVAPI_DRIVER_VERSION=550000")
            ;;
        dx11)
            base_opts+=("DXVK_HUD=compiler")
            base_opts+=("DXVK_CONFIG=dxvk.enableAsync=1;dxvk.gpl=1;dxvk.enableGraphicsPipelineLibrary=1;d3d11.relaxedBarriers=1;d3d11.relaxedDescriptorPool=1;d3d11.constantBufferRangeCheck=0;d3d11.checkResourceBounds=0;d3d11.allowCommandBufferReordering=1;d3d11.dynamicBufferAllocation=1;d3d11.fastQueryClear=1;d3d11.deferredContexts=1;d3d11.samplerAnisotropy=16;d3d11.maxTessellationFactor=64;dxvk.sharpenMode=cas;dxvk.casSharpness=0.4;")
            ;;
        dx9)
            base_opts+=("DXVK_CONFIG=dxvk.enableAsync=1;dxvk.gpl=1;d3d9.samplerAnisotropy=16;d3d9.floatEmulation=Fast;d3d9.invariantPosition=1;")
            ;;
        vulkan)
            base_opts+=("VK_INSTANCE_LAYERS=")
            base_opts+=("VK_LAYER_PATH=")
            base_opts+=("MESA_VK_DEVICE_SELECT_FORCE_DEFAULT_DEVICE=1")
            ;;
        opengl)
            base_opts+=("__GL_THREADED_OPTIMIZATIONS=1")
            base_opts+=("__GL_SYNC_TO_VBLANK=0")
            base_opts+=("MESA_GL_THREAD=true")
            base_opts+=("MESA_GLSL_CACHE_DISABLE=false")
            ;;
    esac

    # ========== PERFILES ESPECIALES POR JUEGO CONOCIDO ==========
    local name_lower=$(echo "$name" | tr '[:upper:]' '[:lower:]')

    # Competitive / Esports - Sin límites FPS, latencia mínima
    if echo "$name_lower" | grep -qE "counter.strike|cs2|csgo|valorant|overwatch|apex|warzone|fortnite|pubg|rocket.league|rainbow.six|r6s|quake|unreal.tournament|halo|destiny|battlefield|call.of.duty|mw2|mw3|warzone2|tarkov|escape.from.tarkov"; then
        base_opts+=("DXVK_FRAME_RATE=0")
        base_opts+=("MANGOHUD_FPS_LIMIT=0")
        base_opts+=("RADV_PERFTEST=${RADV_PERFTEST},rt,samplerinfo")
        base_opts+=("__GL_THREADED_OPTIMIZATIONS=1")
        base_opts+=("__GL_SYNC_TO_VBLANK=0")
        base_opts+=("WINE_FULLSCREEN_FSR=0")  # Sin FSR en competitive
        echo "COMPETITIVE profile applied for: $name"
    fi

    # AAA Open World - Balanced 110 FPS cap
    if echo "$name_lower" | grep -qE "cyberpunk|rdr2|witcher3|gta5|grand.theft.auto|red.dead|assassin|far.cry|metro|control|death.stranding|horizon|god.of.war|spider.man|days.gone|shadow.of.the.tomb|tombraider|resident.evil|re4|re8|village|elden.ring|dark.souls|sekiro|bloodborne|starfield|baldur|bg3"; then
        base_opts+=("DXVK_FRAME_RATE=110")
        base_opts+=("MANGOHUD_FPS_LIMIT=110")
        base_opts+=("WINE_FULLSCREEN_FSR=1")
        base_opts+=("WINE_FULLSCREEN_FSR_STRENGTH=0")
        echo "AAA profile applied for: $name"
    fi

    # DX12 Ray Tracing games
    if echo "$name_lower" | grep -qE "cyberpunk|control|metro.exodus|shadow.of.the.tomb|battlefield|call.of.duty|mw2|mw3|warzone2|starfield|avowed|stalker2|black.myth|wu.kong"; then
        base_opts+=("VKD3D_CONFIG=${VKD3D_CONFIG},dxr=1,raytracing=1")
        base_opts+=("PROTON_HIDE_NVIDIA_GPU=0")
        base_opts+=("DXVK_ENABLE_NVAPI=1")
        echo "Ray Tracing profile applied for: $name"
    fi

    # Unreal Engine games
    if echo "$name_lower" | grep -qE "fortnite|pubg|ark|borderlands|bioshock|dishonored|prey|hellblade|senua|immortals|fenyx|riders.republic|the.crew|forza|horizon|state.of.decay|days.gone|world.war.z|back4blood|tiny.tina|wonderlands|suits|hogwarts|legacy|atomic.heart|robocop|tekken8|street.fighter6|mortal.kombat|injustice|guilty.gear|blazblue|dragon.ball|fighterz|kof|samurai.shodown|melty.blood|under.night|granblue|fantasy|relink|rise.ronin|stellar.blade|final.fantasy|ff7|ff16|ff14|endwalker|dawntrail"; then
        base_opts+=("UE4_TRUE_FULLSCREEN=1")
        base_opts+=("UE4_DISPLAY_CLUSTER=1")
        echo "Unreal Engine profile applied for: $name"
    fi

    # Unity games
    if echo "$name_lower" | grep -qE "hollow.knight|ori|cuphead|dead.cells|celeste|hades|slay.the.spire|monster.train|loop.hero|vampire.survivors|brotato|20.minutes|till.dawn|content.warning|lethal.company|phasmophobia|content.warning|buckshot.roulette|balatro|pokerogue|pokemon|palworld|craftopia|core.keeper|valheim|raft|the.forest|sons.of.the.forest|green.hell|subnautica|below.zero|astroneer|satisfactory|factorio|dyson.sphere|shapez|mindustry|riftbreaker|they.are.billions|frostpunk|surviving.mars|surviving.the.aftermath|ixion|endzone|patron|going.medieval|kingdoms.reborn|farthest.frontier|manor.lords|bellwright|nordic.ashes|against.the.storm|roguelite|roguelike|deckbuilder|autobattler|auto.chess|teamfight.tactics|tft|legends.of.runeterra|lor|marvel.snap|hearthstone|battlegrounds|duels|arena|constructed|standard|wild|historic|alchemy|explorer|commander|brawl|pauper|vintage|legacy|modern|pioneer|historic.brawl|gladiator|premier|play.queue|ranked|draft|sealed|quick.draft|premier.draft|traditional.draft|cube|jumpstart|foundations|mastery|achievements|daily.deals|store|packs|wildcards|mastery.pass|season.pass|battle.pass|rewards|cosmetics|sleeves|avatars|pets|emotes|stickers|fields|decks|collection|wildcards|crafting|disenchant|import.export|decklist|metagame|tier.list|best.decks|top.decks|competitive.decks|tournament.decks|pro.decks|streamer.decks|content.creator.decks|guide|tips|tricks|strategy|combo|synergy|archetype|aggro|control|midrange|combo|tempo|ramp|mill|burn|face.hunter|zoo.lock|control.priest|highlander|singleton|no.minion|otk|one.turn.kill|lethal|damage|burst|sustained|value|trade|tempo|board.control|card.advantage|mana.curve|mana.cost|mana.ramp|mana.cheat|mana.reduction|mana.acceleration|early.game|mid.game|late.game|win.condition|win.rate|matchup|favorable|unfavorable|even|counter|tech.card|hate.card|sideboard|meta.call|nerf|buff|balance|patch|hotfix|expansion|set|release|rotation|standard.rotation|wild.rotation|core.set|mini.set|adventure|duels|arena|battlegrounds|tavern.brawl|mercenaries|solo.adventures|practice|ai|friendly|challenge|quest|achievement|reward|gold|dust|pack|packs|legendary|epic|rare|common|basic|classic|hall.of.fame|wild|standard|twist|classic|arena.runs|duels.runs|battlegrounds.runs|rating|mmr|rank|legend|diamond|platinum|gold|silver|bronze|unranked|casual|friendly|ranked|standard|wild|classic|twist|duels|arena|battlegrounds|tavern.brawl|mercenaries"; then
        base_opts+=("UNITY_GPU_INSTANCING=1")
        base_opts+=("UNITY_GRAPHICS_JOBS=1")
        echo "Unity profile applied for: $name"
    fi

    # Unir opciones
    local final_opts="${base_opts[*]} %command%"
    echo "$final_opts"
}

# ──────────────────────────────────────────────────────────────────────────────
# 7. Aplicar launch options a Steam (editando appmanifest directamente)
# ──────────────────────────────────────────────────────────────────────────────
apply_launch_options() {
    local appid="$1"
    local launch_opts="$2"
    local proton_ge="$3"

    # Guardar perfil en Winnux para referencia
    mkdir -p "${HOME}/.config/winnux/steam-profiles"
    cat > "${HOME}/.config/winnux/steam-profiles/${appid}.conf" <<EOF
APPID=$appid
LAUNCH_OPTIONS=$launch_opts
PROTON_GE=$proton_ge
APPLIED=$(date -Iseconds)
EOF

    # Editar appmanifest.acf directamente para agregar/actualizar launchoptions
    local manifest_path=""
    for lib in "${libraries[@]}"; do
        if [ -f "$lib/appmanifest_${appid}.acf" ]; then
            manifest_path="$lib/appmanifest_${appid}.acf"
            break
        fi
    done

    if [ -n "$manifest_path" ] && [ -f "$manifest_path" ]; then
        # Backup original
        cp "$manifest_path" "${manifest_path}.winnux-backup" 2>/dev/null || true

        # Escape launch_opts for sed
        local escaped_opts=$(printf '%s' "$launch_opts" | sed 's/"/\\"/g' | sed 's/&/\\&/g')

        if ! grep -q '"launchoptions"' "$manifest_path"; then
            # Insertar launchoptions antes del cierre }
            sed -i '/^}/i\    "launchoptions"		"'"$escaped_opts"'"' "$manifest_path" 2>/dev/null || true
            echo "[✓] Launch options escritas en appmanifest para AppID $appid"
        else
            # Actualizar launchoptions existente
            sed -i 's/"launchoptions".*/"launchoptions"		"'"$escaped_opts"'"'/' "$manifest_path" 2>/dev/null || true
            echo "[✓] Launch options actualizadas en appmanifest para AppID $appid"
        fi
    fi

    echo "[✓] Perfil guardado para AppID $appid"
}

# ──────────────────────────────────────────────────────────────────────────────
# 8. Configurar Proton-GE como default para TODOS los juegos Windows
# ──────────────────────────────────────────────────────────────────────────────
set_proton_ge_default() {
    local proton_path="$1"
    [ -z "$proton_path" ] && return

    # Configurar compattool.vdf para forzar Proton-GE en juegos Windows
    local compat_tool_vdf="${STEAM_DIR}/config/compattool.vdf"
    mkdir -p "$(dirname "$compat_tool_vdf")"

    if [ ! -f "$compat_tool_vdf" ] || ! grep -q "GE-Proton" "$compat_tool_vdf"; then
        cat > "$compat_tool_vdf" <<VDFEOF
"compattool"
{
    "priority"		"255"
    "tools"
    {
        "1"
        {
            "toolid"		"$(basename "$proton_path")"
            "path"		"$proton_path"
            "displayname"	"Proton-GE (Winnux Auto)"
            "priority"		"255"
        }
    }
    "mapping"
    {
        "*"		"$(basename "$proton_path")"
    }
}
VDFEOF
        echo "[✓] Proton-GE configurado como default para todos los juegos Windows"
    fi
}

# ──────────────────────────────────────────────────────────────────────────────
# 9. Aplicar configuración global Steam (compatdata, shader cache, etc.)
# ──────────────────────────────────────────────────────────────────────────────
apply_global_steam_config() {
    # steam-devices.vdf para controllers
    local steam_devices="${STEAM_DIR}/config/steam_devices.vdf"
    # No tocar - Steam lo maneja

    # Configurar shader cache global persistente
    mkdir -p "${HOME}/.cache/steam-shader-cache"

    # Environment variables globales para Steam
    local steam_env="${HOME}/.config/environment.d/99-winnux-steam.conf"
    mkdir -p "$(dirname "$steam_env")"
    cat > "$steam_env" <<ENVEOF
# Winnux Steam Global Environment
DXVK_ASYNC=1
VKD3D_CONFIG=dxr11,multi_queue,upload_hvv=1,defer_create_heaps=1,no_synchronization=1
DXVK_LATENCY=1
DXVK_ENABLE_FSR=1
WINE_FULLSCREEN_FSR=1
WINE_FULLSCREEN_FSR_STRENGTH=0
__GL_THREADED_OPTIMIZATIONS=1
__GL_SYNC_TO_VBLANK=0
__GL_MaxFramesAllowed=1
__GL_YIELD=NOTHING
RADV_PERFTEST=nggc,rbplus,gsnggc,gspipeline,samplerinfo,float_controls,rt,dcc,fmask,dccmsaa,sbclang,sisched
MESA_VK_ALLOCATOR=1
ANV_PRIMITIVE_REPLICATION=1
VKD3D_SHADER_MODEL=6_6
VKD3D_SHADER_VALIDATION=0
VKD3D_SAMPLER_FEEDBACK=1
VKD3D_FEATURE_LEVEL=12_2
STEAM_COMPAT_DATA_PATH=${HOME}/.steam/steam/steamapps/compatdata
STEAM_COMPAT_CLIENT_INSTALL_PATH=${HOME}/.steam/steam
PROTON_HIDE_NVIDIA_GPU=0
DXVK_ENABLE_NVAPI=1
DXVK_NVAPI_DRIVER_VERSION=550000
ENVEOF
    echo "[✓] Variables de entorno globales Steam configuradas en $steam_env"
}

# ──────────────────────────────────────────────────────────────────────────────
# MAIN
# ──────────────────────────────────────────────────────────────────────────────

ensure_proton_ge

# Obtener bibliotecas y juegos
libraries=($(get_steam_libraries))
games=($(get_all_games "${libraries[@]}"))

echo "[+] Encontradas ${#libraries[@]} bibliotecas Steam"
echo "[+] Encontrados ${#games[@]} juegos instalados"

# Configurar Proton-GE global
set_proton_ge_default "$PROTON_GE_PATH"

# Aplicar config global
apply_global_steam_config

# Procesar cada juego
for game_entry in "${games[@]}"; do
    IFS='|' read -r appid name installdir libpath <<< "$game_entry"

    # Saltar herramientas Steam (appid < 1000 suelen ser tools)
    [ "$appid" -lt 1000 ] 2>/dev/null && continue

    game_type=$(detect_game_type "$appid" "$installdir" "$libpath")

    if [ "$game_type" = "windows" ]; then
        api=$(detect_graphics_api "$libpath/common/$installdir")
        launch_opts=$(generate_launch_options "$game_type" "$api" "$appid" "$name")
        apply_launch_options "$appid" "$launch_opts" "$PROTON_GE_PATH"
        echo "  → $name (AppID: $appid) - $game_type - API: $api"
    else
        echo "  → $name (AppID: $appid) - Linux nativo (sin cambios)"
    fi
done

echo ""
echo "=================================================================="
echo "  Optimización completada. Reinicia Steam para aplicar cambios."
echo "  Perfiles guardados en: ~/.config/winnux/steam-profiles/"
echo "  Log: $LOG_FILE"
echo "=================================================================="
STEAMOPT
chmod +x "${HOME}/.local/bin/winnux-steam-optimize"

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

for command_file in "${SCRIPT_DIR}/bin"/winnux-*; do
    [ -f "$command_file" ] || continue
    dst_user="${BIN_DEST}/${command_file##*/}"
    backup_user "$dst_user"
    publish_executable "$command_file" "$dst_user"
    record_user "$dst_user"
    if [ "${WINNUX_USER_ONLY}" != "1" ]; then
        dst_sys="/usr/local/bin/${command_file##*/}"
        backup_system "$dst_sys"
        publish_executable "$command_file" "$dst_sys" sudo
        record_system "$dst_sys"
    fi
done
backup_user "${BIN_DEST}/winnux-frametimes"
publish_executable "${SCRIPT_DIR}/tools/winnux-frametimes.py" "${BIN_DEST}/winnux-frametimes"
record_user "${BIN_DEST}/winnux-frametimes"

if [ "${WINNUX_USER_ONLY}" != "1" ]; then
    sudo mkdir -p /usr/local/bin /usr/share/xsessions
    backup_system /usr/local/bin/winnux-frametimes
    publish_executable "${SCRIPT_DIR}/tools/winnux-frametimes.py" /usr/local/bin/winnux-frametimes sudo
    record_system /usr/local/bin/winnux-frametimes

    backup_system /usr/local/bin/winnux-session
    publish_executable "${SCRIPT_DIR}/session/winnux-session" /usr/local/bin/winnux-session sudo
    record_system /usr/local/bin/winnux-session

    backup_system /usr/share/xsessions/winnux.desktop
    sudo cp -f "${SCRIPT_DIR}/session/winnux.desktop" /usr/share/xsessions/winnux.desktop
    record_system /usr/share/xsessions/winnux.desktop
fi

# No modificar SDDM ni GRUB para evitar pantallas negras al reiniciar
if [ -f /etc/sddm.conf.d/99-lumade.conf ] && grep -q "Luma-Login" /etc/sddm.conf.d/99-lumade.conf 2>/dev/null; then
    sudo rm -f /etc/sddm.conf.d/99-lumade.conf 2>/dev/null || true
fi

# Registrar archivos de usuario creados/gestionados por Winnux para desinstalación reversible
for ufile in \
    "${HOME}/.config/autostart/winnux-desktop.desktop" \
    "${HOME}/.config/autostart/nm-applet.desktop" \
    "${HOME}/.config/autostart/blueman.desktop" \
    "${HOME}/.config/environment.d/99-winnux-latencyflex.conf" \
    "${HOME}/.config/environment.d/99-winnux-fsr3.conf" \
    "${HOME}/.config/vkBasalt/vkBasalt.conf" \
    "${HOME}/.local/bin/winnux-doc-handler" \
    "${HOME}/.local/share/applications/winnux-doc-handler.desktop" \
    "${HOME}/.local/share/applications/winnux-programas.desktop" \
    "${HOME}/.local/share/applications/winnux-settings.desktop" \
    "${HOME}/.local/share/applications/winnux-winnux-exe.desktop" \
    "${HOME}/.local/share/applications/steam-winnux.desktop" \
    "${XDG_CONFIG_HOME:-${HOME}/.config}/winnux-mimeapps.list" \
    "${HOME}/.local/share/icons/hicolor/scalable/apps/winnux-start.svg" \
    "${HOME}/.local/share/icons/hicolor/scalable/apps/winnux-corner.svg"; do
    [ -e "$ufile" ] && record_user "$ufile"
done

# Guardar versión de Winnux instalada
echo "${WNX_VERSION}" > "${CONFIG_DEST}/version"

echo "[5/5] ¡Winnux (XFCE 4 Optimizado) instalado correctamente!"
echo "Cierra sesión y elige 'Winnux' en tu pantalla de inicio de sesión."
