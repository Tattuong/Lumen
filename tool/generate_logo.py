#!/usr/bin/env python3
"""Lumen icon — stacked note papers, readable as a notes app."""

from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "logo.png"
OUT_FG = ROOT / "assets" / "icon_foreground.png"

S = 1024
CREAM = (255, 248, 241)
INK = (58, 48, 40)
CORAL = (255, 107, 61)
BUTTER = (255, 233, 168)
MINT = (200, 240, 216)
BLUSH = (255, 212, 208)
WHITE = (255, 253, 249)


def cream_bg(size: int) -> Image.Image:
    img = Image.new("RGB", (size, size), CREAM)
    px = img.load()
    for y in range(size):
        t = y / max(size - 1, 1)
        g = int(248 - 14 * t)
        b = int(241 - 22 * t)
        for x in range(size):
            px[x, y] = (255, g, b)
    return img.convert("RGBA")


def rounded_card(size: tuple[int, int], fill: tuple[int, int, int], radius: int) -> Image.Image:
    w, h = size
    card = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ImageDraw.Draw(card).rounded_rectangle([0, 0, w - 1, h - 1], radius=radius, fill=fill + (255,))
    return card


def drop_shadow(canvas: Image.Image, box: tuple[int, int, int, int], radius: int) -> None:
    x0, y0, x1, y1 = box
    layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(layer).rounded_rectangle([x0 + 10, y0 + 18, x1 + 10, y1 + 18], radius=radius, fill=(42, 36, 31, 48))
    canvas.alpha_composite(layer.filter(ImageFilter.GaussianBlur(16)))


def compose(*, with_bg: bool) -> Image.Image:
    canvas = cream_bg(S) if with_bg else Image.new("RGBA", (S, S), (0, 0, 0, 0))

    # Keep the stack inside the adaptive-icon safe zone.
    stack_w, stack_h = 560, 640
    cx, cy = S // 2, S // 2 + 10
    radius = 72

    cards = [
        (BUTTER, -70, -56, 8),
        (MINT, 64, -28, -7),
        (WHITE, 0, 18, 0),
    ]

    for fill, dx, dy, rot in cards:
        card = rounded_card((stack_w, stack_h), fill, radius)
        card = card.rotate(rot, resample=Image.Resampling.BICUBIC, expand=True)
        x = cx - card.width // 2 + dx
        y = cy - card.height // 2 + dy
        drop_shadow(canvas, (x, y, x + card.width, y + card.height), radius)
        canvas.alpha_composite(card, (x, y))

    # Lines + sun on the front sheet.
    mark = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(mark)
    left = cx - 170
    top = cy - 40
    for i, w in enumerate((340, 300, 220)):
        y = top + i * 70
        d.rounded_rectangle([left, y, left + w, y + 28], radius=14, fill=INK + (40 if i else 55,))
    sun = 36
    sx, sy = cx + 168, cy - 168
    d.ellipse([sx - sun, sy - sun, sx + sun, sy + sun], fill=CORAL + (255,))
    d.ellipse([sx - 14, sy - 14, sx + 14, sy + 14], fill=WHITE + (255,))
    canvas.alpha_composite(mark)
    return canvas


def main() -> None:
    OUT.parent.mkdir(parents=True, exist_ok=True)
    compose(with_bg=True).convert("RGB").save(OUT, "PNG", optimize=True)
    compose(with_bg=False).save(OUT_FG, "PNG", optimize=True)
    print(f"Saved {OUT}")
    print(f"Saved {OUT_FG}")


if __name__ == "__main__":
    main()
