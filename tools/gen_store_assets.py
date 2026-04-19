"""Parenting Pulse — full store-asset generator.

Emits to `store_assets/`:
  feature_graphic_1024x500.png       — Play Store feature graphic
  og_card_1200x630.png               — social / web OG image
  phone/01_home.png                  — 1290x2796 App Store + Play phone shots
  phone/02_log.png
  phone/03_milestones.png
  phone/04_tips.png
  phone/05_paywall.png
  tablet/01_home.png                 — 2064x2752 iPad Pro 13"

Each phone shot = warm gradient bg + headline + device frame + in-app UI
composed from PIL primitives that mirror the real Flutter screens.
"""
from __future__ import annotations
import os
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUT = os.path.join(ROOT, "store_assets")
ICON_PATH = os.path.join(ROOT, "assets", "icon", "icon.png")

# ── Theme (matches lib/core/constants/theme.dart) ──────────────────────────
BG = (255, 248, 242)
CREAM = (255, 243, 236)
CARD = (255, 253, 250)
INK = (43, 33, 24)
MUTE = (138, 123, 109)
OUTLINE = (236, 227, 217)
CORAL = (242, 122, 108)
CORAL_DEEP = (216, 88, 75)
SAGE = (127, 178, 143)
SUN = (242, 193, 78)
SKY = (126, 184, 218)
LILAC = (182, 159, 212)

PHONE_W, PHONE_H = 1290, 2796
TABLET_W, TABLET_H = 2064, 2752

# ── Font loading with graceful fallback ────────────────────────────────────
def _font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont:
    candidates = [
        "C:/Windows/Fonts/seguibl.ttf" if bold else "C:/Windows/Fonts/segoeui.ttf",
        "C:/Windows/Fonts/arialbd.ttf" if bold else "C:/Windows/Fonts/arial.ttf",
    ]
    for c in candidates:
        if os.path.exists(c):
            try:
                return ImageFont.truetype(c, size)
            except Exception:
                pass
    return ImageFont.load_default()


