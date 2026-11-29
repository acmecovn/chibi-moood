#!/usr/bin/env python3
"""Tạo ảnh placeholder bằng Python thuần (không cần Pillow).

- assets/images/chibi_sheet_basic.png : 4x3 ô, mỗi ô 256x256, nền trong suốt.
- assets/images/chibi_sheet_cute.png  : bản phối màu khác.
- assets/images/background.png        : ảnh nền gradient.

Thay các file này bằng artwork thật của bạn là app tự dùng ảnh mới.
"""

import os
import struct
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets", "images")
os.makedirs(OUT, exist_ok=True)


def new_rgba(w, h):
    return bytearray(w * h * 4)


def blend(buf, w, h, x, y, color, alpha=255):
    x, y = int(x), int(y)
    if x < 0 or y < 0 or x >= w or y >= h or alpha <= 0:
        return
    i = (y * w + x) * 4
    sa = alpha / 255.0
    da = buf[i + 3] / 255.0
    oa = sa + da * (1 - sa)
    if oa <= 0:
        return
    for c in range(3):
        buf[i + c] = int((color[c] * sa + buf[i + c] * da * (1 - sa)) / oa)
    buf[i + 3] = int(round(oa * 255))


def ellipse(buf, w, h, cx, cy, rx, ry, color, alpha=255):
    if rx <= 0 or ry <= 0:
        return
    for y in range(max(0, int(cy - ry)), min(h - 1, int(cy + ry)) + 1):
        dy = (y - cy) / ry
        for x in range(max(0, int(cx - rx)), min(w - 1, int(cx + rx)) + 1):
            dx = (x - cx) / rx
            if dx * dx + dy * dy <= 1:
                blend(buf, w, h, x, y, color, alpha)


def rect(buf, w, h, x0, y0, x1, y1, color, alpha=255):
    for y in range(max(0, int(y0)), min(h - 1, int(y1)) + 1):
        for x in range(max(0, int(x0)), min(w - 1, int(x1)) + 1):
            blend(buf, w, h, x, y, color, alpha)


def line(buf, w, h, x0, y0, x1, y1, color, alpha=255, thick=3):
    steps = int(max(abs(x1 - x0), abs(y1 - y0))) + 1
    for i in range(steps + 1):
        t = i / steps
        ellipse(buf, w, h, x0 + (x1 - x0) * t, y0 + (y1 - y0) * t,
                thick / 2, thick / 2, color, alpha)


DIGITS = {
    "0": ["01110", "10001", "10011", "10101", "11001", "10001", "01110"],
    "1": ["00100", "01100", "00100", "00100", "00100", "00100", "01110"],
    "2": ["01110", "10001", "00001", "00010", "00100", "01000", "11111"],
    "3": ["11110", "00001", "00001", "01110", "00001", "00001", "11110"],
    "4": ["00010", "00110", "01010", "10010", "11111", "00010", "00010"],
    "5": ["11111", "10000", "11110", "00001", "00001", "10001", "01110"],
    "6": ["00110", "01000", "10000", "11110", "10001", "10001", "01110"],
    "7": ["11111", "00001", "00010", "00100", "01000", "01000", "01000"],
    "8": ["01110", "10001", "10001", "01110", "10001", "10001", "01110"],
    "9": ["01110", "10001", "10001", "01111", "00001", "00010", "01100"],
}


def digit(buf, w, h, ch, x, y, scale, color, alpha):
    for ry, row in enumerate(DIGITS.get(ch, DIGITS["0"])):
        for rx, val in enumerate(row):
            if val == "1":
                rect(buf, w, h, x + rx * scale, y + ry * scale,
                     x + (rx + 1) * scale - 1, y + (ry + 1) * scale - 1,
                     color, alpha)


def number(buf, w, h, n, x, y, scale, color, alpha):
    for i, ch in enumerate(str(n)):
        digit(buf, w, h, ch, x + i * 6 * scale, y, scale, color, alpha)


def write_png(path, w, h, buf, channels=4):
    stride = w * channels
    raw = bytearray()
    for y in range(h):
        raw.append(0)  # filter type 0
        raw.extend(buf[y * stride:(y + 1) * stride])

    def chunk(tag, data):
        c = struct.pack(">I", len(data)) + tag + data
        return c + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    color_type = 6 if channels == 4 else 2
    png = b"\x89PNG\r\n\x1a\n"
    png += chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, color_type, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(bytes(raw), 6))
    png += chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(png)


