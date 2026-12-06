#!/usr/bin/env python3
# =====================================================================
# teleprompter-tiktok.py — Teleprompter para locución video TikTok Winnux
# Uso: python3 teleprompter-tiktok.py
# =====================================================================

import time
import sys
import os

SCRIPT = [
    (0, 3, "¿Ejecutar .exe en Linux con doble clic?"),
    (3, 8, "Windows apps en Linux... suele ser dolor de cabeza"),
    (8, 15, "Winnux: una línea, 300 megas de RAM, .exe nativo"),
    (15, 25, "Doble clic. Perfil automático. DXVK, VKD3D. GPU dedicada."),
    (25, 35, "Centro de control: perfiles, dependencias, GPU, todo visual"),
    (35, 45, "87 FPS en una MX130. Cero tirones con GameMode."),
    (45, 52, "38 perfiles. Anti-cheat te avisa antes. Office, Adobe, Steam, Epic — todo corre."),
    (52, 58, "Una línea. Debian, Arch, Fedora, openSUSE. Código abierto."),
    (58, 60, "Link en bio. Forkea. Juega."),
]

def clear():
    os.system('clear' if os.name == 'posix' else 'cls')

def countdown(seconds, label=""):
    for i in range(seconds, 0, -1):
        clear()
        print(f"\n{'='*60}")
        print(f"  {label}")
        print(f"  INICIO EN: {i}")
        print(f"{'='*60}\n")
        time.sleep(1)

def run_teleprompter():
    clear()
    print("\n" + "="*60)
    print("  TELEPROMPTER — Winnux TikTok (60s)")
    print("  Presiona ENTER para iniciar cuenta regresiva")
    print("="*60 + "\n")
    input()

    countdown(3, "PREPARA MICRÓFONO")

    start = time.time()
    for i, (t0, t1, text) in enumerate(SCRIPT):
        elapsed = time.time() - start
        target = t0
        wait = max(0, target - elapsed)
        if wait > 0.1:
            time.sleep(wait)

        clear()
        elapsed = time.time() - start
        remaining = 60 - elapsed

        # Barra de progreso
        bar_len = 40
        filled = int((elapsed / 60) * bar_len)
        bar = "█" * filled + "░" * (bar_len - filled)

        print(f"\n{'='*60}")
        print(f"  TIEMPO: {elapsed:5.1f}s / 60.0s   [{bar}]   RESTA: {remaining:5.1f}s")
        print(f"{'='*60}")
        print(f"\n  >>> {text} <<<\n")
        print(f"  [{t0:2.0f}s – {t1:2.0f}s]  Duración: {t1-t0}s")
        print(f"{'='*60}\n")

        # Siguiente línea en pequeño
        if i + 1 < len(SCRIPT):
            nxt = SCRIPT[i+1][2]
            print(f"  Próxima: \"{nxt}\"")

    clear()
    print("\n" + "="*60)
    print("  ✅ LOCUCIÓN COMPLETA")
    print(f"  Tiempo total: {time.time() - start:.1f}s")
    print("="*60 + "\n")

if __name__ == "__main__":
    try:
        run_teleprompter()
    except KeyboardInterrupt:
        print("\n\n⏹ Interrumpido por usuario")
        sys.exit(0)