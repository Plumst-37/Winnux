#!/usr/bin/env python3
"""Genera los fondos abstractos de Winnux en PNG."""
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
    if mode == "dark":
        base, blue, violet = (18, 26, 45), (59, 108, 175), (91, 61, 129)
    else:
        base, blue, violet = (231, 239, 250), (144, 176, 226), (171, 144, 220)

    buf = bytearray(width * height * 3)
    for x in range(width):
        nx = x / width
        # Arcos desplazados. Su intensidad disminuye hacia el borde izquierdo.
        arc = 0.63 - 0.43 * nx + 0.09 * math.cos(nx * 4.8)
        second_arc = arc + 0.19 + 0.07 * math.sin(nx * 4.1)
        intensity = 0.27 + 0.73 * nx

        for y in range(height):
            ny = y / height
            blue_band = math.exp(-((ny - arc) / 0.19) ** 2) * intensity
            violet_band = math.exp(-((ny - second_arc) / 0.13) ** 2) * intensity
            highlight = math.exp(-((ny - arc + 0.07) / 0.024) ** 2) * nx
            idx = (y * width + x) * 3
            for channel in range(3):
                value = lerp(base[channel], violet[channel], violet_band * 0.76)
                value = lerp(value, blue[channel], blue_band * 0.83)
                buf[idx + channel] = round(lerp(value, 255, highlight * 0.13))

    write_png(path, width, height, buf)


if __name__ == "__main__":
    out_dir = os.path.dirname(os.path.abspath(__file__))
    generate_wallpaper(os.path.join(out_dir, "winnux-dark.png"), "dark")
    generate_wallpaper(os.path.join(out_dir, "winnux-light.png"), "light")
    print("Fondos de Winnux generados correctamente.")
