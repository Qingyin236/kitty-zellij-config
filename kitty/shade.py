"""Recolour the original pencil drawing without changing its dimensions."""
from argparse import ArgumentParser
from pathlib import Path

import numpy as np
from PIL import Image

parser = ArgumentParser(description=__doc__)
parser.add_argument("--theme", choices=("dragon", "night", "mocha"), default="dragon")
parser.add_argument("--start", type=float, default=.65, help="end of solid area (0..1)")
parser.add_argument("--end", type=float, default=.80, help="end of transition (0..1)")
parser.add_argument("--light", type=float, default=1, help="right-hand paper brightness (0..1.5)")
parser.add_argument("--ink", type=float, default=1, help="pencil contrast (0..1.5)")
args = parser.parse_args()
if not (0 <= args.start < args.end <= 1 and 0 <= args.light <= 1.5 and 0 <= args.ink <= 1.5):
    parser.error("Check --help for valid ranges; start must be less than end")

base = Path(__file__).resolve().parent
with Image.open(base / "background.jpg") as source:
    gray = np.array(source.convert("L"), dtype=np.float32) / 255
h, w = gray.shape
y, x = np.ogrid[0:1:complex(h), 0:1:complex(w)]
# Let the glow follow the face, fading out more slowly towards the shoulder.
t = np.clip((x - args.start) / (args.end - args.start), 0, 1)
mask = t * t * (3 - 2 * t)
glow = np.exp(-((x - .815) / .18) ** 2 - ((y - .40) / .52) ** 2)
# Drop JPEG noise from the white paper; deepen fine pencil strokes separately.
ink = np.clip((.99 - gray) / .92, 0, 1) ** .72 * args.ink
out = np.empty((h, w, 3), dtype=np.uint8)
if args.theme == "dragon":
    # Work in luminance only. Fade out the two-level red offset before the drawing.
    paper = 22 + args.light * (14 + 24 * glow)
    tone = paper - ink * (paper - 5)
    luminance = np.clip(np.rint(22 + mask * (tone - 22)), 0, 255)
    out[:] = luminance[:, :, None]
    out[:, :, 0] += np.rint(2 * np.clip(1 - 3 * t, 0, 1)).astype(np.uint8)
else:
    cool = np.clip((y - .12) * 1.45 + (x - .85) * .8, 0, 1)
    cool = cool * cool * (3 - 2 * cool)
    ground = (26, 27, 38) if args.theme == "night" else (30, 30, 46)
    for i, (bg, violet, blue, black) in enumerate(zip(
        ground, (63, 39, 104), (28, 54, 96), (6, 8, 23)
    )):
        hue = violet * (1 - cool) + blue * cool
        paper = bg + args.light * (hue - bg) * (.37 + .63 * glow)
        tone = paper - ink * (paper - black)
        out[:, :, i] = np.clip(np.rint(bg + mask * (tone - bg)), 0, 255)
Image.fromarray(out).save(base / f"background-{args.theme}.png")