def _radial_gradient(w: int, h: int, inner: tuple, outer: tuple) -> Image.Image:
    """Cheap approximate radial gradient via alpha-blended ellipses."""
    base = Image.new("RGB", (w, h), outer)
    layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    cx, cy = w // 2, int(h * 0.35)
    r = max(w, h)
    for i in range(24):
        t = 1 - (i / 24)
        alpha = int(255 * t * 0.12)
        rr = int(r * (1 - i / 24))
        d.ellipse(
            [cx - rr, cy - rr, cx + rr, cy + rr],
            fill=(inner[0], inner[1], inner[2], alpha),
        )
    layer = layer.filter(ImageFilter.GaussianBlur(w // 20))
    base = base.convert("RGBA")
    base.alpha_composite(layer)
    return base


def _rounded_rect(draw: ImageDraw.ImageDraw, box, radius, fill=None, outline=None, width=1) -> None:
    draw.rounded_rectangle(box, radius=radius, fill=fill, outline=outline, width=width)


def _draw_text_centered(img: Image.Image, text: str, y: int, font, fill, max_w: int) -> None:
    d = ImageDraw.Draw(img)
    lines = _wrap(text, font, max_w)
    for line in lines:
        bbox = d.textbbox((0, 0), line, font=font)
        tw = bbox[2] - bbox[0]
        d.text(((img.width - tw) // 2, y), line, font=font, fill=fill)
        y += int((bbox[3] - bbox[1]) * 1.25)


def _wrap(text: str, font, max_w: int) -> list:
    words = text.split()
    lines, cur = [], ""
    d = ImageDraw.Draw(Image.new("RGB", (1, 1)))
    for w in words:
        trial = (cur + " " + w).strip()
        if d.textlength(trial, font=font) <= max_w:
            cur = trial
        else:
            if cur:
                lines.append(cur)
            cur = w
    if cur:
        lines.append(cur)
    return lines


def _device_frame(w: int, h: int) -> tuple:
    """Returns (frame_img, content_box) — frame with inner hole for UI content."""
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Dark outer bezel (iPhone-ish)
    r = int(min(w, h) * 0.09)
    _rounded_rect(d, [0, 0, w, h], r, fill=(20, 20, 22, 255))
    # Screen area (inset 18px)
    inset = 18
    _rounded_rect(
        d,
        [inset, inset, w - inset, h - inset],
        r - inset // 2,
        fill=(255, 248, 242, 255),
    )
    # Dynamic island
    island_w, island_h = int(w * 0.32), int(w * 0.09)
    island_x = (w - island_w) // 2
    island_y = int(w * 0.05)
    _rounded_rect(
        d,
        [island_x, island_y, island_x + island_w, island_y + island_h],
        island_h // 2,
        fill=(18, 18, 20, 255),
    )
    return img, (inset, inset, w - inset, h - inset)


def _header(canvas: Image.Image, title: str, subtitle: str = "") -> int:
    """Draws a centered headline at top of canvas. Returns y below header."""
    f_title = _font(120, bold=True)
    f_sub = _font(58)
    y = int(canvas.height * 0.05)
    _draw_text_centered(canvas, title, y, f_title, (INK[0], INK[1], INK[2], 255), int(canvas.width * 0.85))
    if subtitle:
        # Measure header height
        d = ImageDraw.Draw(canvas)
        bbox = d.textbbox((0, 0), title, font=f_title)
        lines = len(_wrap(title, f_title, int(canvas.width * 0.85)))
        y += lines * int((bbox[3] - bbox[1]) * 1.25) + 20
        _draw_text_centered(canvas, subtitle, y, f_sub, (MUTE[0], MUTE[1], MUTE[2], 255), int(canvas.width * 0.8))
    return int(canvas.height * 0.28)


# ── UI mockup painters — match real Flutter screens ────────────────────────
def _paint_home(ui: Image.Image) -> None:
    """Dashboard mock: header, child strip, today card, tip, quick actions."""
    d = ImageDraw.Draw(ui)
    W, H = ui.size
    pad = int(W * 0.04)

    # Status bar time
    d.text((W - pad - 80, int(H * 0.025)), "9:41", font=_font(36, bold=True), fill=INK)

    # Header: date + greeting + name
    y = int(H * 0.075)
    d.text((pad, y), "FRIDAY · APR 17", font=_font(24, bold=True), fill=MUTE)
    y += 38
    d.text((pad, y), "Good morning,", font=_font(48, bold=True), fill=INK)
    y += 58
    d.text((pad, y), "Mia", font=_font(80, bold=True), fill=CORAL)
    y += 110

    # Child strip
    cx = pad + 50
    for i, (color, emoji) in enumerate(
        [(CORAL, "👶"), (SAGE, "🧒"), (SUN, "🦊")]
    ):
        _rounded_rect(
            d,
            [cx - 6, y - 6, cx + 90 + 6, y + 90 + 6],
            50,
            outline=CORAL if i == 0 else None,
            width=4,
        )
        d.ellipse([cx, y, cx + 90, y + 90], fill=color)
        d.text((cx + 22, y + 20), emoji, font=_font(48))
        cx += 110
    y += 135

    # Today card
    _rounded_rect(
        d, [pad, y, W - pad, y + 280], 36, fill=CARD, outline=OUTLINE, width=2
    )
    d.text((pad + 30, y + 24), "TODAY", font=_font(22, bold=True), fill=MUTE)
    d.text(
        (pad + 30, y + 58),
        "4 logs today",
        font=_font(38, bold=True),
        fill=INK,
    )
    # Stat circles
    stat_x = pad + 40
    stats = [("🙂", "Mood", CORAL), ("🛌", "Sleep", SKY), ("📱", "Screen", LILAC), ("❤️", "Wins", SAGE)]
    for emoji, label, col in stats:
        d.ellipse([stat_x, y + 130, stat_x + 80, y + 210], fill=(col[0], col[1], col[2], 40))
        d.text((stat_x + 16, y + 142), emoji, font=_font(42))
        d.text((stat_x, y + 220), label, font=_font(20), fill=MUTE)
        stat_x += (W - 2 * pad - 80) // 4
    y += 320

    # Daily tip
    _rounded_rect(d, [pad, y, W - pad, y + 360], 36, fill=CREAM)
    d.text(
        (pad + 30, y + 24),
        "EMOTION COACHING",
        font=_font(20, bold=True),
        fill=CORAL,
    )
    d.text(
        (pad + 30, y + 58),
        "Name it to tame it",
        font=_font(46, bold=True),
        fill=INK,
    )
    tip_body = "When big feelings arrive, narrate them gently. Labeling emotions calms the nervous system."
    _draw_multiline(
        d,
        tip_body,
        (pad + 30, y + 130),
        _font(28),
        INK,
        W - 2 * pad - 60,
    )
    y += 400

    # Quick actions
    actions = [("😊", "Mood", CORAL), ("🌙", "Sleep", SKY), ("🍽", "Meal", SUN), ("📱", "Screen", LILAC), ("❤️", "Win", SAGE)]
    ax = pad
    aw = (W - 2 * pad - 40) // 5
    for emoji, label, col in actions:
        _rounded_rect(d, [ax, y, ax + aw, y + 240], 28, fill=col)
        d.text((ax + 20, y + 30), emoji, font=_font(56))
        d.text((ax + 20, y + 170), label, font=_font(28, bold=True), fill=(255, 255, 255))
        ax += aw + 10


def _paint_log(ui: Image.Image) -> None:
    """Quick Log sheet: mood picker + tag chips + save button."""
    d = ImageDraw.Draw(ui)
    W, H = ui.size
    pad = int(W * 0.04)

    # Status bar
    d.text((W - pad - 80, int(H * 0.025)), "9:42", font=_font(36, bold=True), fill=INK)

    # Dim overlay
    overlay = Image.new("RGBA", ui.size, (0, 0, 0, 60))
    ui.alpha_composite(overlay)

    # Sheet
    sh_y = int(H * 0.22)
    _rounded_rect(d, [0, sh_y, W, H], 60, fill=BG)
    # Grip
    _rounded_rect(d, [W // 2 - 60, sh_y + 30, W // 2 + 60, sh_y + 42], 6, fill=OUTLINE)

    y = sh_y + 80
    d.text((pad, y), "Quick log", font=_font(66, bold=True), fill=INK)
    y += 100

    # Kind pills
    kinds = [("Mood", True), ("Sleep", False), ("Meal", False), ("Screen", False)]
    kx = pad
    for name, active in kinds:
        tw = _font(30, bold=True).getlength(name) + 60
        _rounded_rect(d, [kx, y, kx + int(tw), y + 80], 40,
                      fill=CORAL if active else CARD,
                      outline=None if active else OUTLINE, width=2)
        d.text((kx + 30, y + 20), name,
               font=_font(30, bold=True),
               fill=(255, 255, 255) if active else INK)
        kx += int(tw) + 16
    y += 120

    # Mood picker
    d.text((pad, y), "How was their mood?", font=_font(38, bold=True), fill=INK)
    y += 90
    mood_data = [("😞", (229, 115, 115)), ("😕", (255, 183, 77)),
                 ("😐", (255, 213, 79)), ("🙂", (129, 199, 132)),
                 ("😄", (79, 195, 247))]
    mx = pad
    mw = (W - 2 * pad - 80) // 5
    for i, (emoji, color) in enumerate(mood_data):
        if i == 3:
            _rounded_rect(d, [mx - 4, y - 4, mx + mw + 4, y + mw + 4], 36,
                          fill=(color[0], color[1], color[2], 40), outline=color, width=5)
        else:
            _rounded_rect(d, [mx, y, mx + mw, y + mw], 30, fill=CARD, outline=OUTLINE, width=2)
        d.text((mx + mw // 2 - 40, y + mw // 2 - 60), emoji, font=_font(80))
        mx += mw + 20
    y += mw + 80

    # Note field
    d.text((pad, y), "Tag · e.g. Park, Dinner", font=_font(28), fill=MUTE)
    y += 48
    _rounded_rect(d, [pad, y, W - pad, y + 100], 24, fill=CARD, outline=OUTLINE, width=2)
    d.text((pad + 30, y + 30), "Park walk", font=_font(34, bold=True), fill=INK)
    y += 140

    # Save button
    _rounded_rect(d, [pad, y, W - pad, y + 130], 30, fill=CORAL)
    d.text((W // 2 - 90, y + 42), "Save log",
           font=_font(44, bold=True), fill=(255, 255, 255))


def _paint_milestones(ui: Image.Image) -> None:
    d = ImageDraw.Draw(ui)
    W, H = ui.size
    pad = int(W * 0.04)
    d.text((W - pad - 80, int(H * 0.025)), "9:43", font=_font(36, bold=True), fill=INK)

    y = int(H * 0.075)
    d.text((pad, y), "MILESTONES", font=_font(24, bold=True), fill=MUTE)
    y += 42
    d.text((pad, y), "Mia's firsts", font=_font(72, bold=True), fill=INK)
    y += 110

    # Progress hero
    _rounded_rect(d, [pad, y, W - pad, y + 280], 36, fill=(240, 248, 242))
    d.text((pad + 40, y + 40), "12", font=_font(110, bold=True), fill=SAGE)
    d.text((pad + 160, y + 95), "of 28 achieved",
           font=_font(30, bold=True), fill=MUTE)
    # Progress bar
    bar_y = y + 200
    _rounded_rect(d, [pad + 40, bar_y, W - pad - 40, bar_y + 24], 12,
                  fill=(127, 178, 143, 50))
    _rounded_rect(d, [pad + 40, bar_y, pad + 40 + int((W - 2 * pad - 80) * 12 / 28), bar_y + 24],
                  12, fill=SAGE)
    y += 320

    # Milestones list
    items = [
        (True, "18 months", "Walks without help", "Motor"),
        (True, "18 months", "Points to show interest", "Cognitive"),
        (True, "24 months", "Two-word phrases", "Language"),
        (False, "24 months", "Kicks a ball", "Motor"),
        (False, "24 months", "Sorts shapes or colors", "Cognitive"),
        (False, "36 months", "Full sentences", "Language"),
    ]
    for done, age, title, cat in items:
        color = SAGE if done else OUTLINE
        bg_col = (234, 245, 238) if done else CARD
        _rounded_rect(d, [pad, y, W - pad, y + 140], 28, fill=bg_col,
                      outline=OUTLINE, width=2)
        # Checkbox
        cx, cy = pad + 50, y + 70
        d.ellipse([cx - 25, cy - 25, cx + 25, cy + 25],
                  fill=color if done else CARD,
                  outline=color if not done else SAGE, width=4)
        if done:
            d.line([cx - 12, cy, cx - 3, cy + 10], fill=(255, 255, 255), width=6)
            d.line([cx - 3, cy + 10, cx + 14, cy - 8], fill=(255, 255, 255), width=6)
        d.text((pad + 110, y + 35), title,
               font=_font(36, bold=True), fill=INK)
        d.text((pad + 110, y + 80), f"{age}  ·  {cat}",
               font=_font(24), fill=MUTE)
        y += 160


def _paint_tips(ui: Image.Image) -> None:
    d = ImageDraw.Draw(ui)
    W, H = ui.size
    pad = int(W * 0.04)
    d.text((W - pad - 80, int(H * 0.025)), "9:44", font=_font(36, bold=True), fill=INK)

    y = int(H * 0.075)
    d.text((pad, y), "PARENTING COACH", font=_font(24, bold=True), fill=MUTE)
    y += 42
    d.text((pad, y), "20 daily tips", font=_font(68, bold=True), fill=INK)
    y += 90
    d.text((pad, y), "Curated, bite-sized guidance from", font=_font(30), fill=MUTE)
    d.text((pad, y + 44), "developmental psychology.", font=_font(30), fill=MUTE)
    y += 120

    # Filter chips
    chips = [("All", True), ("Connection", False), ("Emotion", False),
             ("Limits", False), ("Play", False)]
    cx = pad
    for label, active in chips:
        tw = _font(26, bold=True).getlength(label) + 50
        _rounded_rect(d, [cx, y, cx + int(tw), y + 70], 35,
                      fill=CORAL if active else CARD,
                      outline=None if active else OUTLINE, width=2)
        d.text((cx + 25, y + 18), label,
               font=_font(26, bold=True),
               fill=(255, 255, 255) if active else INK)
        cx += int(tw) + 14
    y += 100

    # Tip cards
    tips = [
        ("CONNECTION", "Ten minutes, fully present",
         "Phone face-down, no agenda. Let your child lead for ten minutes.", CORAL),
        ("EMOTION COACHING", "Name it to tame it",
         "When big feelings arrive, narrate them gently. Labeling calms the brain.", LILAC),
        ("PRAISE", "Praise effort, not traits",
         "Swap \"You're smart\" for \"You kept trying.\" Builds a growth mindset.", SUN),
    ]
    for cat, title, body, col in tips:
        _rounded_rect(d, [pad, y, W - pad, y + 330], 32, fill=CARD,
                      outline=OUTLINE, width=2)
        # Category pill
        pw = _font(22, bold=True).getlength(cat) + 36
        _rounded_rect(d, [pad + 30, y + 28, pad + 30 + int(pw), y + 76], 26,
                      fill=(col[0], col[1], col[2], 40))
        d.text((pad + 48, y + 38), cat, font=_font(22, bold=True), fill=col)
        d.text((pad + 30, y + 110), title, font=_font(42, bold=True), fill=INK)
        _draw_multiline(d, body, (pad + 30, y + 180), _font(28),
                        INK, W - 2 * pad - 60)
        y += 360


def _paint_paywall(ui: Image.Image) -> None:
    d = ImageDraw.Draw(ui)
    W, H = ui.size
    pad = int(W * 0.04)

    # Close X top-right
    d.text((W - pad - 50, int(H * 0.03)), "×", font=_font(70, bold=True), fill=INK)

    y = int(H * 0.075)
    # Pill badge
    _rounded_rect(d, [pad, y, pad + 170, y + 60], 30,
                  fill=(CORAL[0], CORAL[1], CORAL[2], 40))
    d.text((pad + 30, y + 14), "PULSE+", font=_font(26, bold=True), fill=CORAL)
    y += 100

    d.text((pad, y), "Unlock the full", font=_font(84, bold=True), fill=INK)
    d.text((pad, y + 104), "parenting picture", font=_font(84, bold=True), fill=INK)
    y += 230
    d.text((pad, y), "No ads. No trackers. Your family's",
           font=_font(32), fill=MUTE)
    d.text((pad, y + 44), "story stays yours.", font=_font(32), fill=MUTE)
    y += 120

    # Perks
    perks = [
        ("👶", "Unlimited children"),
        ("📸", "Milestone photos & videos"),
        ("📄", "Pediatrician-ready PDFs"),
        ("🔐", "Encrypted cloud backup"),
    ]
    for emoji, title in perks:
        _rounded_rect(d, [pad, y, pad + 80, y + 80], 20,
                      fill=(CORAL[0], CORAL[1], CORAL[2], 30))
        d.text((pad + 18, y + 14), emoji, font=_font(44))
        d.text((pad + 110, y + 20), title, font=_font(34, bold=True), fill=INK)
        y += 100
    y += 10

    # Tier picker
    tiers = [
        ("Pulse+ Yearly", "Save 37% vs monthly", "$29.99", True, "BEST VALUE"),
        ("Pulse+ Lifetime", "One payment. Keep forever.", "$49.99", False, "PAY ONCE"),
        ("Pulse+ Monthly", "Billed monthly. Cancel anytime.", "$3.99", False, None),
    ]
    for name, desc, price, selected, badge in tiers:
        fill = (CORAL[0], CORAL[1], CORAL[2], 25) if selected else CARD
        _rounded_rect(d, [pad, y, W - pad, y + 150], 30, fill=fill,
                      outline=CORAL if selected else OUTLINE,
                      width=4 if selected else 2)
        # Radio
        cx = pad + 50
        cy = y + 75
        d.ellipse([cx - 22, cy - 22, cx + 22, cy + 22],
                  fill=CORAL if selected else CARD,
                  outline=CORAL if selected else OUTLINE, width=4)
        if selected:
            d.line([cx - 10, cy + 2, cx - 2, cy + 10], fill=(255, 255, 255), width=5)
            d.line([cx - 2, cy + 10, cx + 12, cy - 7], fill=(255, 255, 255), width=5)
        # Name + badge
        name_x = pad + 105
        d.text((name_x, y + 32), name, font=_font(32, bold=True), fill=INK)
        if badge:
            nw = _font(32, bold=True).getlength(name)
            bw = _font(18, bold=True).getlength(badge) + 24
            _rounded_rect(d, [int(name_x + nw + 16), y + 36,
                              int(name_x + nw + 16 + bw), y + 70], 17,
                          fill=CORAL)
            d.text((int(name_x + nw + 28), y + 42), badge,
                   font=_font(18, bold=True), fill=(255, 255, 255))
        d.text((name_x, y + 80), desc, font=_font(22), fill=MUTE)
        # Price
        pw = _font(38, bold=True).getlength(price)
        d.text((W - pad - 30 - int(pw), y + 50), price,
               font=_font(38, bold=True), fill=INK)
        y += 170

    # Continue button
    _rounded_rect(d, [pad, y, W - pad, y + 140], 34, fill=CORAL)
    d.text((W // 2 - 110, y + 46), "Continue",
           font=_font(44, bold=True), fill=(255, 255, 255))


def _draw_multiline(d, text, xy, font, fill, max_w):
    lines = _wrap(text, font, max_w)
    x, y = xy
    for line in lines:
        d.text((x, y), line, font=font, fill=fill)
        bbox = d.textbbox((0, 0), line, font=font)
        y += int((bbox[3] - bbox[1]) * 1.4)


# ── Per-screenshot renderer ────────────────────────────────────────────────
def render_phone_shot(title: str, subtitle: str, painter) -> Image.Image:
    canvas = _radial_gradient(PHONE_W, PHONE_H, (255, 228, 214), BG)
    content_y = _header(canvas, title, subtitle)

    # Device frame — ~82% of width
    dw = int(PHONE_W * 0.82)
    dh = int(dw * (19.5 / 9))
    device, inner = _device_frame(dw, dh)
    # UI content
    ui_w = inner[2] - inner[0]
    ui_h = inner[3] - inner[1]
    ui = Image.new("RGBA", (ui_w, ui_h), BG + (255,))
    painter(ui)
    device.paste(ui, (inner[0], inner[1]), ui)

    # Shadow
    sh = Image.new("RGBA", device.size, (0, 0, 0, 0))
    ImageDraw.Draw(sh).rounded_rectangle(
        [20, 40, dw - 20, dh - 20],
        radius=int(min(dw, dh) * 0.09),
        fill=(0, 0, 0, 140),
    )
    sh = sh.filter(ImageFilter.GaussianBlur(40))
    dx = (PHONE_W - dw) // 2
    dy = content_y
    canvas.alpha_composite(sh, (dx, dy))
    canvas.alpha_composite(device, (dx, dy))

    return canvas


def render_feature_graphic() -> Image.Image:
    w, h = 1024, 500
    canvas = _radial_gradient(w, h, (255, 228, 214), BG)
    d = ImageDraw.Draw(canvas)

    # Icon
    if os.path.exists(ICON_PATH):
        icon = Image.open(ICON_PATH).convert("RGBA")
        icon = icon.resize((220, 220), Image.LANCZOS)
        # Shadow
        sh = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
        ImageDraw.Draw(sh).rounded_rectangle(
            [80, 150, 80 + 220, 150 + 220], radius=50, fill=(0, 0, 0, 100)
        )
        sh = sh.filter(ImageFilter.GaussianBlur(20))
        canvas.alpha_composite(sh)
        canvas.alpha_composite(icon, (80, 140))

    # Text
    d.text((340, 150), "Parenting Pulse",
           font=_font(78, bold=True), fill=INK)
    d.text((340, 240), "Parenting, minus the noise.",
           font=_font(36, bold=True), fill=CORAL)
    d.text((340, 310), "Moods. Milestones. A daily tip.",
           font=_font(30), fill=MUTE)
    d.text((340, 360), "No ads. No trackers. Ever.",
           font=_font(30), fill=MUTE)

    return canvas


def render_og_card() -> Image.Image:
    w, h = 1200, 630
    canvas = _radial_gradient(w, h, (255, 228, 214), BG)
    d = ImageDraw.Draw(canvas)
    if os.path.exists(ICON_PATH):
        icon = Image.open(ICON_PATH).convert("RGBA").resize((260, 260), Image.LANCZOS)
        canvas.alpha_composite(icon, (100, 180))
    d.text((400, 190), "Parenting Pulse",
           font=_font(84, bold=True), fill=INK)
    d.text((400, 290), "Calm. Ad-free.",
           font=_font(52, bold=True), fill=CORAL)
    d.text((400, 360), "Science-backed parenting,",
           font=_font(36), fill=INK)
    d.text((400, 410), "all local-first.",
           font=_font(36), fill=INK)
    d.text((400, 500), "nalhamzy.github.io/parenting-pulse",
           font=_font(28, bold=True), fill=MUTE)
    return canvas


def main() -> None:
    os.makedirs(os.path.join(OUT, "phone"), exist_ok=True)
    os.makedirs(os.path.join(OUT, "tablet"), exist_ok=True)
    os.makedirs(os.path.join(OUT, "android"), exist_ok=True)

    print("> feature graphic")
    render_feature_graphic().save(os.path.join(OUT, "feature_graphic_1024x500.png"))

    print("> og card")
    render_og_card().save(os.path.join(OUT, "og_card_1200x630.png"))

    shots = [
        ("01_home", "Parenting, minus the noise.",
         "Your calm dashboard — at a glance.", _paint_home),
        ("02_log", "Log in two taps.",
         "Fast enough for 3 AM. Warm enough to feel good.", _paint_log),
        ("03_milestones", "Milestones, without anxiety.",
         "CDC-inspired. Never \"delayed\" — just \"not yet.\"", _paint_milestones),
        ("04_tips", "A new tip, every morning.",
         "20 curated, science-backed reminders.", _paint_tips),
        ("05_paywall", "Unlimited family. Zero ads.",
         "Pulse+ unlocks everything. Forever if you want.", _paint_paywall),
    ]
    for name, title, sub, painter in shots:
        print(f"> phone/{name}.png")
        img = render_phone_shot(title, sub, painter)
        img.convert("RGB").save(os.path.join(OUT, "phone", f"{name}.png"), optimize=True)

    # 512 hi-res Play Store icon (no alpha)
    if os.path.exists(ICON_PATH):
        print("> android/icon-512.png")
        icon = Image.open(ICON_PATH).convert("RGB")
        icon.resize((512, 512), Image.LANCZOS).save(
            os.path.join(OUT, "android", "icon-512.png"))

    # Tablet shots — all 5, 2064x2752 (iPad Pro 13")
    tablet_titles = {
        "01_home": "Your calm dashboard",
        "02_log": "Log in two taps",
        "03_milestones": "Milestones, without anxiety",
        "04_tips": "A new tip, every morning",
        "05_paywall": "Pulse+ unlocks everything",
    }
    for name, _t, _s, painter in shots:
        print(f"> tablet/{name}.png")
        canvas = _radial_gradient(TABLET_W, TABLET_H, (255, 228, 214), BG)
        d = ImageDraw.Draw(canvas)
        title = tablet_titles[name]
        f = _font(130, bold=True)
        tw = d.textlength(title, font=f)
        d.text(((TABLET_W - tw) // 2, int(TABLET_H * 0.05)), title, font=f, fill=INK)
        dw = int(TABLET_W * 0.58)
        dh = int(dw * (19.5 / 9))
        device, inner = _device_frame(dw, dh)
        ui = Image.new("RGBA", (inner[2] - inner[0], inner[3] - inner[1]), BG + (255,))
        painter(ui)
        device.paste(ui, (inner[0], inner[1]), ui)
        # Shadow
        sh = Image.new("RGBA", device.size, (0, 0, 0, 0))
        ImageDraw.Draw(sh).rounded_rectangle(
            [20, 40, dw - 20, dh - 20],
            radius=int(min(dw, dh) * 0.09),
            fill=(0, 0, 0, 140),
        )
        sh = sh.filter(ImageFilter.GaussianBlur(40))
        dx = (TABLET_W - dw) // 2
        dy = int(TABLET_H * 0.18)
        canvas.alpha_composite(sh, (dx, dy))
        canvas.alpha_composite(device, (dx, dy))
        canvas.convert("RGB").save(os.path.join(OUT, "tablet", f"{name}.png"), optimize=True)

    print("\nAll Parenting Pulse store assets emitted to:")
    print(f"  {OUT}")


if __name__ == "__main__":
    main()
