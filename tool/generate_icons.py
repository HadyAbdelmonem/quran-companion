#!/usr/bin/env python3
"""Generate the DS-01 app identity icons deterministically (stdlib only).

Design (DS-01 v4 mockups, owner-approved identity): an eight-point
star (two rotated squares, gilt-light stroke, gilt diamond node)
rising over an open Mushaf with warm-paper pages and a gilt cover,
on the deep-green primary field (#1F4D3A), with the DS-01 double
gilt rule as an inset frame on full-bleed icons. No text and no
religious wording is drawn; the page lines are abstract rules.

Variants:
  full        opaque green field + frame + mark (iOS set, legacy
              Android mipmaps, store 512/1024 assets)
  foreground  transparent, mark scaled into the adaptive-icon safe
              zone (Android adaptive foreground layer)
  monochrome  white silhouette of the mark (Android 13+ themed icons)
  splash      transparent, mark large (launch/splash screens, drawn
              over the green field by the platform)

Why a generator at all: the GitHub connector snapshot is UTF-8 text
only, so binary PNGs cannot ride in it directly. The exact bytes are
mirrored as base64 text under binary-mirrors/ and restored with
tool/restore_binaries.py; this script is the design source that
regenerates the artwork when the identity changes (then run
`python3 tool/restore_binaries.py --update` to refresh the mirrors).

    python3 tool/generate_icons.py            # write into the repo
    python3 tool/generate_icons.py --out-root /tmp/icons-test
    python3 tool/generate_icons.py --check    # verify dims, no write

Determinism: fixed vector geometry, supersampled scanline
rasterizer, filter-0 PNG rows, zlib level 9. Same Python/zlib =>
same bytes. Small-size (48/20 px) and circular-crop legibility are
asserted in tool/test_icons_binaries.py.
"""

from __future__ import annotations

import argparse
import math
import struct
import sys
import zlib
from pathlib import Path

# --- DS-01 v4 tokens --------------------------------------------------
GREEN = (0x1F, 0x4D, 0x3A)        # --color-primary (deep green)
GREEN_DEEP = (0x14, 0x35, 0x27)   # --color-primary-deep
PAPER = (0xFA, 0xF6, 0xEC)        # --color-paper (warm paper)
PAPER_2 = (0xFF, 0xFD, 0xF6)      # --color-paper-2
GILT = (0xB0, 0x8D, 0x57)         # --color-gilt
GILT_LIGHT = (0xD8, 0xBE, 0x8A)   # --color-gilt-light
GILT_DEEP = (0x8A, 0x6D, 0x3B)    # --color-gilt-deep
RULE = (0xD8, 0xCD, 0xB2)         # --color-rule (page lines)
WHITE = (255, 255, 255)

MASTER = 1024.0
CX = 512.0

# --- every generated PNG: (repo-relative path, size, variant) --------
ICONS: list[tuple[str, int, str]] = []
for _d, _px in [("mdpi", 48), ("hdpi", 72), ("xhdpi", 96),
                ("xxhdpi", 144), ("xxxhdpi", 192)]:
    ICONS.append((f"android/app/src/main/res/mipmap-{_d}/ic_launcher.png",
                  _px, "full"))
for _d, _px in [("mdpi", 108), ("hdpi", 162), ("xhdpi", 216),
                ("xxhdpi", 324), ("xxxhdpi", 432)]:
    ICONS.append((f"android/app/src/main/res/mipmap-{_d}/"
                  "ic_launcher_foreground.png", _px, "foreground"))
    ICONS.append((f"android/app/src/main/res/mipmap-{_d}/"
                  "ic_launcher_monochrome.png", _px, "monochrome"))
for _d, _px in [("mdpi", 192), ("hdpi", 288), ("xhdpi", 384),
                ("xxhdpi", 576), ("xxxhdpi", 768)]:
    ICONS.append((f"android/app/src/main/res/drawable-{_d}/splash_mark.png",
                  _px, "splash"))
_IOS = "ios/Runner/Assets.xcassets/AppIcon.appiconset"
for _name, _px in [
    ("Icon-App-20x20@1x.png", 20), ("Icon-App-20x20@2x.png", 40),
    ("Icon-App-20x20@3x.png", 60), ("Icon-App-29x29@1x.png", 29),
    ("Icon-App-29x29@2x.png", 58), ("Icon-App-29x29@3x.png", 87),
    ("Icon-App-40x40@1x.png", 40), ("Icon-App-40x40@2x.png", 80),
    ("Icon-App-40x40@3x.png", 120), ("Icon-App-60x60@2x.png", 120),
    ("Icon-App-60x60@3x.png", 180), ("Icon-App-76x76@1x.png", 76),
    ("Icon-App-76x76@2x.png", 152), ("Icon-App-83.5x83.5@2x.png", 167),
    ("Icon-App-1024x1024@1x.png", 1024),
]:
    ICONS.append((f"{_IOS}/{_name}", _px, "full"))
