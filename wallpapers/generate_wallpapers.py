#!/usr/bin/env python3
"""Genera fondos de pantalla minimalistas Space Gray / Titanio estilo macOS en PNG puro."""
import math
import os
import struct
import zlib


def write_png(path: str, width: int, height: int, rgb_bytes: bytearray) -> None:
    def chunk(tag: bytes, data: bytes) -> bytes:
        return (
            struct.pack("!I", len(data))
            + tag
            + data
            + struct.pack("!I", zlib.crc32(tag + data) & 0xFFFFFFFF)
        )

    raw = bytearray()
    stride = width * 3
    for y in range(height):
        raw.append(0)
        raw.extend(rgb_bytes[y * stride : (y + 1) * stride])

    compressed = zlib.compress(bytes(raw), level=6)
    png = (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", struct.pack("!IIBBBBB", width, height, 8, 2, 0, 0, 0))
        + chunk(b"IDAT", compressed)
        + chunk(b"IEND", b"")
    )
    with open(path, "wb") as f:
        f.write(png)


def lerp(a: float, b: float, t: float) -> float:
    return a + (b - a) * max(0.0, min(1.0, t))


def generate_wallpaper(path: str, mode: str, width: int = 1280, height: int = 720) -> None:
    buf = bytearray(width * height * 3)
    idx = 0

    for y in range(height):
        ny = y / height
        for x in range(width):
            nx = x / width
            wave1 = math.sin(nx * 2.8 + ny * 1.5) * 0.5 + 0.5
            wave2 = math.cos(nx * 2.0 - ny * 2.3) * 0.5 + 0.5
            glow1 = math.exp(-((nx - 0.66) ** 2 + (ny - 0.36) ** 2) * 4.2)
            glow2 = math.exp(-((nx - 0.28) ** 2 + (ny - 0.72) ** 2) * 5.0)

            if mode == "dark":
                # Space Gray / Grafito / Titanio oscuro estilo macOS
                base = lerp(14, 34, ny * 0.55 + wave1 * 0.45)
                shine = glow1 * 38 + glow2 * 22 + wave2 * 6
                r = base + shine * 0.94
                g = base + shine * 0.96
                b = base + shine * 1.04
            else:
                # Plata / Gris claro limpio
                base = lerp(226, 244, wave1 * 0.5 + ny * 0.35)
                r = base - glow1 * 8
                g = base - glow1 * 6
                b = base + glow2 * 4

            buf[idx] = max(0, min(255, int(r)))
            buf[idx + 1] = max(0, min(255, int(g)))
            buf[idx + 2] = max(0, min(255, int(b)))
            idx += 3

    write_png(path, width, height, buf)


if __name__ == "__main__":
    out_dir = os.path.dirname(os.path.abspath(__file__))
    generate_wallpaper(os.path.join(out_dir, "winnux-dark.png"), "dark")
    generate_wallpaper(os.path.join(out_dir, "winnux-light.png"), "light")
    print("Wallpapers Space Gray generados correctamente.")
