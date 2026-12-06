#!/usr/bin/env bash
# =====================================================================
# record-tiktok.sh — Grabación automatizada para video TikTok Winnux
# Uso: ./record-tiktok.sh [opciones]
# =====================================================================

set -euo pipefail

# Configuración
OUT_DIR="/home/plumst/Documentos/Win/Produccion de video/03_EXPORTACIONES_LISTAS/TikTok/Videos"
DURATION=65          # segundos (5s extra para recortar)
FPS=60
CRF=18               # calidad alta para edición
PRESET="ultrafast"   # velocidad codificación

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log()  { echo -e "${BLUE}[REC]${NC} $*"; }
ok()   { echo -e "${GREEN}[OK]${NC}  $*"; }
warn() { echo -e "${YELLOW}[!]${NC}   $*"; }
err()  { echo -e "${RED}[ERR]${NC} $*"; }

# Detectar geometría de pantalla
detect_geometry() {
  local geom
  geom=$(xrandr --query | grep ' connected' | head -1 | grep -oP '\d+x\d+\+\d+\+\d+')
  if [[ -z "$geom" ]]; then
    geom="1920x1080+0+0"
    warn "No se detectó xrandr, usando fallback: $geom"
  fi
  echo "$geom"
}

# Calcular crop vertical 1080x1920 centrado
calc_crop() {
  local geom="$1"
  local W H X Y
  IFS='x+:' read -r W H X Y <<< "${geom//+/ }"
  # Si ya es vertical (alto > ancho), usar tal cual
  if (( H > W )); then
    echo "1080:1920:0:0"
    return
  fi
  # Horizontal: crop centro
  local crop_w=1080
  local crop_h=1920
  local crop_x=$(( (W - crop_w) / 2 ))
  local crop_y=$(( (H - crop_h) / 2 ))
  # Ajustar si crop_h > H (monitor no tan alto)
  if (( crop_h > H )); then
    crop_h=$H
    crop_w=$(( crop_h * 1080 / 1920 ))
    crop_x=$(( (W - crop_w) / 2 ))
    crop_y=0
    warn "Monitor no alcanza 1920px alto. Crop ajustado: ${crop_w}x${crop_h}"
  fi
  echo "${crop_w}:${crop_h}:${crop_x}:${crop_y}"
}

# Verificar dependencias
check_deps() {
  local missing=()
  for cmd in ffmpeg xrandr; do
    command -v "$cmd" >/dev/null || missing+=("$cmd")
  done
  if (( ${#missing[@]} > 0 )); then
    err "Faltan dependencias: ${missing[*]}"
    exit 1
  fi
}

# Preparar directorio salida
prepare_outdir() {
  mkdir -p "$OUT_DIR"
  if [[ ! -w "$OUT_DIR" ]]; then
    err "Sin permisos de escritura en: $OUT_DIR"
    exit 1
  fi
}

# Grabar
record() {
  local geom crop timestamp outfile
  geom=$(detect_geometry)
  crop=$(calc_crop "$geom")
  timestamp=$(date +%Y%m%d_%H%M%S)
  outfile="${OUT_DIR}/Winnux_TikTok_Raw_${timestamp}.mp4"

  log "Geometría detectada: $geom"
  log "Crop vertical: $crop"
  log "Salida: $outfile"
  log "Duración: ${DURATION}s | FPS: $FPS | CRF: $CRF"
  log "Iniciando en 3 segundos... prepara el escritorio Winnux"
  sleep 3

  # Cuenta regresiva visual (opcional: requiere notify-send)
  for i in 3 2 1; do
    notify-send -t 1000 "Grabando en $i..." "Winnux TikTok" 2>/dev/null || true
    sleep 1
  done

  log "🔴 GRABANDO — Ctrl+C para parar antes de tiempo"

  ffmpeg -y \
    -f x11grab \
    -video_size "${geom%%+*}" \
    -framerate "$FPS" \
    -i ":0.0+${geom#*+}" \
    -vf "crop=$crop,scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920" \
    -c:v libx264 \
    -preset "$PRESET" \
    -crf "$CRF" \
    -pix_fmt yuv420p \
    -t "$DURATION" \
    "$outfile" 2>&1 | tail -5

  local exit_code=${PIPESTATUS[0]}
  if (( exit_code == 0 )); then
    ok "Grabación completada: $outfile"
    ls -lh "$outfile"
  else
    err "ffmpeg salió con código $exit_code"
    exit $exit_code
  fi
}

# Exportar versión final TikTok (desde raw editado)
export_final() {
  local input="$1"
  [[ -f "$input" ]] || { err "Archivo no existe: $input"; exit 1; }
  local timestamp=$(date +%Y%m%d)
  local outfile="${OUT_DIR}/Video_Winnux_TikTok_Oficial_${timestamp}.mp4"

  log "Exportando versión final TikTok: $outfile"

  ffmpeg -y \
    -i "$input" \
    -vf "scale=1080:1920:force_original_aspect_ratio=decrease,pad=1080:1920:(ow-iw)/2:(oh-ih)/2:color=#1E1E2E" \
    -c:v libx264 -profile:v high -level 4.1 -preset slow -crf 20 -maxrate 12M -bufsize 24M \
    -c:a aac -b:a 128k -ar 44100 \
    -movflags +faststart \
    "$outfile"

  ok "Exportación final lista: $outfile"
  ls -lh "$outfile"
}

# Ayuda
usage() {
  cat <<EOF
Uso: $(basename "$0") [comando] [opciones]

Comandos:
  record          Graba 65s pantalla → crop vertical 1080x1920 (por defecto)
  export <file>   Convierte raw editado a versión final TikTok
  help            Muestra esta ayuda

Opciones (antes del comando):
  -d SEGUNDOS     Duración grabación (default: 65)
  -f FPS          Frame rate (default: 60)
  -q CRF          Calidad 0-51 (default: 18, menor = mejor)
  -o DIR          Directorio salida (default: \$OUT_DIR)

Ejemplos:
  $(basename "$0") record
  $(basename "$0") -d 90 record
  $(basename "$0") export "/ruta/Video_editado.mp4"
EOF
}

# Main
main() {
  local cmd="record"
  while (( $# > 0 )); do
    case "$1" in
      -d) DURATION="$2"; shift 2 ;;
      -f) FPS="$2"; shift 2 ;;
      -q) CRF="$2"; shift 2 ;;
      -o) OUT_DIR="$2"; shift 2 ;;
      record|export|help) cmd="$1"; shift; break ;;
      *) err "Opción desconocida: $1"; usage; exit 1 ;;
    esac
  done

  check_deps
  prepare_outdir

  case "$cmd" in
    record) record ;;
    export) export_final "${1:-}" ;;
    help) usage ;;
  esac
}

main "$@"