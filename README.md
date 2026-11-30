<div align="center">

# ✨ Winnux — Entorno de Escritorio Linux Moderno y Ultraligero
### *Diseño estilo macOS (Openbox + Picom + Polybar + Plank + Nemo) con soporte gráfico nativo Winnux para aplicaciones Windows*

[![Multi-Distro](https://img.shields.io/badge/Linux-Debian%20%7C%20Ubuntu%20%7C%20Arch%20%7C%20Fedora%20%7C%20openSUSE-8b5cf6?style=for-the-badge&logo=linux)](https://github.com/Plumst-37/Winnux)
[![Desktop](https://img.shields.io/badge/Desktop-Openbox%20%2B%20Polybar%20%2B%20Plank-a855f7?style=for-the-badge)](https://github.com/Plumst-37/Winnux)
[![Windows Apps](https://img.shields.io/badge/Winnux-Doble%20Clic%20Gráfico-06b6d4?style=for-the-badge&logo=windows)](https://github.com/Plumst-37/Winnux)
[![License](https://img.shields.io/badge/License-GPLv3-blue?style=for-the-badge)](LICENSE)

<br/>

**Winnux** es un entorno de escritorio Linux completo, rápido y de muy bajo consumo, diseñado para que cualquier usuario pueda trabajar, navegar y ejecutar programas de Windows sin complicaciones ni configuraciones manuales.

</div>

---

## 📸 Capturas Reales del Escritorio

### Escritorio Principal (Polybar + Dock Plank Cristal)
![Escritorio Winnux](assets/screenshots/desktop-dark.png)

### Launchpad y Spotlight
<table>
  <tr>
    <td align="center"><b>Launchpad (Super / Dock)</b></td>
    <td align="center"><b>Spotlight (Super + Espacio)</b></td>
  </tr>
  <tr>
    <td><img src="assets/screenshots/launchpad.png" alt="Launchpad Winnux" width="100%"/></td>
    <td><img src="assets/screenshots/spotlight.png" alt="Spotlight Winnux" width="100%"/></td>
  </tr>
</table>

### Centro de Acción, Notificaciones y Lanzador `.exe` estilo macOS
<table>
  <tr>
    <td align="center"><b>Centro de Acción (QML + Perfiles de Energía)</b></td>
    <td align="center"><b>Lanzador `.exe` Minimalista (GTK3/Cairo)</b></td>
  </tr>
  <tr>
    <td><img src="assets/screenshots/control-center.png" alt="Centro de Acción Winnux" width="100%"/></td>
    <td><img src="assets/screenshots/exe-loader.png" alt="Lanzador .exe Winnux" width="100%"/></td>
  </tr>
</table>

---

## ⚡ Instalación en 1 Línea (Cualquier Linux)

Abre tu terminal, pega este comando y presiona **Enter**:

```bash
curl -fsSL https://raw.githubusercontent.com/Plumst-37/Winnux/main/install.sh | bash
```

Al terminar, **cierra sesión** y elige **`Winnux`** en tu pantalla de inicio de sesión (`SDDM`, `LightDM` o `GDM`).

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

El instalador detecta automáticamente tu distribución e instala todos los paquetes gráficos, fuentes, audio y librerías de compatibilidad:

| Familia Linux | Gestor | Estado |
| :--- | :---: | :--- |
| **Debian / Ubuntu / Linux Mint / Pop!_OS / Zorin OS** | `apt-get` | ✅ Soporte completo (`i386` + `amd64`) |
| **Arch Linux / Manjaro / EndeavourOS / CachyOS** | `pacman` | ✅ Soporte completo (`polkit`, `faudio`, `vulkan`) |
| **Fedora / Nobara / Ultramarine** | `dnf` | ✅ Soporte completo (`grub2`, `polkit`, `wine`) |
| **openSUSE Tumbleweed / Leap** | `zypper` | ✅ Soporte completo |

---

## 🧩 Qué Incluye Winnux

- **Gestor de ventanas (`Openbox`):** Botones semáforo estilo macOS a la izquierda, temas `Winnux-Dark` y `Winnux-Light`, acoplamiento rápido de ventanas y escritorios virtuales.
- **Barra superior (`Polybar`):** Menú de aplicaciones, indicadores de escritorio, ventana activa, batería, Wi-Fi, Bluetooth, búsqueda Spotlight, reloj y menú de apagado.
- **Dock inferior (`Plank`):** Tema cristal `Winnux-Glass` con zoom suave, ocultamiento inteligente y accesos directos configurados automáticamente según tu navegador instalado.
- **Centro de Acción (`ControlCenter.qml` / `winnux-control`):** Control rápido de Wi-Fi, Bluetooth, Modo Avión, Luz Nocturna, volumen, brillo, perfiles de energía (**Ahorro / Equilibrado / Rendimiento**) y panel de notificaciones (`Dunst`).
- **Historial de Portapapeles (`winnux-clipboard` / `winnux-clipd`):** Acceso rápido al historial de texto copiado.
- **Compositor inteligente (`Picom`):** Transparencias, sombras y esquinas redondeadas con respaldo automático (`glx` → `xrender`) y **Modo Ultra-Ligero** para equipos con pocos recursos.
- **Gestor de archivos (`Nemo`) + Iconos (`Papirus`):** Interfaz limpia preconfigurada.
- **Programas Windows con Doble Clic (100% Gráfico + Auto-Calibración):** Al hacer doble clic en `.exe`, `.msi`, `.bat` o `.lnk`, muestra un diálogo minimalista estilo macOS (`GTK3/Cairo` con extracción de icono del `.exe`), selector gráfico de versión de Windows (`Windows 10` / `Windows 7` / `Windows XP`), auto-calibración multi-CPU/multi-GPU (`Fsync`/`Esync`, `DXVK`, `NVIDIA`/`AMD`/`Intel`) y recuperación gráfica ante errores sin mostrar consolas.
- **Pantalla de Inicio y Arranque:** Temas integrados para **SDDM (`Winnux-Login`)** y **GRUB (`Winnux-GRUB`)**.

---

## ⌨️ Atajos de Teclado

| Atajo | Acción |
| :--- | :--- |
| `Super` (toque) | Abrir **Launchpad** (todas las aplicaciones) |
| `Super + Espacio` o `Alt + Espacio` | Abrir **Spotlight** (buscar apps, ventanas o comandos) |
| `Super + Enter` | Abrir Terminal |
| `Super + E` | Abrir Archivos (**Nemo**) |
| `Super + Q` o `Alt + F4` | Cerrar ventana |
| `Super + M` | Maximizar / restaurar ventana |
| `Super + H` | Minimizar ventana |
| `Super + Flecha Izq / Der` | Acoplar ventana a mitad de pantalla |
| `Super + 1..4` | Cambiar de escritorio virtual |
| `Super + Shift + 3` o `Print` | Captura de pantalla completa |
| `Super + Shift + 4` | Captura de área seleccionada |
| `Super + L` | Bloquear pantalla |
| `Super + Esc` | Menú de apagado / cerrar sesión |

---

## 📂 Estructura del Proyecto

```text
├── install.sh          # Instalador universal multi-distro (local o vía curl)
├── uninstall.sh        # Desinstalador limpio
├── bin/                # Herramientas gráficas (Spotlight, Launchpad, Control, Audio, Wi-Fi, BT, Windows)
├── config/             # Configuraciones de Openbox, Polybar, Picom, Rofi y Dunst
├── session/            # Sesión X11 (winnux-session y winnux.desktop)
├── themes/             # Temas Winnux-Dark, Winnux-Light, Plank Winnux-Glass, SDDM y GRUB
├── wallpapers/         # Fondos de pantalla y generador PNG integrado
└── assets/screenshots/ # Capturas reales del entorno
```

## 🗑️ Desinstalación

```bash
./uninstall.sh
```
