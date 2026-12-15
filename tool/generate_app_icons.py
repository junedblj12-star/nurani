#!/usr/bin/env python3
"""Generator ikon resmi Nurani (tanpa dependency eksternal selain stdlib/Pillow).

Menghasilkan:
- assets/icon/nurani_icon_512.png (512x512 untuk Google Play Store)
- android/app/src/main/res/mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_launcher.png
"""

from __future__ import annotations

import math
import struct
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

BG_TOP = (0x1B, 0x5E, 0x20)     # #1B5E20 hijau tua utama
BG_BOTTOM = (0x15, 0x4D, 0x19)  # #154D19 aksen dasar tenang
GOLD_LIGHT = (0xF6, 0xEC, 0xCE) # #F6ECCE emas lembut terang
GOLD_MID = (0xE0, 0xC0, 0x6E)   # #E0C06E emas lembut utama


def _write_png(path: Path, width: int, height: int, rgba_rows: list[bytes]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)

    def chunk(tag: bytes, data: bytes) -> bytes:
        crc = zlib.crc32(tag + data) & 0xFFFFFFFF
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", crc)

    raw = b"".join(b"\x00" + row for row in rgba_rows)
    ihdr = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    png = (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", ihdr)
        + chunk(b"IDAT", zlib.compress(raw, level=9))
        + chunk(b"IEND", b"")
    )
    path.write_bytes(png)


def _sample_icon(nx: float, ny: float, rounded: bool) -> tuple[int, int, int, int]:
    """Sample warna RGBA pada koordinat ternormalisasi [0..1] x [0..1]."""
    # Masker sudut membulat untuk ikon mipmap (Play Store 512x512 penuh kotak)
    if rounded:
        r = 0.22
        cx = min(max(nx, r), 1.0 - r)
        cy = min(max(ny, r), 1.0 - r)
        if math.hypot(nx - cx, ny - cy) > r:
            return (0, 0, 0, 0)

    # Latar hijau tua + potongan diagonal halus di bagian bawah
    diag_y = 0.574 - 0.26 * nx
    rgb = BG_BOTTOM if ny > diag_y else BG_TOP

    # Koordinat pusat [-0.5 .. 0.5], skala 108dp
    x = nx * 108.0
    y = ny * 108.0
    dx = x - 54.0
    dy = y - 54.0

    # 1) Kotak tegak (Rub el Hizb layer 1): [34..74] x [34..74], stroke 3.2
    half_sq = 20.0
    stroke = 1.75
    dist_sq1 = max(abs(dx), abs(dy)) - half_sq
    if abs(dist_sq1) <= stroke and abs(dx) <= half_sq + stroke and abs(dy) <= half_sq + stroke:
        rgb = GOLD_LIGHT

    # 2) Kotak diputar 45 derajat (Rub el Hizb layer 2)
    inv_s2 = 0.7071067811865476
    rx = (dx + dy) * inv_s2
    ry = (-dx + dy) * inv_s2
    dist_sq2 = max(abs(rx), abs(ry)) - half_sq
    if abs(dist_sq2) <= stroke and abs(rx) <= half_sq + stroke and abs(ry) <= half_sq + stroke:
        rgb = GOLD_MID

    # 3) Bulan sabit emas lembut di tengah
    in_outer = math.hypot(x - 53.0, y - 54.0) <= 13.8
    in_inner = math.hypot(x - 58.6, y - 51.4) <= 11.4
    if in_outer and not in_inner:
        rgb = GOLD_LIGHT

    # 4) Bintang cahaya kecil 4-ujung ("Nurani") di rongga sabit
    sx = abs(x - 61.5)
    sy = abs(y - 50.8)
    if (sx**0.65 + sy**0.65) <= (4.8**0.65):
        rgb = GOLD_MID

    return (rgb[0], rgb[1], rgb[2], 255)


def render_icon(size: int, *, rounded: bool) -> list[bytes]:
    ss = 3 if size <= 192 else 2  # supersampling anti-aliasing
    inv_ss = 1.0 / ss
    inv_total = 1.0 / (ss * ss)
    rows: list[bytes] = []
    for py in range(size):
        row = bytearray(size * 4)
        for px in range(size):
            r_acc = g_acc = b_acc = a_acc = 0
            for sy in range(ss):
                ny = (py + (sy + 0.5) * inv_ss) / size
                for sx in range(ss):
                    nx = (px + (sx + 0.5) * inv_ss) / size
                    r, g, b, a = _sample_icon(nx, ny, rounded)
                    r_acc += r
                    g_acc += g
                    b_acc += b
                    a_acc += a
            i = px * 4
            row[i] = int(r_acc * inv_total + 0.5)
            row[i + 1] = int(g_acc * inv_total + 0.5)
            row[i + 2] = int(b_acc * inv_total + 0.5)
            row[i + 3] = int(a_acc * inv_total + 0.5)
        rows.append(bytes(row))
    return rows


def main() -> None:
    targets = [
        (ROOT / "assets/icon/nurani_icon_512.png", 512, False),
        (ROOT / "android/app/src/main/res/mipmap-mdpi/ic_launcher.png", 48, True),
        (ROOT / "android/app/src/main/res/mipmap-hdpi/ic_launcher.png", 72, True),
        (ROOT / "android/app/src/main/res/mipmap-xhdpi/ic_launcher.png", 96, True),
        (ROOT / "android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png", 144, True),
        (ROOT / "android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png", 192, True),
    ]
    for path, size, rounded in targets:
        rows = render_icon(size, rounded=rounded)
        _write_png(path, size, size, rows)
        print(f"[OK] {path.relative_to(ROOT)} ({size}x{size})")


if __name__ == "__main__":
    main()
