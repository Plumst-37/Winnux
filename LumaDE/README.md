# LumaDE — Entorno de escritorio ligero estilo macOS

**LumaDE** es un entorno de escritorio modular, elegante y de muy bajo consumo diseñado para funcionar fluido tanto en PCs modernas como en equipos de bajos recursos o sin aceleración 3D avanzada.

## Componentes
- **Gestor de ventanas:** Openbox (con botones semáforo estilo macOS a la izquierda)
- **Barra superior:** Polybar (menú, escritorios, ventana activa, reloj, audio, batería, bandeja)
- **Dock inferior:** Plank (centrado, con zoom y ocultamiento inteligente)
- **Spotlight (Lanzador):** Rofi
- **Compositor:** Picom (esquinas redondeadas y sombras suaves, con fallback automático a `xrender` o modo ultra-ligero)
- **Notificaciones:** Dunst
- **Gestor de archivos:** Nemo + iconos Papirus

## Atajos de teclado principales
| Atajo | Acción |
| :--- | :--- |
| `Super + Espacio` o `Alt + Espacio` | Abrir **Spotlight** (buscar apps, ventanas o comandos) |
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

## Instalación en cualquier PC (Debian / Ubuntu)
```bash
chmod +x install.sh
./install.sh
```
Luego cierra sesión y selecciona **LumaDE** en tu pantalla de inicio de sesión.

## Cambiar tema o activar Modo Ultra-Ligero
Haz clic en el icono de paleta (``) en la barra superior o ejecuta `luma-theme` en Spotlight/Terminal para alternar entre **Modo Oscuro**, **Modo Claro** o **desactivar efectos visuales**.
