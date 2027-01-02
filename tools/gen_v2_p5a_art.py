#!/usr/bin/env python3
"""Generate P5a tactile pixel-art polish assets for DYM'OK V2 (repo-local sources only).

- Re-exports slot_cabinet_v2.png & krsk_tank_v2.png WITHOUT baked floating oval shadows.
- Generates 4 original pixel-art 777 reel emblems: reel_7, reel_pack, reel_bust, reel_idle.
- Generates original pixel-art shift ledger backdrop: meta_ledger_bg.png (480x360).
"""
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
ART = ROOT / "assets" / "art"
OUT = ROOT / "assets" / "v2"
OUT.mkdir(parents=True, exist_ok=True)

INK = (18, 14, 14, 255)
BRASS_DK = (118, 84, 34, 255)
BRASS_MID = (192, 146, 66, 255)
BRASS_LT = (246, 214, 128, 255)
CYAN_DK = (36, 98, 94, 255)
CYAN = (120, 222, 201, 255)
CYAN_LT = (188, 246, 232, 255)
CORAL_DK = (138, 48, 46, 255)
CORAL = (255, 145, 134, 255)
CORAL_LT = (255, 204, 194, 255)
SLATE_DK = (18, 24, 30, 255)
SLATE_MID = (32, 42, 50, 255)
SLATE_LT = (58, 74, 84, 255)
AMBER = (255, 197, 101, 255)


