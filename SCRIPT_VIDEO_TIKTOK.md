# 🎬 Guion y Guía de Grabación — Video TikTok Winnux

**Duración objetivo:** 55–60 segundos | **Formato:** 1080×1920 (9:16) | **FPS:** 30/60

---

## 📋 ESTRUCTURA DEL VIDEO (60s)

| Tiempo | Sección | Acción Visual | Audio / Locución |
|--------|---------|---------------|------------------|
| 0–3s | **Hook** | Pantalla negra → Logo Tux animado → "Winnux" aparece con glitch | 🎵 Beat fuerte + "¿Ejecutar .exe en Linux con doble clic?" |
| 3–8s | **Problema** | Usuario intenta abrir .exe → Error "no se puede abrir" | "Windows apps en Linux... suele ser dolor de cabeza" |
| 8–15s | **Solución** | Instalación 1 línea (`curl ... | bash`) → Reinicio → Sesión Winnux | "Winnux: una línea, 300 MB RAM, .exe nativo" |
| 15–25s | **Demo: Doble clic** | Explorador → `Juego.exe` → Splash "Analizando..." → Perfil DXVK → Juego corriendo | "Doble clic. Perfil automático. DXVK/VKD3D. GPU dedicada." |
| 25–35s | **Centro de Control QML** | Abre `Win+I` → Pestaña "Apps Windows" → Lista juegos registrados | "Centro de control: perfiles, dependencias, GPU, todo visual" |
| 35–45s | **Rendimiento** | MangoHud en esquina: FPS 87, p99 19ms (Heaven 4.0) | "87 FPS en MX130. Cero tirones con GameMode." |
| 45–52s | **Compatibilidad** | Grid rápido: Steam, Epic, GOG, Office, Photoshop, juegos anti-cheat (⚠️) | "38+ perfiles. Anti-cheat = aviso previo. Office/Adobe OK." |
| 52–58s | **Instalación** | Terminal: `./install.sh` → ✅ → Logout → Login Winnux | "Una línea. Debian/Arch/Fedora/openSUSE. GPLv3." |
| 58–60s | **CTA** | Logo + QR GitHub + "Winnux" + @plumst_37 | "Link en bio. Forkea. Juega. 🐧🪟" |

---

## 🎙️ LOCUCIÓN SUGERIDA (Texto a leer)

> "¿Ejecutar .exe en Linux con doble clic? Windows apps en Linux suele ser dolor de cabeza. Winnux: una línea, 300 megas de RAM, .exe nativo. Doble clic. Perfil automático. DXVK, VKD3D, GPU dedicada. Centro de control: perfiles, dependencias, GPU, todo visual. 87 FPS en una MX130. Cero tirones con GameMode. 38 perfiles. Anti-cheat te avisa antes. Office, Adobe, Steam, Epic — todo corre. Una línea. Debian, Arch, Fedora, openSUSE. Código abierto. Link en bio. Forkea. Juega."

---

## 🖥️ PREPARACIÓN DE ESCRITORIO PARA GRABAR

```bash
# 1. Sesión limpia Winnux (logout/login si estás en otra)
# 2. Resolución de grabación: 1080x1920 (vertical) — usa monitor rotado o crop
# 3. Ocultar barra Polybar temporalmente para clips limpios:
pkill polybar  # volver a levantar tras grabar

# 4. Apps abiertas y listas para demo:
#    - Thunar (GNOME Files) en ~/Descargas con 2-3 .exe de prueba
#    - Centro de Control: Win+I → pestaña "Apps de Windows"
#    - MangoHud listo: MANGOHUD=1 MANGOHUD_CONFIG=fps,frametime,gpu_temp,vram ./juego.exe
#    - Terminal con install.sh visible
```

### Archivos .exe de prueba recomendados (pequeños, sin instalador):
- `tools/test-winnux-compat.py` → compilar mini-ejecutable Windows con `mingw-w64`
- `Chocolate Doom` (DOOM shareware, ~3 MB, D3D9)
- `UNIGINE Heaven 4.0` benchmark (para FPS)

---

## 📹 GRABACIÓN CON FFMPEG (Pantalla completa → crop vertical)

### Opción A: Monitor vertical (1080×1920 nativo)
```bash
# Graba directo 60s, codifica H.264 alto bitrate para edición
ffmpeg -f x11grab -video_size 1080x1920 -framerate 60 \
  -i :0.0 -c:v libx264 -preset ultrafast -crf 18 \
  -pix_fmt yuv420p -t 65 \
  "/home/plumst/Documentos/Win/Produccion de video/03_EXPORTACIONES_LISTAS/TikTok/Videos/Winnux_TikTok_Raw_$(date +%Y%m%d_%H%M%S).mp4"
```

