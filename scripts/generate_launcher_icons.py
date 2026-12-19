#!/usr/bin/env python3
"""Deterministic generator for StudyHelper Android launcher PNG mipmaps.

Renders the "Ink & Paper" open sketchbook + bookmark + Pip doodle spark logo
at 4x supersampling and downsamples cleanly with LANCZOS into all mipmap-*
buckets (mdpi=48, hdpi=72, xhdpi=96, xxhdpi=144, xxxhdpi=192).
"""

from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw

REPO_ROOT = Path(__file__).resolve().parent.parent
RES_DIR = REPO_ROOT / "android" / "app" / "src" / "main" / "res"

BUCKETS: dict[str, int] = {
    "mipmap-mdpi": 48,
    "mipmap-hdpi": 72,
    "mipmap-xhdpi": 96,
    "mipmap-xxhdpi": 144,
    "mipmap-xxxhdpi": 192,
}

# Palette tokens (Light "Warm Sketchbook Paper")
BG_PAPER = (250, 247, 240, 255)      # #FAF7F0
INK = (28, 27, 24, 255)              # #1C1B18
GRAPHITE = (87, 83, 78, 255)         # #57534E
COBALT = (43, 76, 224, 255)          # #2B4CE0
TEAL = (15, 118, 110, 255)           # #0F766E
CORAL = (194, 65, 45, 255)           # #C2412D
BUTTER = (255, 241, 184, 255)        # #FFF1B8
SURFACE = (255, 255, 255, 255)       # #FFFFFF
BORDER_SUBTLE = (223, 216, 200, 255) # #DFD8C8


def _pt(x: float, y: float, size: int) -> tuple[float, float]:
    """Maps 0..192 SVG coordinate space to 0..size canvas."""
    s = size / 192.0
    return (x * s, y * s)


def _draw_thick_polyline(
    draw: ImageDraw.ImageDraw,
    pts: list[tuple[float, float]],
    color: tuple[int, int, int, int],
    width: int,
) -> None:
    if len(pts) < 2:
        return
    draw.line(pts, fill=color, width=width, joint="curve")
    r = width / 2.0
    for x, y in (pts[0], pts[-1]):
        draw.ellipse((x - r, y - r, x + r, y + r), fill=color)


def render_master(master_size: int = 768) -> Image.Image:
    img = Image.new("RGBA", (master_size, master_size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    s = master_size / 192.0
    sw = lambda px: max(2, round(px * s))  # noqa: E731

    # Outer rounded sketchbook tile
    pad = 12 * s
    radius = 40 * s
    draw.rounded_rectangle(
        (pad, pad, master_size - pad, master_size - pad),
        radius=radius,
        fill=BG_PAPER,
        outline=COBALT,
        width=sw(6),
    )

    # Subtle kraft inner border
    ipad = 24 * s
    draw.rounded_rectangle(
        (ipad, ipad, master_size - ipad, master_size - ipad),
        radius=30 * s,
        outline=BORDER_SUBTLE,
        width=sw(2.5),
    )

    # Dashed teal timer arc above the open sketchbook
    cx, cy = 96.0, 74.0
    rx, ry = 46.0, 38.0
    arc_steps = 40
    for seg in range(5):
        a0 = math.pi + (seg * 2) * (math.pi / 9.0)
        a1 = math.pi + (seg * 2 + 1) * (math.pi / 9.0)
        pts = []
        for k in range(arc_steps // 5 + 1):
            t = a0 + (a1 - a0) * (k / (arc_steps // 5))
            pts.append(_pt(cx + rx * math.cos(t), cy + ry * math.sin(t), master_size))
        _draw_thick_polyline(draw, pts, TEAL, sw(4.8))

    # Open rounded sketchbook body
    book_pts = [
        _pt(40, 138, master_size),
        _pt(40, 82, master_size),
        _pt(44, 76, master_size),
        _pt(51, 76, master_size),
        _pt(96, 88, master_size),
        _pt(141, 76, master_size),
        _pt(148, 76, master_size),
        _pt(152, 82, master_size),
        _pt(152, 138, master_size),
        _pt(124, 133, master_size),
        _pt(96, 144, master_size),
        _pt(68, 133, master_size),
    ]
    draw.polygon(book_pts, fill=SURFACE)
    _draw_thick_polyline(draw, book_pts + [book_pts[0]], INK, sw(5))

    # Spine crease
    _draw_thick_polyline(
        draw,
        [_pt(96, 88, master_size), _pt(96, 144, master_size)],
        INK,
        sw(4),
    )

    # Notebook ruled lines
    for line in [
        (_pt(54, 96, master_size), _pt(82, 103, master_size)),
        (_pt(54, 111, master_size), _pt(80, 118, master_size)),
        (_pt(110, 103, master_size), _pt(138, 96, master_size)),
        (_pt(112, 118, master_size), _pt(138, 111, master_size)),
    ]:
        _draw_thick_polyline(draw, list(line), GRAPHITE, sw(3.5))

    # Coral bookmark ribbon
    ribbon = [
        _pt(110, 84, master_size),
        _pt(110, 120, master_size),
        _pt(118, 112, master_size),
        _pt(126, 120, master_size),
        _pt(126, 80, master_size),
    ]
    draw.polygon(ribbon, fill=CORAL)
    _draw_thick_polyline(draw, ribbon + [ribbon[0]], INK, sw(3.5))

    # Glowing butter-yellow 4-point Pip doodle spark rising from bookmark
    spark_cx, spark_cy = 118.0, 58.0
    outer_r = 24.0
    inner_r = 6.5
    spark_pts = []
    for i in range(8):
        angle = -math.pi / 2 + i * (math.pi / 4)
        r = outer_r if i % 2 == 0 else inner_r
        spark_pts.append(
            _pt(spark_cx + r * math.cos(angle), spark_cy + r * math.sin(angle), master_size)
        )
    draw.polygon(spark_pts, fill=BUTTER)
    _draw_thick_polyline(draw, spark_pts + [spark_pts[0]], INK, sw(4))

    # Cobalt dot accent
    dx, dy = _pt(72, 54, master_size)
    dr = 4.8 * s
    draw.ellipse((dx - dr, dy - dr, dx + dr, dy + dr), fill=COBALT)

    return img


def main() -> None:
    master = render_master(768)
    for bucket, size in BUCKETS.items():
        out_dir = RES_DIR / bucket
        out_dir.mkdir(parents=True, exist_ok=True)
        out_path = out_dir / "ic_launcher.png"
        resized = master.resize((size, size), Image.Resampling.LANCZOS)
        resized.save(out_path, format="PNG", optimize=True)
        print(f"Generated {out_path} ({size}x{size})")


if __name__ == "__main__":
    main()
