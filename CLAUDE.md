# Winnux — Guía de Diseño y Ahorro de Tokens

Entorno de escritorio Linux (Openbox + Polybar + Plank + Rofi + Picom + QML/GTK3).

## Mapa Rápido de Archivos (no explores `wallpapers/`, `config/icons/`, `assets/`, `LICENSE` salvo que se pida)
- **Barra superior:** `config/polybar/config.ini`, `colors-dark.ini`, `colors-light.ini`, `launch.sh`
- **Dock:** `themes/plank/Winnux-Glass/`
- **Centro de control (QML):** `config/qml/ControlCenter.qml` y `bin/winnux-control`
- **Menús / Buscadores (Rofi):** `config/rofi/{spotlight,launchpad,control,menu,colors-dark,colors-light}.rasi`
- **Estilos GTK y Ventanas:** `config/gtk-3.0/{gtk,start-menu}.css`, `config/openbox/{rc,menu}.xml`, `themes/Winnux-{Dark,Light}/openbox-3/`
- **Compositor y Notificaciones:** `config/picom/picom.conf`, `config/dunst/dunstrc`
- **Utilidades y Sesión:** `bin/winnux-*` (`winnux-theme`, `winnux-settings`, `winnux-audio`, `winnux-wifi`, `winnux-power`, etc.), `session/winnux-session`, `install.sh`

## Criterio de Diseño Gráfico
- Mantén estética moderna tipo glass/macOS-Windows limpia: jerarquía visual clara, cero ruido visual, espaciado uniforme (`4px`/`8px`/`12px`), radios coherentes y contraste legible tanto en `Winnux-Dark` como en `Winnux-Light`.
- Reutiliza las variables de color de `colors-dark.ini` / `colors-light.ini` / `.rasi` / `gtk.css`; mantén paridad entre tema oscuro y claro si modificas colores.
- Verifica sintaxis (`python3 -m py_compile` en scripts Python, `bash -n` en scripts shell) tras editar, y recuerda indicar si requiere recargar Polybar/Picom/Openbox o re-ejecutar `./install.sh`.

## Reglas de Ahorro de Tokens
- Ve directo al archivo del mapa usando `Grep` o `Read` con rango de líneas (`offset`/`limit`); nunca leas archivos completos grandes sin necesidad.
- Haz ediciones puntuales (`Edit`) en lugar de reescribir archivos enteros.
- Responde en español, directo y conciso.