_LAUNCH = "ios/Runner/Assets.xcassets/LaunchImage.imageset"
for _name, _px in [("LaunchImage.png", 240), ("LaunchImage@2x.png", 480),
                   ("LaunchImage@3x.png", 720)]:
    ICONS.append((f"{_LAUNCH}/{_name}", _px, "splash"))
ICONS.append(("store-assets/icon-512.png", 512, "full"))
ICONS.append(("store-assets/icon-1024.png", 1024, "full"))


# --- geometry helpers (master coordinates) ----------------------------
def _quad(p0, pc, p1, n=24):
    """Sample a quadratic Bezier p0->p1 with control pc."""
    pts = []
    for i in range(n + 1):
        t = i / n
        mt = 1 - t
        pts.append((mt * mt * p0[0] + 2 * mt * t * pc[0] + t * t * p1[0],
                    mt * mt * p0[1] + 2 * mt * t * pc[1] + t * t * p1[1]))
    return pts


def _page(side: float, grow: float = 1.0, dy: float = 0.0):
    """One open-Mushaf page outline; side=-1 left, +1 right.

    Spine at x=CX from y=612 to y=842; outer edge x=CX+side*244.
    `grow` scales about (CX, 727) for the gilt cover behind pages.
    """
    def t(x, y):
        return (CX + (x - CX) * grow, 727 + (y - 727) * grow + dy)
    spine_top, spine_bot = t(CX, 612), t(CX, 842)
    outer_top, outer_bot = t(CX + side * 244, 566), t(CX + side * 244, 796)
    pts = []
    pts += _quad(spine_top, t(CX + side * 120, 548), outer_top)
    pts.append(outer_bot)
    pts += _quad(outer_bot, t(CX + side * 120, 814), spine_bot)
    return pts


def _star_squares(cx=512.0, cy=345.0, half=150.0):
    """The DS-01 eight-point star: axis square + 45-degree square."""
    axis = [(cx - half, cy - half), (cx + half, cy - half),
            (cx + half, cy + half), (cx - half, cy + half)]
    r = half * math.sqrt(2)
    diag = [(cx, cy - r), (cx + r, cy), (cx, cy + r), (cx - r, cy)]
    return axis, diag


def _diamond(cx, cy, r):
    return [(cx, cy - r), (cx + r, cy), (cx, cy + r), (cx - r, cy)]


def _bar(x0, x1, y, h=16.0, tilt=0.0):
    return [(x0, y + tilt), (x1, y - tilt), (x1, y - tilt + h),
            (x0, y + tilt + h)]


