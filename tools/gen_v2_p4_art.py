#!/usr/bin/env python3
"""Harmonize remaining 21 repo-local item sprites + 3 branch seals for DYM'OK V2 P4."""
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
ART = ROOT / "assets" / "art" / "items"
OUT = ROOT / "assets" / "v2"
OUT.mkdir(parents=True, exist_ok=True)

INK = (24, 18, 16, 255)
AMBER = (255, 197, 101, 255)
AMBER_DK = (158, 104, 34, 255)
CYAN = (120, 222, 201, 255)
CYAN_DK = (48, 128, 120, 255)
CORAL = (255, 145, 134, 255)
CORAL_DK = (160, 62, 58, 255)
PANEL_DK = (22, 30, 36, 255)
PAPER = (242, 230, 201, 255)

REMAINING_ITEMS = [
    "002", "007", "008", "009", "011", "015", "018", "020", "021",
    "024", "025", "027", "028", "029", "030", "031", "033", "034",
    "036", "038", "039",
]


def pixelize_rgba(
    im: Image.Image,
    target_w: int,
    target_h: int,
    colors: int = 32,
    outline: bool = True,
    warm_rim: bool = True,
) -> Image.Image:
    im = im.convert("RGBA")
    bbox = im.getbbox()
    if bbox:
        im = im.crop(bbox)
    iw, ih = im.size
    scale = min((target_w - 4) / max(1, iw), (target_h - 4) / max(1, ih))
    nw, nh = max(8, int(round(iw * scale))), max(8, int(round(ih * scale)))
    small = im.resize((nw, nh), Image.BOX)

    px = small.load()
    alpha_mask = [[px[x, y][3] > 110 for x in range(nw)] for y in range(nh)]

    rgb = small.convert("RGB")
    quant = rgb.quantize(colors=colors, method=Image.MEDIANCUT, dither=Image.NONE).convert("RGB")
    qpx = quant.load()

    canvas = Image.new("RGBA", (target_w, target_h), (0, 0, 0, 0))
    ox = (target_w - nw) // 2
    oy = (target_h - nh) // 2
    cpx = canvas.load()

    for y in range(nh):
        for x in range(nw):
            if alpha_mask[y][x]:
                r, g, b = qpx[x, y]
                if warm_rim and y < 2:
                    r = min(255, int(r * 1.10 + 14))
                    g = min(255, int(g * 1.06 + 8))
                cpx[ox + x, oy + y] = (r, g, b, 255)

    if outline:
        out_img = canvas.copy()
        opx = out_img.load()
        for y in range(1, target_h - 1):
            for x in range(1, target_w - 1):
                if cpx[x, y][3] == 0:
                    if (
                        cpx[x - 1, y][3] > 0
                        or cpx[x + 1, y][3] > 0
                        or cpx[x, y - 1][3] > 0
                        or cpx[x, y + 1][3] > 0
                    ):
                        opx[x, y] = INK
        canvas = out_img
    return canvas


def build_remaining_items():
    count = 0
    for iid in REMAINING_ITEMS:
        sp = ART / f"dym_{iid}.png"
        if not sp.exists():
            raise FileNotFoundError(f"Missing item sprite: {sp}")
        small = pixelize_rgba(Image.open(sp), 48, 48, colors=32, outline=True, warm_rim=True)
        out = small.resize((96, 96), Image.NEAREST)
        out.save(OUT / f"item_{iid}.png")
        count += 1
    print(f"Harmonized {count} remaining item sprites")


def build_seals():
    # 1. Revizor (amber magnifier / stamp seal)
    s1 = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d1 = ImageDraw.Draw(s1)
    d1.ellipse([2, 2, 29, 29], fill=PANEL_DK, outline=AMBER, width=2)
    d1.ellipse([8, 7, 20, 19], fill=AMBER_DK, outline=AMBER, width=2)
    d1.ellipse([11, 10, 17, 16], fill=PAPER)
    d1.line([(19, 18), (24, 24)], fill=AMBER, width=3)
    s1.resize((64, 64), Image.NEAREST).save(OUT / "seal_rev.png")

    # 2. Brigadir (cyan gear / conveyor seal)
    s2 = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d2 = ImageDraw.Draw(s2)
    d2.ellipse([2, 2, 29, 29], fill=PANEL_DK, outline=CYAN, width=2)
    for box in [(13, 6, 18, 25), (6, 13, 25, 18), (9, 9, 22, 22)]:
        d2.rectangle(box, fill=CYAN, outline=INK)
    d2.ellipse([12, 12, 19, 19], fill=PANEL_DK, outline=CYAN)
    s2.resize((64, 64), Image.NEAREST).save(OUT / "seal_brig.png")

    # 3. Svyaznoy (coral/cyan twin-city relay seal)
    s3 = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d3 = ImageDraw.Draw(s3)
    d3.ellipse([2, 2, 29, 29], fill=PANEL_DK, outline=CORAL, width=2)
    d3.line([(9, 16), (22, 16)], fill=PAPER, width=2)
    d3.ellipse([6, 12, 13, 19], fill=AMBER, outline=INK)
    d3.ellipse([18, 12, 25, 19], fill=CYAN, outline=INK)
    d3.rectangle([13, 9, 18, 12], fill=CORAL_DK, outline=CORAL)
    s3.resize((64, 64), Image.NEAREST).save(OUT / "seal_link.png")
    print("Built 3 Book of Signatures seals")


if __name__ == "__main__":
    build_remaining_items()
    build_seals()
    print(f"Total PNGs in {OUT}: {len(list(OUT.glob('*.png')))}")
