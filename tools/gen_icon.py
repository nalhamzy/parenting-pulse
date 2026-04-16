"""Procedural icon generator for Parenting Pulse.
Polished v2:
  · Soft peach-to-cream radial gradient background
  · Subtle coral-to-deep-coral gradient on the heart
  · Refined white ECG pulse line with rounded caps + soft glow
  · Proper drop shadow with smooth falloff

Emits:
  assets/icon/icon.png        — 1024x1024 (store upload)
  assets/icon/icon_fg.png     — 1024x1024 adaptive fg (transparent)
  web/favicon.png             — 64x64
"""
from __future__ import annotations
import math
import os
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))

BG_WARM = (255, 228, 214)
BG_CREAM = (255, 248, 242)
CORAL = (242, 122, 108)
CORAL_DEEP = (216, 88, 75)
SOFT_WHITE = (255, 255, 255)


def radial_gradient(size: int, inner: tuple, outer: tuple) -> Image.Image:
    """Produce a soft radial gradient from `inner` (center) to `outer` (edge)."""
    img = Image.new("RGB", (size, size), outer)
    px = img.load()
    cx = cy = size / 2
    maxd = math.hypot(cx, cy)
    for y in range(size):
        for x in range(size):
            d = math.hypot(x - cx, y - cy) / maxd
            d = min(1.0, d)
            r = int(inner[0] * (1 - d) + outer[0] * d)
            g = int(inner[1] * (1 - d) + outer[1] * d)
            b = int(inner[2] * (1 - d) + outer[2] * d)
            px[x, y] = (r, g, b)
    return img.convert("RGBA")


def heart_path(cx: int, cy: int, size: int) -> list:
    """Polygonal approximation of a heart (64 points) for smooth fill/mask."""
    pts = []
    # parametric heart: x = 16 sin^3(t); y = 13cos(t) - 5cos(2t) - 2cos(3t) - cos(4t)
    steps = 160
    for i in range(steps):
        t = 2 * math.pi * i / steps
        x = 16 * math.sin(t) ** 3
        y = -(13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t))
        pts.append((cx + x * size / 34, cy + y * size / 34))
    return pts


def draw_heart(size: int, cx: int, cy: int, bbox_size: int) -> Image.Image:
    """Return an RGBA image with a single gradient-filled heart + subtle highlight."""
    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    # gradient-filled heart via vertical gradient masked to heart polygon
    heart_mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(heart_mask).polygon(heart_path(cx, cy, bbox_size), fill=255)

    # vertical gradient coral -> coral_deep
    grad = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    gp = grad.load()
    top = cy - bbox_size // 2
    bottom = cy + bbox_size // 2
    for y in range(size):
        t = max(0.0, min(1.0, (y - top) / max(1, (bottom - top))))
        r = int(CORAL[0] * (1 - t) + CORAL_DEEP[0] * t)
        g = int(CORAL[1] * (1 - t) + CORAL_DEEP[1] * t)
        b = int(CORAL[2] * (1 - t) + CORAL_DEEP[2] * t)
        for x in range(size):
            gp[x, y] = (r, g, b, 255)

    # Combine gradient + mask
    heart = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    heart.paste(grad, (0, 0), mask=heart_mask)

    # subtle top-left highlight inside heart
    highlight = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    hd = ImageDraw.Draw(highlight)
    hd.ellipse(
        [
            cx - int(bbox_size * 0.30),
            cy - int(bbox_size * 0.32),
            cx - int(bbox_size * 0.02),
            cy - int(bbox_size * 0.08),
        ],
        fill=(255, 232, 220, 80),
    )
    highlight = highlight.filter(ImageFilter.GaussianBlur(size // 22))
    masked_hl = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    masked_hl.paste(highlight, (0, 0), mask=heart_mask)
    heart.alpha_composite(masked_hl)

    layer.alpha_composite(heart)
    return layer


def draw_pulse(img: Image.Image, cx: int, cy: int, width: int, stroke: int) -> None:
    """Smooth ECG pulse line with rounded caps + very subtle glow."""
    # glow layer
    glow = Image.new("RGBA", img.size, (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    step = width // 12
    pts = [
        (cx - width // 2, cy),
        (cx - step * 3, cy),
        (cx - step * 2, cy - int(step * 0.7)),
        (cx - int(step * 1.3), cy + int(step * 1.0)),
        (cx, cy - int(step * 2.3)),
        (cx + int(step * 1.3), cy + int(step * 1.3)),
        (cx + step * 2, cy - int(step * 0.8)),
        (cx + step * 3, cy),
        (cx + width // 2, cy),
    ]
    gd.line(pts, fill=(255, 255, 255, 160), width=stroke + 6, joint="curve")
    glow = glow.filter(ImageFilter.GaussianBlur(stroke // 2 + 3))
    img.alpha_composite(glow)

    # crisp line
    d = ImageDraw.Draw(img)
    d.line(pts, fill=SOFT_WHITE + (255,), width=stroke, joint="curve")
    # cap dots
    for p in [pts[0], pts[-1]]:
        r = stroke // 2
        d.ellipse([p[0] - r, p[1] - r, p[0] + r, p[1] + r], fill=SOFT_WHITE + (255,))


def compose(size: int, with_bg: bool) -> Image.Image:
    # background
    if with_bg:
        img = radial_gradient(size, BG_WARM, BG_CREAM)
        mask = Image.new("L", (size, size), 0)
        ImageDraw.Draw(mask).rounded_rectangle(
            [0, 0, size, size], radius=int(size * 0.22), fill=255
        )
        final = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        final.paste(img, (0, 0), mask)
        img = final
    else:
        img = Image.new("RGBA", (size, size), (0, 0, 0, 0))

    cx, cy = size // 2, int(size * 0.50)
    bbox = int(size * 0.66)

    # drop shadow
    shadow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    sd_mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(sd_mask).polygon(heart_path(cx, cy + int(size * 0.02), bbox), fill=130)
    shadow_layer = Image.new("RGBA", (size, size), (0, 0, 0, 130))
    shadow.paste(shadow_layer, (0, 0), sd_mask)
    shadow = shadow.filter(ImageFilter.GaussianBlur(size // 28))
    img.alpha_composite(shadow)

    # heart
    img.alpha_composite(draw_heart(size, cx, cy, bbox))

    # pulse line across heart
    draw_pulse(img, cx, int(size * 0.53), int(size * 0.42), max(6, size // 80))

    return img


def main() -> None:
    out_dir = os.path.join(ROOT, "assets", "icon")
    os.makedirs(out_dir, exist_ok=True)

    icon = compose(1024, with_bg=True)
    icon.save(os.path.join(out_dir, "icon.png"), "PNG")

    fg = compose(1024, with_bg=False)
    fg.save(os.path.join(out_dir, "icon_fg.png"), "PNG")

    web_out = os.path.join(ROOT, "web")
    if os.path.isdir(web_out):
        icon.resize((64, 64), Image.LANCZOS).save(
            os.path.join(web_out, "favicon.png"), "PNG"
        )
    docs_out = os.path.join(ROOT, "docs")
    if os.path.isdir(docs_out):
        icon.resize((256, 256), Image.LANCZOS).save(
            os.path.join(docs_out, "icon.png"), "PNG"
        )

    print("Icons generated (v2, polished):")
    print(f"  {os.path.join(out_dir, 'icon.png')}")
    print(f"  {os.path.join(out_dir, 'icon_fg.png')}")


if __name__ == "__main__":
    main()
