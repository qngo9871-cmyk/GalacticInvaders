#!/usr/bin/env python3
"""Generate a bold, single-shape App icon for Galactic Invaders: a stylized
alien-invader head silhouette over a deep-space radial gradient. One bold
emblem, no detailed scene — per house icon style."""
from PIL import Image, ImageDraw

SIZE = 1024
OUT = "/Users/user/GalacticInvaders/GalacticInvaders/Assets.xcassets/AppIcon.appiconset/AppIcon.png"

img = Image.new("RGB", (SIZE, SIZE), "#04070a")
draw = ImageDraw.Draw(img)

cx, cy = SIZE / 2, SIZE / 2
max_r = SIZE * 0.75
steps = 140
for i in range(steps, 0, -1):
    t = i / steps
    r = max_r * t
    # deep emerald -> near-black, distinct from VoidBlitz's indigo/cyan
    cr = int(4 + (10 - 4) * (1 - t))
    cg = int(10 + (46 - 10) * (1 - t))
    cb = int(10 + (28 - 10) * (1 - t))
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(cr, cg, cb))

fill = "#4dffb0"       # bright invader-green emblem
outline = "#0aff88"    # accent outline
bg_near = (6, 12, 12)  # approx darkest bg tone, used for cutout "eyes"

# Bold alien-invader head silhouette: dome + body + antenna + side nubs.
w = SIZE * 0.46
h = SIZE * 0.40
top = cy - h * 0.62
bot = cy + h * 0.62
left = cx - w / 2
right = cx + w / 2

# Body: rounded dome merged with a wide lower band.
draw.ellipse([left, top, right, top + h * 0.85], fill=fill)
draw.rectangle([left + w * 0.06, cy, right - w * 0.06, bot], fill=fill)

# Antennae.
ant_w = SIZE * 0.03
draw.rectangle([cx - w * 0.22 - ant_w / 2, top - h * 0.30, cx - w * 0.22 + ant_w / 2, top + h * 0.05], fill=fill)
draw.rectangle([cx + w * 0.22 - ant_w / 2, top - h * 0.30, cx + w * 0.22 + ant_w / 2, top + h * 0.05], fill=fill)
draw.ellipse([cx - w * 0.22 - ant_w, top - h * 0.34 - ant_w, cx - w * 0.22 + ant_w, top - h * 0.34 + ant_w], fill=fill)
draw.ellipse([cx + w * 0.22 - ant_w, top - h * 0.34 - ant_w, cx + w * 0.22 + ant_w, top - h * 0.34 + ant_w], fill=fill)

# Side arm nubs.
nub_w = w * 0.16
nub_h = h * 0.30
draw.rectangle([left - nub_w * 0.5, cy - nub_h * 0.2, left + nub_w * 0.5, cy - nub_h * 0.2 + nub_h], fill=fill)
draw.rectangle([right - nub_w * 0.5, cy - nub_h * 0.2, right + nub_w * 0.5, cy - nub_h * 0.2 + nub_h], fill=fill)

# Bottom leg nubs.
leg_w = w * 0.12
leg_h = h * 0.22
draw.rectangle([cx - w * 0.28 - leg_w / 2, bot - leg_h * 0.3, cx - w * 0.28 + leg_w / 2, bot + leg_h], fill=fill)
draw.rectangle([cx + w * 0.28 - leg_w / 2, bot - leg_h * 0.3, cx + w * 0.28 + leg_w / 2, bot + leg_h], fill=fill)

# Cutout eyes (read as "hollow" against the bold color).
eye_w = w * 0.16
eye_h = h * 0.20
eye_y = cy - h * 0.06
draw.rectangle([cx - w * 0.20 - eye_w / 2, eye_y - eye_h / 2, cx - w * 0.20 + eye_w / 2, eye_y + eye_h / 2], fill=bg_near)
draw.rectangle([cx + w * 0.20 - eye_w / 2, eye_y - eye_h / 2, cx + w * 0.20 + eye_w / 2, eye_y + eye_h / 2], fill=bg_near)

img.save(OUT)
print("wrote", OUT, img.size)