def pixelize_rgba(
    im: Image.Image,
    target_w: int,
    target_h: int,
    colors: int = 36,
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
                    r = min(255, int(r * 1.08 + 10))
                    g = min(255, int(g * 1.05 + 6))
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


def build_clean_machines():
    # Slot 777 cabinet — NO baked floating oval shadow!
    sc = pixelize_rgba(Image.open(ART / "slot_cabinet.png"), 240, 240, colors=40, outline=True, warm_rim=True)
    sc.save(OUT / "slot_cabinet_v2.png")
    sb = sc.getbbox()
    px = sc.load()
    # Find bottom row foot x spans
    foot_y = sb[3] - 1
    foot_xs = [x for y in range(max(0, foot_y - 3), foot_y + 1) for x in range(sc.width) if px[x, y][3] > 200]
    left_xs = [x for x in foot_xs if x < 120]
    right_xs = [x for x in foot_xs if x >= 120]
    print(f"slot_cabinet_v2 clean bbox={sb} foot_y_norm={foot_y/240.0:.3f} left_foot=({min(left_xs)},{max(left_xs)}) right_foot=({min(right_xs)},{max(right_xs)})")

    # KRSK tank — NO baked floating oval shadow!
    kt = pixelize_rgba(Image.open(ART / "krsk_tank.png"), 128, 160, colors=36, outline=True, warm_rim=True)
    kt.save(OUT / "krsk_tank_v2.png")
    kb = kt.getbbox()
    kpx = kt.load()
    kfoot_y = kb[3] - 1
    kfoot_xs = [x for y in range(max(0, kfoot_y - 4), kfoot_y + 1) for x in range(kt.width) if kpx[x, y][3] > 200]
    # Detect hollow interior window inside tank (transparent pixels inside solid silhouette)
    win_xs, win_ys = [], []
    for y in range(42, 118):
        row_solid = [x for x in range(kt.width) if kpx[x, y][3] > 200]
        if len(row_solid) >= 2:
            x0, x1 = min(row_solid), max(row_solid)
            for x in range(x0 + 8, max(x0 + 8, x1 - 12)):
                if kpx[x, y][3] < 40:
                    win_xs.append(x); win_ys.append(y)
    print(f"krsk_tank_v2 clean bbox={kb} foot_y_norm={kfoot_y/160.0:.3f} feet=({min(kfoot_xs)},{max(kfoot_xs)})")
    if win_xs:
        print(f"krsk_tank_v2 glass_norm x=({min(win_xs)/128.0:.3f}..{max(win_xs)/128.0:.3f}) y=({min(win_ys)/160.0:.3f}..{max(win_ys)/160.0:.3f})")


def build_reel_emblems():
    # 1. Brass-gold "7"
    r7 = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(r7)
    d.polygon([(7, 6), (25, 6), (25, 11), (15, 26), (9, 26), (18, 12), (7, 12)], fill=BRASS_MID, outline=INK)
    d.rectangle([8, 7, 24, 9], fill=BRASS_LT)
    d.line([(17, 12), (10, 25)], fill=BRASS_DK, width=2)
    r7.resize((64, 64), Image.NEAREST).save(OUT / "reel_7.png")

    # 2. Cyan bonus parcel "+"
    rp = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(rp)
    d.rectangle([6, 8, 25, 24], fill=CYAN_DK, outline=INK)
    d.rectangle([7, 9, 24, 12], fill=CYAN)
    d.line([(6, 13), (25, 13)], fill=INK)
    # Crisp cream/cyan "+" seal centered
    d.rectangle([14, 14, 17, 22], fill=CYAN_LT, outline=INK)
    d.rectangle([11, 17, 20, 19], fill=CYAN_LT, outline=INK)
    rp.resize((64, 64), Image.NEAREST).save(OUT / "reel_pack.png")

    # 3. Coral bust "X"
    rb = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(rb)
    for dx in range(-1, 2):
        d.line([(8 + dx, 8), (23 + dx, 23)], fill=INK, width=5)
        d.line([(23 + dx, 8), (8 + dx, 23)], fill=INK, width=5)
    d.line([(8, 8), (23, 23)], fill=CORAL, width=3)
    d.line([(23, 8), (8, 23)], fill=CORAL, width=3)
    d.line([(8, 8), (16, 16)], fill=CORAL_LT, width=1)
    d.line([(23, 8), (15, 16)], fill=CORAL_LT, width=1)
    rb.resize((64, 64), Image.NEAREST).save(OUT / "reel_bust.png")

    # 4. Dim idle bar
    ri = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(ri)
    d.rectangle([8, 14, 23, 18], fill=SLATE_MID, outline=SLATE_LT)
    d.line([(10, 15), (21, 15)], fill=BRASS_DK)
    ri.resize((64, 64), Image.NEAREST).save(OUT / "reel_idle.png")
    print("Built 4 pixel-art 777 reel emblems")


def build_meta_ledger_bg():
    W, H = 480, 360
    im = Image.new("RGBA", (W, H), (22, 16, 13, 255))
    d = ImageDraw.Draw(im)

    # Subtle oiled-wood desk edge grain
    for y in range(0, H, 6):
        c = 20 + (y // 6 % 3) * 3
        d.line([(0, y), (W, y)], fill=(c + 6, c, c - 4, 255), width=2)

    # Open dark-slate shift ledger cover with warm brass border
    d.rectangle([8, 8, W - 9, H - 9], fill=(16, 20, 24, 255), outline=BRASS_DK, width=2)
    # Recessed dark ledger pages (high contrast >= 6:1 under amber/cyan/cream text)
    d.rectangle([14, 14, W - 15, H - 15], fill=SLATE_DK, outline=(46, 58, 66, 255), width=1)

    # Faint ruled register lines across the ledger page
    for y in range(36, H - 20, 20):
        d.line([(20, y), (W - 21, y)], fill=(25, 34, 41, 255), width=1)

    # Faint column dividers framing the 3 signature branches
    for bx in [W // 3, (W * 2) // 3]:
        d.line([(bx, 18), (bx, H - 19)], fill=(38, 48, 56, 255), width=1)
        d.line([(bx + 1, 18), (bx + 1, H - 19)], fill=(12, 16, 20, 255), width=1)

    # Stitched binding dots along top margin
    for sx in range(30, W - 26, 24):
        d.rectangle([sx, 11, sx + 8, 13], fill=BRASS_DK)

    # Brass corner brackets (tactile physical book feel)
    corners = [(8, 8, 1, 1), (W - 9, 8, -1, 1), (8, H - 9, 1, -1), (W - 9, H - 9, -1, -1)]
    for cx, cy, dx, dy in corners:
        d.line([(cx, cy), (cx + dx * 20, cy)], fill=BRASS_MID, width=3)
        d.line([(cx, cy), (cx, cy + dy * 20)], fill=BRASS_MID, width=3)
        rx0, rx1 = sorted([cx + dx * 3, cx + dx * 6])
        ry0, ry1 = sorted([cy + dy * 3, cy + dy * 6])
        d.rectangle([rx0, ry0, rx1, ry1], fill=BRASS_LT)

    # Subtle warm desk-lamp corner glow at top-left
    px = im.load()
    for y in range(H):
        for x in range(W):
            dist2 = (x / W) ** 2 + (y / H) ** 2
            if dist2 < 0.35:
                r, g, b, a = px[x, y]
                boost = int((0.35 - dist2) * 32)
                px[x, y] = (min(255, r + boost), min(255, g + int(boost * 0.72)), min(255, b + int(boost * 0.32)), a)

    im.save(OUT / "meta_ledger_bg.png")
    print(f"meta_ledger_bg.png: {im.size}")


if __name__ == "__main__":
    build_clean_machines()
    build_reel_emblems()
    build_meta_ledger_bg()
