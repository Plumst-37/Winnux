# 🎬 Winnux — Kit de Producción Video TikTok

## Archivos generados

| Archivo | Descripción |
|---------|-------------|
| `SCRIPT_VIDEO_TIKTOK.md` | Guion completo, tiempos, locución, comandos ffmpeg, checklist |
| `bin/record-tiktok.sh` | Script grabación automatizada (ffmpeg + crop vertical) |
| `bin/teleprompter-tiktok.py` | Teleprompter sincronizado para locución |
| `config/obs-winnux-tiktok.json` | Perfil OBS Studio listo para importar |

---

## Uso rápido

### 1. Grabar (opción A: ffmpeg directo)
```bash
cd /home/plumst/Documentos/Win/Winnux
./bin/record-tiktok.sh record
# O con duración personalizada:
./bin/record-tiktok.sh -d 90 record
```

### 2. Grabar (opción B: OBS Studio)
```bash
# En OBS: Archivo → Importar perfil → config/obs-winnux-tiktok.json
# Atajo: Ctrl+Shift+R para iniciar/parar
```

### 3. Teleprompter para locución
```bash
python3 bin/teleprompter-tiktok.py
# Presiona ENTER, cuenta 3s, lee sincronizado
```

### 4. Exportar versión final TikTok (tras editar en Kdenlive/DaVinci/CapCut)
```bash
./bin/record-tiktok.sh export "/ruta/tu_video_editado.mp4"
# Genera: Video_Winnux_TikTok_Oficial_YYYYMMDD.mp4 en carpeta TikTok
```

---

## Flujo recomendado (30 min total)

1. **Preparar** (5 min): Logout → Login sesión Winnux, abre apps demo
2. **Grabar clips sueltos** (10 min): OBS + atajos, una toma por sección del guion
3. **Editar** (10 min): Kdenlive → timeline 60s, textos estilo TikTok, música synthwave
4. **Exportar + Subir** (5 min): Script export + TikTok Studio

---

## Assets listos para B-roll

| Asset | Ubicación | Uso |
|-------|-----------|-----|
| Logo hero | `assets/winnux-hero.svg` | Intro/outro animado |
| Features grid | `assets/winnux-features.svg` | Sección compatibilidad |
| Centro Control | `config/qml/ControlCenter.qml` | Captura UI settings |
| Código win-run | `bin/winnux-win-run` | Demo "bajo el capó" |
| Benchmarks | `tools/winnux-frametimes.py` | Gráficas FPS reales |

---

## Directorio de salida
```
/home/plumst/Documentos/Win/Produccion de video/03_EXPORTACIONES_LISTAS/TikTok/Videos/
├── Winnux_TikTok_Raw_YYYYMMDD_HHMMSS.mp4     # Grabación bruta
├── Video_Winnux_TikTok_Oficial_YYYYMMDD.mp4  # Final exportado
└── (tus ediciones intermedias)
```

---

## Estilo visual Winnux (para editor)

```css
/* Colores Dark */
--bg: #1E1E2E;
--accent: #38BDF8;    /* sky-400 */
--success: #10B981;   /* emerald-500 */
--warn: #F59E0B;      /* amber-500 */
--text: #FFFFFF;
--text-dim: #E0E0E0;
--font: "JetBrains Mono", "Inter", sans-serif;

/* Textos TikTok: entrada slide-up 0.3s, salida fade 0.2s */
/* Música: synthwave 120-130 BPM, sin copyright (YouTube Audio Library / StreamBeats) */
```

---

## Checklist publicación

- [ ] 55–60s exactos
- [ ] 1080×1920, 30fps, < 50 MB
- [ ] Subtítulos quemados (ES) + .srt
- [ ] Miniatura 1080×1920 (logo + "Winnux" + flecha)
- [ ] Descripción + hashtags: `#Linux #Wine #Gaming #Winnux #OpenSource #DXVK`
- [ ] Link en bio: `github.com/Plumst-37/Winnux`
- [ ] Responder comentarios primeros 30 min

---

*Generado automáticamente para Winnux — listo para producir.*