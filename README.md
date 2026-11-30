<div align="center">

# ✨ Winnux — Entorno de Escritorio XFCE 4 Optimizado + Apps Windows
### *Escritorio completo de código abierto, ultraligero para PCs de bajos recursos y con soporte gráfico nativo para archivos `.exe`*

[![Multi-Distro](https://img.shields.io/badge/Linux-Debian%20%7C%20Ubuntu%20%7C%20Arch%20%7C%20Fedora%20%7C%20openSUSE-8b5cf6?style=for-the-badge&logo=linux)](https://github.com/Plumst-37/Winnux)
[![Desktop](https://img.shields.io/badge/Desktop-XFCE%204%20Optimizado-3b82f6?style=for-the-badge)](https://github.com/Plumst-37/Winnux)
[![Windows Apps](https://img.shields.io/badge/Windows%20Apps-Doble%20Clic%20Gráfico-06b6d4?style=for-the-badge&logo=windows)](https://github.com/Plumst-37/Winnux)
[![License](https://img.shields.io/badge/License-GPLv3-blue?style=for-the-badge)](LICENSE)

<br/>

**Winnux** combina la estabilidad y ligereza de **XFCE 4** (preconfigurado con tema oscuro moderno, iconos Papirus, Whisker Menu, barra inferior elegante y bajo consumo de RAM) con ejecución gráfica en doble clic para programas y juegos de Windows (`.exe`, `.msi`, `.bat`, `.lnk`).

</div>

---

## ⚡ Instalación en 1 Línea (Cualquier Linux)

Abre tu terminal, pega este comando y presiona **Enter**:

```bash
curl -fsSL https://raw.githubusercontent.com/Plumst-37/Winnux/main/install.sh | bash
```

Al terminar, **cierra sesión** y elige **`Winnux`** en tu pantalla de inicio de sesión (`SDDM`, `LightDM` o `GDM`). *(El instalador no modifica tu SDDM ni GRUB).*

<details>
<summary><b>📦 Instalación manual con Git</b></summary>

```bash
git clone https://github.com/Plumst-37/Winnux.git Winnux
cd Winnux
chmod +x install.sh
./install.sh
```
</details>

---

## 🐧 Distribuciones Compatibles

| Familia Linux | Gestor | Estado |
| :--- | :---: | :--- |
| **Debian / Ubuntu / Linux Mint / Pop!_OS / Zorin OS** | `apt-get` | ✅ XFCE 4 + Wine/DXVK (`i386` + `amd64`) |
| **Arch Linux / Manjaro / EndeavourOS / CachyOS** | `pacman` | ✅ XFCE 4 + Wine/FAudio/Vulkan |
| **Fedora / Nobara / Ultramarine** | `dnf` | ✅ XFCE 4 + Wine/Vulkan |
| **openSUSE Tumbleweed / Leap** | `zypper` | ✅ XFCE 4 + Wine/Vulkan |

---

## 🧩 Qué Incluye Winnux

- **Escritorio XFCE 4 optimizado:** Barra inferior oscura con **Whisker Menu** (buscador de aplicaciones), lista de ventanas agrupadas, bandeja del sistema, audio PulseAudio/PipeWire, batería, reloj y botón de mostrar escritorio.
- **Gestor de archivos Thunar + Iconos en escritorio:** Arrastra carpetas o usa **Clic derecho → Enviar al escritorio** (`winnux-send-to-desktop`) para crear accesos directos al instante.
- **Configuración nativa completa:** Panel nativo de XFCE (`Win + I`) + panel rápido **Configuración Winnux** (`winnux-settings`) para energía, pantallas, Wi-Fi, Bluetooth, Wine y optimización.
- **Indicador de actualizaciones integrado:** Avisa en la barra cuando hay actualizaciones del sistema o de Winnux (`winnux-updates-status` / `winnux-update`).
- **Programas Windows con Doble Clic (100% Gráfico):**
  - Diálogo minimalista estilo macOS (`GTK3/Cairo RGBA`) con extracción automática del icono del `.exe` (`icoutils`).
  - Selector de versión de Windows (`Win 10 / 7 / XP`) y recuperación gráfica ante errores.
  - Selección automática de GPU o **Wine con GPU dedicada** en Configuración si el sistema detecta una GPU alternativa. GameMode se utiliza para el perfil de juego cuando está disponible.
  - En APT sobre amd64, el instalador prepara Wine y Vulkan de 32 bits mediante i386 e indica los componentes de compatibilidad que no pudo instalar.

---

## Pruebas de rendimiento

El lanzador acepta argumentos después de la ruta del ejecutable. Por ejemplo, con Chocolate Doom y Freedoom:

```bash
bash bin/winnux-win-run --wine -- /ruta/chocolate-doom.exe -iwad 'Z:/ruta/freedoom2.wad' -window -width 1280 -height 720 -nosound -nogui -timedemo demo1
```

Añade `--dedicated` antes de `--` para comparar la GPU alternativa con la selección automática. Para evaluar estabilidad y comparar con Windows, repite en el mismo juego, versión, resolución y escena, y registra los FPS medios y los tiempos de fotograma p95 y p99. Repite también en equipos con GPU integrada, dedicada e híbrida y en aplicaciones de 32 y 64 bits.

Para calcular los tiempos en milisegundos, genera un CSV por partida y proceso. Usa el archivo detallado de MangoHud con `log_interval=0` en Linux o una captura del juego con la columna `MsBetweenPresents` en PresentMon para Windows.

```bash
python3 tools/winnux-frametimes.py linux.csv windows.csv
```

Valores p95 y p99 más altos indican que los fotogramas lentos tardaron más, aunque el promedio de FPS sea alto. Mide sin descargas en segundo plano y con la misma configuración de energía, controlador y sincronización en cada repetición.

## ⌨️ Atajos de Teclado

| Atajo | Acción |
| :--- | :--- |
| `Win + D` | Mostrar u ocultar escritorio |
| `Win + E` | Abrir gestor de archivos (**Thunar**) |
| `Win + R` / `Win + Espacio` | Abrir buscador de aplicaciones (**Whisker Menu**) |
| `Win + I` | Abrir **Configuración** |
| `Ctrl + Shift + Esc` | Administrador de tareas |
| `Win + Flechas` | Acoplar, maximizar o minimizar ventanas |
| `Win + L` | Bloquear pantalla |
| `Print` / `Win + Shift + S` | Captura completa / de área |
| `Alt + F4` | Cerrar ventana |

---

## 🗑️ Desinstalación

```bash
./uninstall.sh
```
