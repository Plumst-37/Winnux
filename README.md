<div align="center">

<a href="https://plumst-37.github.io/Winnux/">
  <img src="assets/winnux-hero.svg" alt="Winnux (Winnex) — Entorno Linux Ligero con Apps Windows" width="100%"/>
</a>

<br/><br/>

[![Web Oficial](https://img.shields.io/badge/Web%20Oficial-plumst--37.github.io%2FWinnux-38BDF8?style=for-the-badge)](https://plumst-37.github.io/Winnux/)
[![Desktop](https://img.shields.io/badge/XFCE%204.20-Polybar%20%2B%20Plank-6366F1?style=for-the-badge)](https://github.com/Plumst-37/Winnux)
[![Windows Apps](https://img.shields.io/badge/.EXE%20%2F%20.MSI-DXVK%20%2B%20VKD3D-10B981?style=for-the-badge&logo=windows&logoColor=white)](https://github.com/Plumst-37/Winnux)
[![License](https://img.shields.io/badge/GPLv3-Open%20Source-0EA5E9?style=for-the-badge)](LICENSE)

<br/>

**Winnux** *(Winnex)* convierte cualquier Linux en un escritorio **ultraligero (~256–380 MB RAM)** listo para **ejecutar programas y juegos `.exe` / `.msi` con doble clic**, escáner PE previo y Centro de Acción QML.

</div>

<br/>

<div align="center">
  <img src="assets/winnux-features.svg" alt="Características de Winnux" width="100%"/>
</div>

---

## ⚡ Instalación en 1 Línea

```bash
curl -fsSL https://raw.githubusercontent.com/Plumst-37/Winnux/main/install.sh | bash
```

> Al finalizar, cierra sesión y entra en **`Winnux`** (o `XFCE`). *No modifica SDDM ni GRUB.*

<details>
<summary><b>📦 Instalación manual / Distribuciones compatibles</b></summary>

```bash
git clone https://github.com/Plumst-37/Winnux.git Winnux && cd Winnux && ./install.sh
```

| Distro | Gestor | Soporte |
| :--- | :---: | :--- |
| **Debian / Ubuntu / Mint / Pop!_OS / Zorin** | `apt-get` | ✅ XFCE 4.20 + GNOME Files + Wine/DXVK (`i386` + `amd64`) |
| **Arch / Manjaro / EndeavourOS / CachyOS** | `pacman` | ✅ XFCE 4.20 + Wine/Vulkan |
| **Fedora / Nobara / Ultramarine** | `dnf` | ✅ XFCE 4.20 + Wine/Vulkan |
| **openSUSE Tumbleweed / Leap** | `zypper` | ✅ XFCE 4.20 + Wine/Vulkan |

</details>

---

## 🏗️ Cómo Funciona

```mermaid
flowchart LR
    A["Doble clic .EXE / .MSI"] --> B["winnux-win-run"]
    B --> C["winnux-compat-check\n(38+ Perfiles + Escáner PE)"]
    C --> D{"¿Anti-Cheat o\nFalta Runtime?"}
    D -- "Alerta previa" --> E["Aviso antes de instalar"]
    D -- "Listo / 1-Clic" --> F["winnux-win-register\n(Win 10/7/XP + Deps)"]
    F --> G["Wine + DXVK / VKD3D\n+ GPU Dedicada + GameMode"]
```

---

## 📊 Rendimiento Real (FPS y Frametimes)

### Escena 3D Direct3D 11 (`UNIGINE Heaven 4.0`)

| GPU y Motor | Resolución | FPS Medios | p99 | Peor Fotograma |
| :--- | :---: | ---: | ---: | ---: |
| **NVIDIA MX130 · DXVK** | 1280 × 720 | **87,3** | **19,0 ms** | 46,9 ms |
| NVIDIA MX130 · WineD3D | 1280 × 720 | 44,1 | 49,4 ms | 76,6 ms |
| **Intel UHD 620 · DXVK** | 960 × 540 | **50,2** | **39,9 ms** | 50,2 ms |
| Intel UHD 620 · DXVK | 1280 × 720 | 34,3 | 86,1 ms | 112,7 ms |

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
| Programa (1.ª pasada) | 52,5 | 74,0 ms | 21 de 681 |
| Programa (2.ª pasada) | 47,5 | 65,7 ms | 44 de 616 |

<details>
<summary><b>🛠️ Comparar FPS contra Windows o medir motores (MangoHud / PresentMon)</b></summary>

```bash
# Comparar captura Linux (MangoHud) vs Windows (PresentMon)
python3 tools/winnux-frametimes.py --compare-windows linux.csv windows.csv

# Lanzar prueba guiada de motor desde el perfil del juego:
# Perfil → "Medir y elegir el motor…" (Mayús Izq + F2 · 20s)
```

</details>

---

## ⌨️ Atajos Rápidos

| Atajo | Acción |
| :--- | :--- |
| `Win` | Abrir menú de aplicaciones |
| `Win + E` | Explorador de archivos (**GNOME Files**) |
| `Win + D` | Mostrar / ocultar escritorio |
| `Win + Flechas` | Acoplar, maximizar o minimizar ventanas |
| `Win + I` | Configuración del sistema |
| `Ctrl + Shift + Esc` | Administrador de tareas |
| `Win + Shift + S` | Captura de pantalla por área |
| `Win + L` | Bloquear pantalla |

---

## 🗑️ Desinstalación

```bash
./uninstall.sh
```
