#!/usr/bin/env python3
"""Genera fondos de pantalla minimalistas morado/lavanda estilo macOS en PNG puro."""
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
            wave1 = math.sin(nx * 3.0 + ny * 1.6) * 0.5 + 0.5
            wave2 = math.cos(nx * 2.1 - ny * 2.5) * 0.5 + 0.5
            glow1 = math.exp(-((nx - 0.65) ** 2 + (ny - 0.35) ** 2) * 4.5)
            glow2 = math.exp(-((nx - 0.30) ** 2 + (ny - 0.70) ** 2) * 5.5)

            if mode == "dark":
                r = lerp(20, 68, ny * 0.6 + wave1 * 0.4) + glow1 * 85 + glow2 * 48
                g = lerp(14, 32, ny * 0.5 + wave2 * 0.5) + glow1 * 32 + glow2 * 22
                b = lerp(42, 118, nx * 0.4 + wave1 * 0.6) + glow1 * 125 + glow2 * 85
            else:
                r = lerp(236, 250, wave1 * 0.5 + ny * 0.3) - glow1 * 10
                g = lerp(226, 242, wave2 * 0.5 + ny * 0.4) - glow1 * 18
                b = lerp(248, 255, nx * 0.4 + wave1 * 0.4) + glow1 * 6

            buf[idx] = max(0, min(255, int(r)))
            buf[idx + 1] = max(0, min(255, int(g)))
            buf[idx + 2] = max(0, min(255, int(b)))
            idx += 3

    write_png(path, width, height, buf)


if __name__ == "__main__":
    out_dir = os.path.dirname(os.path.abspath(__file__))
    generate_wallpaper(os.path.join(out_dir, "luma-dark.png"), "dark")
    generate_wallpaper(os.path.join(out_dir, "luma-light.png"), "light")
    print("Wallpapers morados generados correctamente.")