# --- rasterizer --------------------------------------------------------
class Canvas:
    """Supersampled RGBA canvas; shapes in master coordinates."""

    def __init__(self, size: int, bg: tuple[int, int, int, int]):
        self.size = size
        self.ss = 8 if size <= 64 else 4 if size <= 256 else 2
        self.big = size * self.ss
        self.scale = self.big / MASTER
        self.buf = bytearray(bytes(bg) * (self.big * self.big))
        self.zoom = 1.0  # variant transform about the centre

    def _tx(self, pts):
        z, s = self.zoom, self.scale
        return [(((x - CX) * z + CX) * s, ((y - CX) * z + CX) * s)
                for x, y in pts]

    def fill(self, pts, color: tuple[int, int, int, int]):
        pts = self._tx(pts)
        ys = [p[1] for p in pts]
        y0 = max(0, int(min(ys)))
        y1 = min(self.big - 1, int(max(ys)))
        solid = bytes(color)
        for y in range(y0, y1 + 1):
            yc = y + 0.5
            nodes = []
            for i in range(len(pts)):
                xa, ya = pts[i]
                xb, yb = pts[(i + 1) % len(pts)]
                if (ya <= yc < yb) or (yb <= yc < ya):
                    nodes.append(xa + (yc - ya) * (xb - xa) / (yb - ya))
            nodes.sort()
            row = y * self.big * 4
            for i in range(0, len(nodes) - 1, 2):
                xa = max(0, int(nodes[i] + 0.5))
                xb = min(self.big, int(nodes[i + 1] + 0.5))
                if xb > xa:
                    self.buf[row + xa * 4:row + xb * 4] = solid * (xb - xa)

    def stroke(self, pts, width: float, color, closed: bool = True):
        """Thick polyline: segment quads + round joints (24-gons)."""
        pairs = list(zip(pts, pts[1:] + pts[:1])) if closed \
            else list(zip(pts, pts[1:]))
        hw = width / 2
        for (xa, ya), (xb, yb) in pairs:
            dx, dy = xb - xa, yb - ya
            length = math.hypot(dx, dy) or 1.0
            nx, ny = -dy / length * hw, dx / length * hw
            self.fill([(xa + nx, ya + ny), (xb + nx, yb + ny),
                       (xb - nx, yb - ny), (xa - nx, ya - ny)], color)
        joints = pts if closed else pts[1:-1]
        for cx, cy in joints:
            self.fill([(cx + hw * math.cos(a), cy + hw * math.sin(a))
                       for a in (i * math.pi / 12 for i in range(24))],
                      color)

    def downsample(self) -> bytes:
        """Alpha-weighted box downsample to size x size RGBA rows."""
        ss, big, size = self.ss, self.big, self.size
        out = bytearray(size * size * 4)
        area, half = ss * ss, ss * ss // 2
        buf = self.buf
        for oy in range(size):
            for ox in range(size):
                r = g = b = a = 0
                base = (oy * ss * big + ox * ss) * 4
                for dy in range(ss):
                    o = base + dy * big * 4
                    for _ in range(ss):
                        alpha = buf[o + 3]
                        r += buf[o] * alpha
                        g += buf[o + 1] * alpha
                        b += buf[o + 2] * alpha
                        a += alpha
                        o += 4
                q = (oy * size + ox) * 4
                out[q + 3] = (a + half) // area
                if a:
                    out[q] = (r + a // 2) // a
                    out[q + 1] = (g + a // 2) // a
                    out[q + 2] = (b + a // 2) // a
        return bytes(out)


def _draw_mark(cv: Canvas, mono: bool = False):
    """Eight-point star over an open Mushaf (master coordinates)."""
    if mono:
        ink = WHITE + (255,)
        erase = (0, 0, 0, 0)
        for square in _star_squares():
            cv.stroke(square, 40, ink)
        cv.fill(_diamond(512, 345, 36), ink)
        cv.fill(_page(-1, grow=1.07, dy=16), ink)
        cv.fill(_page(1, grow=1.07, dy=16), ink)
        cv.stroke([(512, 612), (512, 842)], 16, erase, closed=False)
        for y in (652, 706, 760):
            cv.fill(_bar(322, 460, y, tilt=6), erase)
            cv.fill(_bar(564, 702, y, tilt=-6), erase)
        return
    for square in _star_squares():
        cv.stroke(square, 36, GILT_LIGHT + (255,))
    cv.fill(_diamond(512, 345, 34), GILT + (255,))
    # Gilt cover behind the pages, then warm-paper pages.
    cv.fill(_page(-1, grow=1.07, dy=16), GILT + (255,))
    cv.fill(_page(1, grow=1.07, dy=16), GILT + (255,))
    cv.fill(_page(-1), PAPER + (255,))
    cv.fill(_page(1), PAPER_2 + (255,))
    # Abstract page rules (no text) + green spine.
    for y in (652, 706, 760):
        cv.fill(_bar(322, 460, y, tilt=6), RULE + (255,))
        cv.fill(_bar(564, 702, y, tilt=-6), RULE + (255,))
    cv.stroke([(512, 612), (512, 842)], 14, GREEN + (255,), closed=False)


def render_rgba(size: int, variant: str) -> bytes:
    """RGBA rows (no filter bytes) of one variant at size x size."""
    if variant == "full":
        cv = Canvas(size, GREEN + (255,))
        # DS-01 double gilt rule, inset frame (decorative: its corners
        # are meant to be cropped by circular masks; the mark is not).
        for inset, width, color in ((54, 9, GILT), (80, 4, GILT_LIGHT)):
            lo, hi = inset, MASTER - inset
            cv.stroke([(lo, lo), (hi, lo), (hi, hi), (lo, hi)],
                      width, color + (255,))
        _draw_mark(cv)
    elif variant == "foreground":
        cv = Canvas(size, (0, 0, 0, 0))
        cv.zoom = 0.72  # mark inside the adaptive safe-zone circle
        _draw_mark(cv)
    elif variant == "monochrome":
        cv = Canvas(size, (0, 0, 0, 0))
        cv.zoom = 0.72
        _draw_mark(cv, mono=True)
    elif variant == "splash":
        cv = Canvas(size, (0, 0, 0, 0))
        cv.zoom = 0.92
        _draw_mark(cv)
    else:
        raise ValueError(f"unknown variant {variant!r}")
    return cv.downsample()


# --- PNG encode/decode (filter-0 rows, as written here) ---------------
def _chunk(tag: bytes, data: bytes) -> bytes:
    return (struct.pack(">I", len(data)) + tag + data
            + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF))


def png_bytes(size: int, variant: str) -> bytes:
    rgba = render_rgba(size, variant)
    if variant == "full":
        # Opaque RGB (iOS marketing icon must have no alpha channel).
        rows = bytearray(size * size * 3)
        for i in range(size * size):
            rows[i * 3:i * 3 + 3] = rgba[i * 4:i * 4 + 3]
        color_type, bpp, data = 2, 3, bytes(rows)
    else:
        color_type, bpp, data = 6, 4, rgba
    stride = size * bpp
    raw = b"".join(b"\x00" + data[y * stride:(y + 1) * stride]
                   for y in range(size))
    ihdr = struct.pack(">IIBBBBB", size, size, 8, color_type, 0, 0, 0)
    return (b"\x89PNG\r\n\x1a\n" + _chunk(b"IHDR", ihdr)
            + _chunk(b"IDAT", zlib.compress(raw, 9))
            + _chunk(b"IEND", b""))


def png_dimensions(path: Path) -> tuple[int, int] | None:
    try:
        head = path.read_bytes()[:24]
    except OSError:
        return None
    if len(head) < 24 or head[:8] != b"\x89PNG\r\n\x1a\n":
        return None
    return struct.unpack(">II", head[16:24])


def read_png_rgba(path: Path) -> tuple[int, int, bytes]:
    """Decode a PNG written by this script (8-bit, filter 0) to RGBA."""
    data = path.read_bytes()
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError(f"{path}: not a PNG")
    pos, idat, width, height, color_type = 8, b"", 0, 0, -1
    while pos < len(data):
        length = struct.unpack(">I", data[pos:pos + 4])[0]
        tag, body = data[pos + 4:pos + 8], data[pos + 8:pos + 8 + length]
        if tag == b"IHDR":
            width, height, depth, color_type = struct.unpack(
                ">IIBB", body[:10])
            if depth != 8 or color_type not in (2, 6):
                raise ValueError(f"{path}: unsupported PNG format")
        elif tag == b"IDAT":
            idat += body
        pos += 12 + length
    bpp = 3 if color_type == 2 else 4
    raw = zlib.decompress(idat)
    stride = width * bpp
    out = bytearray(width * height * 4)
    for y in range(height):
        row = raw[y * (stride + 1):(y + 1) * (stride + 1)]
        if row[0] != 0:
            raise ValueError(f"{path}: unexpected PNG filter {row[0]}")
        for x in range(width):
            src, dst = 1 + x * bpp, (y * width + x) * 4
            out[dst:dst + 3] = row[src:src + 3]
            out[dst + 3] = row[src + 3] if bpp == 4 else 255
    return width, height, bytes(out)


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--root", type=Path,
                    default=Path(__file__).resolve().parent.parent,
                    help="repo root (default: parent of tool/)")
    ap.add_argument("--out-root", type=Path, default=None,
                    help="write under this root instead of --root")
    ap.add_argument("--check", action="store_true",
                    help="only verify existing files' dimensions")
    args = ap.parse_args(argv)
    dest = args.out_root or args.root
    cache: dict[tuple[int, str], bytes] = {}
    failures = 0
    for rel, size, variant in ICONS:
        path = dest / rel
        if args.check:
            dims = png_dimensions(path)
            ok = dims == (size, size)
            print(f"{'OK ' if ok else 'BAD'} {rel} "
                  f"expected {size}x{size} got {dims}")
            failures += 0 if ok else 1
            continue
        key = (size, variant)
        if key not in cache:
            cache[key] = png_bytes(size, variant)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(cache[key])
        dims = png_dimensions(path)
        ok = dims == (size, size)
        print(f"{'OK ' if ok else 'BAD'} {rel} {size}x{size} "
              f"{len(cache[key])} bytes")
        failures += 0 if ok else 1
    print(f"{len(ICONS)} files, {failures} failures")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