def generate_sheet(path, palette):
    cell, cols, rows = 256, 4, 3
    w, h = cell * cols, cell * rows
    buf = new_rgba(w, h)
    hair, skin, ink = palette["hair"], palette["skin"], palette["ink"]
    accents = palette["accents"]

    for idx in range(12):
        c, r = idx % cols, idx // cols
        ox, oy = c * cell, r * cell
        cx, cy = ox + cell / 2, oy + cell * 0.56
        accent = accents[idx % len(accents)]

        ellipse(buf, w, h, cx, cy, 106, 106, accent, 38)
        ellipse(buf, w, h, cx, oy + cell * 0.94, 72, 30, accent, 230)
        ellipse(buf, w, h, cx, cy - 8, 86, 84, hair, 255)
        ellipse(buf, w, h, cx, cy, 76, 72, skin, 255)
        ellipse(buf, w, h, cx, oy + cell * 0.30, 78, 26, hair, 255)

        variant = idx % 6
        for ex in (cx - 30, cx + 30):
            if variant == 0:
                ellipse(buf, w, h, ex, cy + 2, 8, 10, ink, 255)
                ellipse(buf, w, h, ex - 3, cy - 2, 2.5, 2.5, (255, 255, 255), 230)
            elif variant == 1:
                line(buf, w, h, ex - 11, cy + 2, ex, cy - 8, ink, thick=4)
                line(buf, w, h, ex, cy - 8, ex + 11, cy + 2, ink, thick=4)
            elif variant == 2:
                ellipse(buf, w, h, ex, cy, 12, 14, (255, 255, 255), 255)
                ellipse(buf, w, h, ex, cy + 2, 5, 6, ink, 255)
            elif variant == 3:
                line(buf, w, h, ex - 10, cy - 6, ex + 8, cy, ink, thick=4)
                line(buf, w, h, ex + 8, cy, ex - 10, cy + 6, ink, thick=4)
            elif variant == 4:
                ellipse(buf, w, h, ex, cy + 4, 10, 5, ink, 255)
                line(buf, w, h, ex - 11, cy - 3, ex + 11, cy - 3, hair, thick=3)
            else:
                ellipse(buf, w, h, ex, cy, 10, 10, (244, 63, 94), 255)

        my = cy + 34
        if variant in (0, 1, 4):
            line(buf, w, h, cx - 13, my, cx, my + 9, ink, thick=3)
            line(buf, w, h, cx, my + 9, cx + 13, my, ink, thick=3)
        elif variant == 2:
            ellipse(buf, w, h, cx, my + 2, 9, 12, ink, 255)
        else:
            line(buf, w, h, cx - 13, my, cx - 6, my - 5, ink, thick=3)
            line(buf, w, h, cx - 6, my - 5, cx, my, ink, thick=3)
            line(buf, w, h, cx, my, cx + 6, my - 5, ink, thick=3)
            line(buf, w, h, cx + 6, my - 5, cx + 13, my, ink, thick=3)

        ellipse(buf, w, h, cx - 48, cy + 20, 11, 6, (249, 168, 182), 120)
        ellipse(buf, w, h, cx + 48, cy + 20, 11, 6, (249, 168, 182), 120)
        number(buf, w, h, idx + 1, ox + cell - 52, oy + 14, 3, (255, 255, 255), 225)

    write_png(path, w, h, buf)


def generate_background(path, w=720, h=1280):
    buf = new_rgba(w, h)
    for y in range(h):
        t = y / max(1, h - 1)
        base = (int(50 - 28 * t), int(32 - 12 * t), int(92 - 48 * t))
        row = y * w * 4
        for x in range(w):
            i = row + x * 4
            buf[i], buf[i + 1], buf[i + 2], buf[i + 3] = base[0], base[1], base[2], 255

    for i, (x, y, r, col) in enumerate([
        (90, 210, 190, (139, 92, 246)),
        (620, 380, 240, (236, 72, 153)),
        (140, 980, 260, (14, 165, 233)),
        (640, 1120, 220, (245, 158, 11)),
    ]):
        ellipse(buf, w, h, x, y, r, r, col, 38)

    for i in range(60):
        x = (i * 137) % w
        y = (i * 311) % h
        ellipse(buf, w, h, x, y, 2, 2, (255, 255, 255), 110)

    rgb = bytearray(w * h * 3)
    for p in range(w * h):
        rgb[p * 3], rgb[p * 3 + 1], rgb[p * 3 + 2] = buf[p * 4], buf[p * 4 + 1], buf[p * 4 + 2]
    write_png(path, w, h, rgb, channels=3)


generate_sheet(os.path.join(OUT, "chibi_sheet_basic.png"), {
    "hair": (70, 49, 44),
    "skin": (255, 222, 184),
    "ink": (44, 36, 31),
    "accents": [(245, 158, 11), (59, 130, 246), (239, 68, 68), (139, 92, 246),
                (13, 148, 136), (99, 102, 241), (100, 116, 139), (236, 72, 153),
                (161, 98, 7), (249, 115, 22), (22, 163, 74), (132, 204, 22)],
})
generate_sheet(os.path.join(OUT, "chibi_sheet_cute.png"), {
    "hair": (124, 78, 62),
    "skin": (255, 230, 205),
    "ink": (92, 51, 68),
    "accents": [(244, 114, 182), (167, 139, 250), (250, 204, 21), (74, 222, 128),
                (56, 189, 248), (251, 146, 60), (248, 113, 113), (129, 140, 248),
                (45, 212, 191), (251, 191, 36), (192, 132, 252), (244, 63, 94)],
})
generate_background(os.path.join(OUT, "background.png"))

print("Da tao 3 file placeholder trong", OUT)
