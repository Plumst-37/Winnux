# LumaDE — Entorno de escritorio Linux ligero estilo macOS

**LumaDE** es un entorno de escritorio modular, elegante y de muy bajo consumo diseñado para funcionar fluido en cualquier distribución GNU/Linux, tanto en PCs modernas como en equipos de bajos recursos.

## Componentes principales
- **Gestor de ventanas:** Openbox (con botones semáforo estilo macOS a la izquierda)
- **Barra superior:** Polybar (menú, escritorios, ventana activa, reloj, Wi-Fi, Bluetooth, audio, batería)
- **Dock inferior:** Plank con tema cristal (`Luma-Glass`), zoom y ocultamiento inteligente
- **Spotlight y Launchpad:** Rofi (`luma-spotlight`, `luma-launchpad`) y Centro de Control (`luma-control`)
- **Compositor:** Picom (esquinas redondeadas y sombras suaves, con fallback automático a `xrender` o modo ultra-ligero)
- **Notificaciones:** Dunst
- **Gestor de archivos:** Nemo + iconos Papirus
- **Compatibilidad Windows gráfica:** Abre archivos `.exe`, `.msi`, `.bat` y `.lnk` con doble clic de forma gráfica (selector de versión de Windows, splash centrado y diálogo gráfico ante errores, sin ventana de terminal)
- **Pantalla de inicio y arranque:** Temas integrados para SDDM (`Luma-Login`) y GRUB (`Luma-GRUB`)

## Distribuciones compatibles
El instalador `install.sh` detecta automáticamente tu sistema e instala las dependencias necesarias sin errores de compatibilidad:
- **Debian / Ubuntu / Linux Mint / Pop!_OS / Zorin OS** (`apt-get`)
- **Arch Linux / Manjaro / EndeavourOS / CachyOS** (`pacman`)
- **Fedora / Nobara / Ultramarine** (`dnf`)
- **openSUSE Tumbleweed / Leap** (`zypper`)

## Instalación rápida
```bash
git clone https://github.com/Plumst-37/Vessel.git LumaDE
cd LumaDE
chmod +x install.sh
./install.sh
```
Luego cierra sesión y selecciona **LumaDE** en tu pantalla de inicio de sesión (`SDDM` / `LightDM` / `GDM`).

## Atajos de teclado principales
| Atajo | Acción |
| :--- | :--- |
| `Super + Espacio` o `Alt + Espacio` | Abrir **Spotlight** (buscar apps, ventanas o comandos) |
| `Super` (toque) | Abrir **Launchpad** |
| `Super + Enter` | Abrir Terminal |
| `Super + E` | Abrir Archivos (Nemo) |
| `Super + Q` o `Alt + F4` | Cerrar ventana |
| `Super + M` | Maximizar / restaurar ventana |
| `Super + H` | Minimizar ventana |
| `Super + Flecha Izq / Der` | Acoplar ventana a mitad de pantalla |
| `Super + 1..4` | Cambiar de escritorio virtual |
| `Super + Shift + 3` o `Print` | Captura de pantalla completa |
| `Super + Shift + 4` | Captura de área seleccionada |
| `Super + L` | Bloquear pantalla |
| `Super + Esc` | Menú de apagado / cerrar sesión |

## Cambiar tema o activar Modo Ultra-Ligero
Haz clic en el icono de paleta en la barra superior o ejecuta `luma-theme` desde Spotlight para alternar entre **Modo Oscuro**, **Modo Claro** o **desactivar efectos visuales**.
