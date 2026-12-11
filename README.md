<div align="center">

<a href="https://plumst-37.github.io/Winnux/">
  <img src="assets/winnux-hero.svg" alt="Winnux (Winnex) - Entorno Linux Ligero con Apps Windows" width="100%"/>
</a>

<br/><br/>

[![Web Oficial](https://img.shields.io/badge/Web%20Oficial-plumst--37.github.io%2FWinnux-38BDF8?style=for-the-badge)](https://plumst-37.github.io/Winnux/)
[![Desktop](https://img.shields.io/badge/XFCE%204-WhiteSur%20%2B%20Plank-6366F1?style=for-the-badge)](https://github.com/Plumst-37/Winnux)
[![Windows Apps](https://img.shields.io/badge/.EXE%20%2F%20.MSI-DXVK%20%2B%20VKD3D-10B981?style=for-the-badge&logo=windows&logoColor=white)](https://github.com/Plumst-37/Winnux)
[![License](https://img.shields.io/badge/GPLv3-Open%20Source-0EA5E9?style=for-the-badge)](LICENSE)
[![Release](https://img.shields.io/github/v/release/Plumst-37/Winnux?style=for-the-badge)](https://github.com/Plumst-37/Winnux/releases)
[![Stars](https://img.shields.io/github/stars/Plumst-37/Winnux?style=for-the-badge)](https://github.com/Plumst-37/Winnux/stargazers)

<br/>

**Winnux** *(Winnex)* convierte tu escritorio Linux en un entorno **XFCE 4 ligero con estética WhiteSur + Plank** listo para **ejecutar programas y juegos `.exe` / `.msi` con doble clic**, escáner PE previo, perfiles por juego y Centro de Control QML.
</div>

<!-- SEO Meta Tags for GitHub README rendering -->
<meta name="description" content="Winnux (Winnex) - Entorno Linux ultraligero (~256-380 MB RAM) para ejecutar programas y juegos Windows (.exe/.msi) con doble clic. Incluye DXVK, VKD3D, GameMode, Proton-GE, perfiles termicos y 38+ perfiles de juegos verificados.">
<meta name="keywords" content="Winnux, Linux, Windows, Wine, DXVK, VKD3D, gaming, Proton, Steam, ejecutables, exe, msi, ultraligero, XFCE">
<meta property="og:title" content="Winnux - Windows Apps & Games on Linux">
<meta property="og:description" content="Ejecuta programas y juegos Windows (.exe/.msi) en Linux con doble clic. Ultraligero, 38+ perfiles verificados, DXVK/VKD3D, Proton-GE, thermal profiles.">
<meta property="og:type" content="website">
<meta property="og:url" content="https://github.com/Plumst-37/Winnux">
<meta property="og:image" content="https://raw.githubusercontent.com/Plumst-37/Winnux/main/assets/winnux-hero.svg">
<meta name="twitter:card" content="summary_large_image">
<meta name="twitter:title" content="Winnux - Windows Apps & Games on Linux">
<meta name="twitter:description" content="Ejecuta programas y juegos Windows en Linux con doble clic. Ultraligero, gaming optimizado.">
<meta name="twitter:image" content="https://raw.githubusercontent.com/Plumst-37/Winnux/main/assets/winnux-hero.svg">

<br/>

<div align="center">
  <img src="assets/winnux-features.svg" alt="Caracteristicas de Winnux" width="100%"/>
</div>

---

## ⚡ Instalacion en 1 Linea

```bash
curl -fsSL https://raw.githubusercontent.com/Plumst-37/Winnux/main/install.sh | bash
```

> Al finalizar, cierra sesion y entra en **`Winnux`** (o `XFCE`). *No modifica SDDM ni GRUB.*

<details>
<summary><b>📦 Instalacion manual / Distribuciones compatibles</b></summary>

```bash
git clone https://github.com/Plumst-37/Winnux.git Winnux && cd Winnux && ./install.sh
```

| Distro | Gestor | Estado |
| :--- | :---: | :--- |
| **Debian 13 (Trixie)** | `apt-get` | ✅ Validada (XFCE 4 + Wine/DXVK `i386`/`amd64` + pruebas automatizadas) |
| **Ubuntu / Mint / Pop!_OS / Zorin** | `apt-get` | 🧪 Experimental (flujo `apt-get` compatible, pendiente validación completa en limpio) |
| **Arch / Manjaro / EndeavourOS / CachyOS** | `pacman` | 🧪 Experimental (flujo `pacman` incluido, pendiente validación en vivo) |
| **Fedora / Nobara / Ultramarine** | `dnf` | 🧪 Experimental (flujo `dnf` incluido, pendiente validación en vivo) |
| **openSUSE Tumbleweed / Leap** | `zypper` | 🧪 Experimental (flujo `zypper` incluido, pendiente validación en vivo) |

Opciones del instalador:
- `./install.sh` — Instalación estándar (entorno XFCE 4, binarios `winnux-*`, sesión X11, asociaciones `.exe`/`.msi`, sin modificar servicios globales ni `sysctl`/`udev` del sistema).
- `./install.sh --with-system-tuning` — Incluye ajustes globales opcionales y reversibles (`sysctl`, `udev`, ZRAM, `journald`, servicios).
- `./install.sh --user-only` — Instala únicamente en `$HOME` sin usar `sudo`.
- Actualización / reinstalación: vuelve a ejecutar `./install.sh`; el respaldo original previo a Winnux se conserva intacto.

</details>

---

## 🏗️ Como Funciona

Al abrir por primera vez el ejecutable de un juego reconocido, Winnux elige el perfil de Windows, el motor grafico y la preferencia de GPU, guarda los ajustes y continua el inicio. Para cambiar una eleccion, abre **Configuracion de Winnux → Apps de Windows → Elegir archivo**.

Desde **Inicio → Programas de Windows** puedes abrir un instalador EXE o MSI, volver a un programa registrado o usar los accesos que un instalador cree en el menu Inicio de Wine. Para abrir documentos locales, selecciona uno o varios en el explorador y elige **Abrir con → Programas de Windows**. Selecciona el EXE que acepta ese formato. Winnux convierte las rutas al formato del prefijo de Wine.

```mermaid
flowchart LR
    A["Doble clic .EXE / .MSI"] --> B["winnux-win-run"]
    B --> C["winnux-compat-check\n(38+ Perfiles + Escaner PE)"]
    C --> D{"¿Anti-Cheat o\nFalta Runtime?"}
    D -- "Alerta previa" --> E["Aviso antes de instalar"]
    D -- "Listo / 1-Clic" --> F["winnux-win-register\n(Win 10/7/XP + Deps)"]
    F --> G["Wine + DXVK / VKD3D\n+ GPU Dedicada + GameMode"]
```

---

## 📊 Rendimiento Real (FPS y Frametimes)

El perfil Juego solicita un maximo de 110 FPS (o el límite elegido por juego en `winnux-win-run`). La comparacion de DXVK y WineD3D usa ese mismo limite (`tools/winnux-frametimes.py`, capturas MangoHud de 20 s). Cuando los promedios difieren hasta un 5 %, Winnux prefiere el motor con menor tiempo de fotograma p99 para reducir los tirones. En WineD3D y Direct3D 12 el limitador requiere MangoHud. *Las cifras de referencia siguientes corresponden a hardware físico (NVIDIA MX130 / Intel UHD 620); en máquinas virtuales sin passthrough Vulkan/GPU el rendimiento será inferior.*

### Escena 3D Direct3D 11 (`UNIGINE Heaven 4.0`)

| GPU y Motor | Resolucion | FPS Medios | p99 | Peor Fotograma |
| :--- | :---: | ---: | ---: | ---: |
| **NVIDIA MX130 · DXVK** | 1280 x 720 | **87,3** | **19,0 ms** | 46,9 ms |
| NVIDIA MX130 · WineD3D | 1280 x 720 | 44,1 | 49,4 ms | 76,6 ms |
| **Intel UHD 620 · DXVK** | 960 x 540 | **50,2** | **39,9 ms** | 50,2 ms |
| Intel UHD 620 · DXVK | 1280 x 720 | 34,3 | 86,1 ms | 112,7 ms |

### Direct3D 9 (`Chocolate Doom 3.1.0` · 720p)

| GPU | Motor | FPS Medios | p99 | Peor Fotograma |
| :--- | :--- | ---: | ---: | ---: |
| **NVIDIA MX130** | **DXVK** | **286** | **22,3 ms** | 63,4 ms |
| NVIDIA MX130 | WineD3D | 178 | 28,8 ms | 67,3 ms |
| **Intel UHD 620** | **DXVK** | **367** | **6,3 ms** | 127,1 ms |
| Intel UHD 620 | WineD3D | 303 | 28,3 ms | 40,6 ms |

### Perfil `Programa` vs `Juego` (GameMode + E/S · Intel UHD 620)

| Perfil | FPS Medios | p99 | Tirones (>50 ms) |
| :--- | ---: | ---: | ---: |
| **Juego (GameMode activo)** | **56,6** | **28,4 ms** | **0 de 734** |
| Programa (1.a pasada) | 52,5 | 74,0 ms | 21 de 681 |
| Programa (2.a pasada) | 47,5 | 65,7 ms | 44 de 616 |

<details>
<summary><b>🛠️ Comparar FPS contra Windows o medir motores (MangoHud / PresentMon)</b></summary>

```bash
# Comparar captura Linux (MangoHud) vs Windows (PresentMon)
python3 tools/winnux-frametimes.py --compare-windows linux.csv windows.csv

# Lanzar prueba guiada de motor desde el perfil del juego:
# Perfil -> "Medir y elegir el motor..." (Mayus Izq + F2 · 20s)
```

</details>

---

## ⌨️ Atajos Rapidos

| Atajo | Accion |
| :--- | :--- |
| `Win` | Abrir menu de aplicaciones |
| `Win + E` | Explorador de archivos (**GNOME Files**) |
| `Win + D` | Mostrar / ocultar escritorio |
| `Win + Flechas` | Acoplar, maximizar o minimizar ventanas |
| `Win + I` | Configuracion del sistema |
| `Ctrl + Shift + Esc` | Administrador de tareas |
| `Win + Shift + S` | Captura de pantalla por area |
| `Win + L` | Bloquear pantalla |

---

## 🙌 Creditos y Proyectos Open Source

Winnux integra y agradece a los siguientes proyectos de codigo abierto:

| Proyecto | Autor / Comunidad | Uso en Winnux |
| :--- | :--- | :--- |
| [**WhiteSur GTK Theme**](https://github.com/vinceliuice/WhiteSur-gtk-theme) | **vinceliuice** | Tema GTK2/3/4, XFWM4, Plank y estética macOS |
| [**WhiteSur Icon Theme**](https://github.com/vinceliuice/WhiteSur-icon-theme) | **vinceliuice** | Paquete completo de iconos y cursores |
| [**WhiteSur Wallpapers**](https://github.com/vinceliuice/WhiteSur-wallpapers) | **vinceliuice** | Fondos oficiales claro y oscuro |
| **XFCE 4 · Plank · Rofi · Picom** | **XFCE / Freedesktop** | Base ligera de escritorio, dock, lanzador y compositor |
| **Wine · DXVK · VKD3D-Proton · GameMode** | **WineHQ / Feral / Valve** | Ejecucion y aceleracion DirectX para apps y juegos `.exe`/`.msi` |
| **PipeWire · GNOME Files · Thunar** | **Freedesktop / Debian** | Audio de baja latencia y gestión de archivos |

---

## 🗑️ Desinstalacion y Recuperacion

```bash
./uninstall.sh             # Restaura respaldos previos y elimina archivos de Winnux
./uninstall.sh --dry-run   # Muestra qué se eliminaría/restauraría sin aplicar cambios
./uninstall.sh --user-only # Revierte solo la configuración en $HOME
```

- El manifiesto y respaldos originales se guardan en `~/.local/state/winnux/manifest.json` (y una copia de `uninstall.sh` en `~/.local/state/winnux/uninstall.sh`).
- Los archivos modificados manualmente por el usuario tras instalar se conservan intactos; los prefijos Wine (`~/.wine`, `~/.local/share/winnux`), juegos y datos personales nunca se eliminan.
- Si `install.sh` falla a mitad, vuelve a ejecutar `./uninstall.sh` (o `~/.local/state/winnux/uninstall.sh`) para revertir los cambios ya registrados.

---

## 🔍 Palabras clave SEO

Winnux, Winnex, Linux, Windows, Wine, DXVK, VKD3D, Proton, Steam, gaming, ejecutables, exe, msi, instaladores, documentos, Word, Excel, PDF, ultraligero, XFCE, GameMode, FSR, CAS, thermal management, competitive gaming, low latency, Proton-GE, anti-cheat, DXVK async, VKD3D multi-queue, pipeline cache, RADV_PERFTEST.