### Opción B: Monitor horizontal (1920×1080) → crop centro 1080×1920
```bash
ffmpeg -f x11grab -video_size 1920x1080 -framerate 60 \
  -i :0.0 -vf "crop=1080:1920:(1920-1080)/2:0" \
  -c:v libx264 -preset ultrafast -crf 18 -pix_fmt yuv420p -t 65 \
  "/home/plumst/Documentos/Win/Produccion de video/03_EXPORTACIONES_LISTAS/TikTok/Videos/Winnux_TikTok_Raw_$(date +%Y%m%d_%H%M%S).mp4"
```

### Opción C: OBS Studio (recomendado para control total)
1. **Escena "Winnux Vertical"** → Canvas 1080×1920
2. Fuente: "Captura de pantalla (XSHM)" → crop a zona central
3. **Atajos:** `Ctrl+Shift+R` = iniciar/parar
4. Graba clips sueltos por sección (Hook, Demo, Centro, FPS, CTA) → une en editor

---

## ✂️ EDICIÓN RÁPIDA (Kdenlive / DaVinci / CapCut Desktop)

### Timeline sugerido (60s exactos):

```
V1: ████████████████████████████████████████████████████████████ (Video principal)
A1: ████████████████████████████████████████████████████████████ (Música: synthwave 120-130 BPM, sin copyright)
A2: ██████░░░████████████████░░░████████████████░░░████████████ (Locución: gaps en transiciones)
T1: ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░ (Textos: estilo TikTok, entrada/salida 0.3s)
```

**Textos clave (T1):**
- 0–3s: **"¿.exe en Linux con doble clic?"** (grande, centro, rebote)
- 8s: **"1 línea · 300 MB RAM"** (esquina sup. izq)
- 15s: **"Perfil automático · DXVK/VKD3D"** (aparece sobre splash)
- 25s: **"Centro QML · Win+I"** (flecha apuntando a menú)
- 35s: **"87 FPS · p99 19ms · MX130"** (sobre MangoHud)
- 45s: **"38+ perfiles · Anti-cheat avisa"** (grid 3×3 apps)
- 52s: **"curl ... | bash · GPLv3"** (terminal)
- 58s: **@plumst_37 · GitHub.com/Plumst-37/Winnux** (QR + handle)

---

## 🎨 PALETA Y ESTILO (Consistente con Winnux)

| Elemento | Color (Dark) | Color (Light) |
|----------|--------------|---------------|
| Fondo textos | `#1E1E2E` (base) | `#F5F5F5` |
| Acento principal | `#38BDF8` (sky-400) | `#0EA5E9` |
| Acento éxito | `#10B981` (emerald-500) | `#059669` |
| Alerta anti-cheat | `#F59E0B` (amber-500) | `#D97706` |
| Texto principal | `#FFFFFF` / `#E0E0E0` | `#1E1E2E` / `#333333` |
| Fuente | **JetBrains Mono** / **Inter** | misma |

---

## 📦 EXPORTACIÓN FINAL TIKTOK

```bash
# Desde editor → exportar 1080x1920, 30fps, H.264 High Profile, 8-12 Mbps
# Nombre final:
# Video_Winnux_TikTok_Oficial_$(date +%Y%m%d).mp4

ffmpeg -i input_editado.mp4 \
  -vf "scale=1080:1920:force_original_aspect_ratio=decrease,pad=1080:1920:(ow-iw)/2:(oh-ih)/2:color=#1E1E2E" \
  -c:v libx264 -profile:v high -level 4.1 -preset slow -crf 20 -maxrate 12M -bufsize 24M \
  -c:a aac -b:a 128k -ar 44100 -movflags +faststart \
  "/home/plumst/Documentos/Win/Produccion de video/03_EXPORTACIONES_LISTAS/TikTok/Videos/Video_Winnux_TikTok_Oficial_$(date +%Y%m%d).mp4"
```

---

## ✅ CHECKLIST PRE-PUBLICACIÓN

- [ ] Video 55–60s exactos
- [ ] 1080×1920, 30fps, < 50 MB
- [ ] Subtítulos quemados (español) + archivo .srt aparte
- [ ] Miniatura vertical (1080×1920) con logo + "Winnux" + flecha
- [ ] Descripción: "#Linux #Wine #Gaming #Winnux #OpenSource #DXVK"
- [ ] Hashtags: `#Linux #Wine #GamingEnLinux #Winnux #OpenSource #DXVK #VKD3D #PCGaming`
- [ ] Enlace en bio: `github.com/Plumst-37/Winnux`
- [ ] Responder comentarios primeros 30 min

---

## 🔗 ARCHIVOS DEL PROYECTO PARA B-ROLL

| Archivo | Uso en video |
|---------|--------------|
| `assets/winnux-hero.svg` | Logo animado intro/outro |
| `assets/winnux-features.svg` | Grid características 35–45s |
| `config/qml/ControlCenter.qml` | Captura UI centro control |
| `bin/winnux-win-run` | Demo doble clic (código) |
| `bin/winnux-compat-check` | Explicación 38 perfiles |
| `tools/winnux-frametimes.py` | Gráficas FPS / frametime |
| `install.sh` | Terminal instalación |

---

*Guion generado para Winnux — listo para grabar y editar en una sesión.*