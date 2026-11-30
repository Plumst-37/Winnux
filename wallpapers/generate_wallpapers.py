#!/usr/bin/env python3
"""Genera fondos de pantalla profesionales de alta resolución para Winnux."""
import math
import os
import struct
import zlib


def generate_with_numpy(path: str, mode: str, width: int = 1920, height: int = 1080) -> None:
    import numpy as np
    from PIL import Image

    y_lin = np.linspace(0.0, 1.0, height, dtype=np.float32)[:, None]
    x_lin = np.linspace(0.0, 1.0, width, dtype=np.float32)[None, :]

    t_grad = (0.6 * x_lin + 0.4 * y_lin)[:, :, None]
    if mode == "dark":
        # Base profunda obsidian -> azul medianoche
        c_tl = np.array([8.0, 11.0, 20.0], dtype=np.float32)
        c_br = np.array([15.0, 23.0, 42.0], dtype=np.float32)
        base = c_tl * (1.0 - t_grad) + c_br * t_grad

        # Resplandor ambiental suave (arriba-derecha y centro-derecha)
        glow1 = np.exp(-(((x_lin - 0.72) / 0.38) ** 2 + ((y_lin - 0.36) / 0.42) ** 2))
        glow2 = np.exp(-(((x_lin - 0.35) / 0.45) ** 2 + ((y_lin - 0.78) / 0.38) ** 2))
        base += glow1[:, :, None] * np.array([18.0, 42.0, 88.0], dtype=np.float32)
        base += glow2[:, :, None] * np.array([22.0, 18.0, 58.0], dtype=np.float32)

        # Ondas cristalinas ("Winnux Aurora Ribbons")
        curve1 = 0.62 - 0.36 * x_lin + 0.085 * np.sin(x_lin * 4.2 + 0.4)
        curve2 = 0.74 - 0.28 * x_lin + 0.075 * np.cos(x_lin * 3.6 - 0.3)
        curve3 = 0.48 - 0.32 * x_lin + 0.065 * np.sin(x_lin * 5.0 + 1.4)

        fade_x = np.clip((x_lin - 0.05) / 0.75, 0.0, 1.0) ** 0.85

        band1 = np.exp(-(((y_lin - curve1) / 0.14) ** 2)) * fade_x
        band2 = np.exp(-(((y_lin - curve2) / 0.12) ** 2)) * fade_x
        band3 = np.exp(-(((y_lin - curve3) / 0.16) ** 2)) * (0.35 + 0.65 * fade_x)

        # Filos luminosos sutiles tipo vidrio
        edge1 = np.exp(-(((y_lin - (curve1 - 0.045)) / 0.016) ** 2)) * fade_x
        edge2 = np.exp(-(((y_lin - (curve2 - 0.035)) / 0.014) ** 2)) * fade_x

        img = base.copy()
        img += band3[:, :, None] * np.array([38.0, 32.0, 96.0], dtype=np.float32) * 0.75
        img += band1[:, :, None] * np.array([28.0, 92.0, 185.0], dtype=np.float32) * 0.85
        img += band2[:, :, None] * np.array([20.0, 130.0, 175.0], dtype=np.float32) * 0.65
        img += edge1[:, :, None] * np.array([110.0, 195.0, 255.0], dtype=np.float32) * 0.42
        img += edge2[:, :, None] * np.array([125.0, 145.0, 255.0], dtype=np.float32) * 0.30
    else:
        c_tl = np.array([236.0, 242.0, 251.0], dtype=np.float32)
        c_br = np.array([214.0, 226.0, 244.0], dtype=np.float32)
        base = c_tl * (1.0 - t_grad) + c_br * t_grad

        curve1 = 0.62 - 0.36 * x_lin + 0.085 * np.sin(x_lin * 4.2 + 0.4)
        curve2 = 0.74 - 0.28 * x_lin + 0.075 * np.cos(x_lin * 3.6 - 0.3)
        fade_x = np.clip((x_lin - 0.05) / 0.75, 0.0, 1.0) ** 0.85

        band1 = np.exp(-(((y_lin - curve1) / 0.15) ** 2)) * fade_x
        band2 = np.exp(-(((y_lin - curve2) / 0.13) ** 2)) * fade_x

        img = base.copy()
        img = img * (1.0 - band1[:, :, None] * 0.45) + np.array([96.0, 155.0, 235.0], dtype=np.float32) * (band1[:, :, None] * 0.45)
        img = img * (1.0 - band2[:, :, None] * 0.35) + np.array([138.0, 130.0, 225.0], dtype=np.float32) * (band2[:, :, None] * 0.35)

    # Dithering sutil para eliminar banding en degradados
    rng = np.random.default_rng(42)
    img += rng.uniform(-0.65, 0.65, size=img.shape).astype(np.float32)
    arr = np.clip(img, 0, 255).astype(np.uint8)
    Image.fromarray(arr, mode="RGB").save(path, format="PNG", optimize=True)


def write_png_fallback(path: str, width: int, height: int, rgb_bytes: bytearray) -> None:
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


def generate_fallback(path: str, mode: str, width: int = 1280, height: int = 720) -> None:
    def lerp(a: float, b: float, t: float) -> float:
        return a + (b - a) * max(0.0, min(1.0, t))

    if mode == "dark":
        base, blue, violet = (10, 14, 26), (34, 98, 185), (72, 54, 132)
    else:
        base, blue, violet = (231, 239, 250), (144, 176, 226), (171, 144, 220)

    buf = bytearray(width * height * 3)
    for x in range(width):
        nx = x / width
        arc = 0.63 - 0.43 * nx + 0.09 * math.cos(nx * 4.8)
        second_arc = arc + 0.19 + 0.07 * math.sin(nx * 4.1)
        intensity = 0.27 + 0.73 * nx
        for y in range(height):
            ny = y / height
            blue_band = math.exp(-((ny - arc) / 0.19) ** 2) * intensity
            violet_band = math.exp(-((ny - second_arc) / 0.13) ** 2) * intensity
            highlight = math.exp(-((ny - arc + 0.07) / 0.024) ** 2) * nx
            idx = (y * width + x) * 3
            for c in range(3):
                v = lerp(base[c], violet[c], violet_band * 0.76)
                v = lerp(v, blue[c], blue_band * 0.83)
                buf[idx + c] = round(lerp(v, 255, highlight * 0.13))
    write_png_fallback(path, width, height, buf)


def generate_wallpaper(path: str, mode: str) -> None:
    try:
        generate_with_numpy(path, mode)
    except ImportError:
        generate_fallback(path, mode)


if __name__ == "__main__":
    out_dir = os.path.dirname(os.path.abspath(__file__))
    generate_wallpaper(os.path.join(out_dir, "winnux-dark.png"), "dark")
    generate_wallpaper(os.path.join(out_dir, "winnux-light.png"), "light")
    print("Fondos profesionales de Winnux generados correctamente.")
