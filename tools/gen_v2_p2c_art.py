#!/usr/bin/env python3
"""Harmonize original ImageGen P2B desk art + project pixel assets for DYM'OK V2 P2c.

- Downsamples P2B-desk-art-original.png (1536x1024) via NEAREST to 768x512 (zero blur).
- Cleans and tints existing shredder_mk2.png as Auto-Opener machine (112x136).
- Quantizes & outlines existing parcel/item art into crisp unified pixel art with contact shadows.
"""
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "v2"
OUT.mkdir(parents=True, exist_ok=True)

DESK_SRC = Path("C:/Users/Rusla/Documents/Codex/2027-01-02/dymok-audit-continuation/outputs/P2B-desk-art-original.png")
ART = ROOT / "assets" / "art"

INK = (24, 18, 16, 255)
SHADOW = (12, 10, 12, 145)
CYAN = (120, 222, 201, 255)
CYAN_DK = (48, 128, 120, 255)
AMBER = (255, 197, 101, 255)
BRASS_MID = (192, 146, 66, 255)
BRASS_LT = (244, 210, 126, 255)
PAPER = (242, 230, 201, 255)
PAPER_SH = (204, 186, 150, 255)
PAPER_DK = (152, 134, 104, 255)
FOIL_DK = (76, 88, 98, 255)
FOIL_MID = (134, 148, 160, 255)
FOIL_LT = (204, 216, 224, 255)
CORAL_DK = (168, 66, 62, 255)
PANEL_DK = (22, 30, 36, 255)
EDGE = (74, 96, 104, 255)


def pixelize_rgba(im: Image.Image, target_w: int, target_h: int, colors: int = 32, outline: bool = True, warm_rim: bool = True) -> Image.Image:
    """Crisp BOX downsample + alpha-preserving palette quantize + 1px dark outline."""
    im = im.convert("RGBA")
    bbox = im.getbbox()
    if bbox:
        im = im.crop(bbox)
    # Fit inside target keeping aspect ratio
    iw, ih = im.size
    scale = min((target_w - 4) / max(1, iw), (target_h - 4) / max(1, ih))
    nw, nh = max(8, int(round(iw * scale))), max(8, int(round(ih * scale)))
    small = im.resize((nw, nh), Image.BOX)

    # Hard alpha mask (threshold 110)
    px = small.load()
    alpha_mask = [[px[x, y][3] > 110 for x in range(nw)] for y in range(nh)]

    # Quantize RGB portion cleanly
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
                    if (cpx[x - 1, y][3] > 0 or cpx[x + 1, y][3] > 0 or cpx[x, y - 1][3] > 0 or cpx[x, y + 1][3] > 0):
                        opx[x, y] = INK
        canvas = out_img
    return canvas


def add_shadow(im: Image.Image, pad_y: int = 5, inset: int = 10) -> Image.Image:
    w, h = im.size
    sh = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(sh)
    d.ellipse([inset, h - pad_y - 6, w - inset, h - 1], fill=SHADOW)
    return Image.alpha_composite(sh, im)


def build_desk_bg():
    src = Image.open(DESK_SRC).convert("RGB")
    # Crisp nearest downsample 1536x1024 -> 768x512 (zero blur!)
    ds = src.resize((768, 512), Image.NEAREST)
    ds.save(OUT / "desk_room_v2.png")
    print("desk_room_v2.png:", ds.size)


def build_auto_opener():
    src = Image.open(ART / "shredder_mk2.png").convert("RGBA")
    # Trim any stray 1px bright border artifact on right edge
    w, h = src.size
    px = src.load()
    for y in range(h):
        for x in range(max(0, w - 4), w):
            r, g, b, a = px[x, y]
            if a > 0 and r > 220 and g > 220 and b > 220:
                px[x, y] = (0, 0, 0, 0)
    out = pixelize_rgba(src, 112, 136, colors=36, outline=True, warm_rim=True)
    out = add_shadow(out, pad_y=6, inset=12)
    out.save(OUT / "prop_auto_opener.png")
    print("prop_auto_opener.png:", out.size)


def build_carriers_and_stacks():
    # L: Kraft sleeve from p0_wrap.png
    p0 = Image.open(ART / "parcels" / "p0_wrap.png").convert("RGBA")
    sl_closed = pixelize_rgba(p0, 160, 104, colors=36, outline=True)
    d = ImageDraw.Draw(sl_closed)
    # Crisp cyan tear strip & barcode right across upper-middle seam
    d.rectangle([10, 34, 24, 48], fill=CYAN, outline=INK)
    d.rectangle([24, 37, 148, 45], fill=FOIL_MID, outline=INK)
    d.line([(26, 39), (144, 39)], fill=FOIL_LT)
    d.rectangle([88, 60, 144, 80], fill=PAPER, outline=INK)
    for bx in range(94, 138, 4):
        d.rectangle([bx, 65, bx + (1 if bx % 8 == 0 else 2), 75], fill=INK)
    sl_closed = add_shadow(sl_closed, pad_y=6, inset=10)
    sl_closed.save(OUT / "carrier_sleeve_closed.png")

    # Open sleeve
    sl_open = pixelize_rgba(p0, 160, 104, colors=32, outline=True)
    do = ImageDraw.Draw(sl_open)
    do.rectangle([18, 22, 142, 60], fill=PANEL_DK, outline=INK)
    do.polygon([(14, 22), (146, 22), (138, 4), (22, 4)], fill=PAPER_DK, outline=INK)
    sl_open = add_shadow(sl_open, pad_y=6, inset=10)
    sl_open.save(OUT / "carrier_sleeve_open.png")

    st_l = pixelize_rgba(p0, 80, 56, colors=28, outline=True)
    dl = ImageDraw.Draw(st_l)
    dl.rectangle([10, 22, 68, 28], fill=CYAN, outline=INK)
    st_l = add_shadow(st_l, pad_y=4, inset=8)
    st_l.save(OUT / "stack_L.png")

    # F: Foil scratch tag using p1_wrap.png foil backing + crisp cream tag card
    p1 = Image.open(ART / "parcels" / "p1_wrap.png").convert("RGBA")
    f_card = Image.new("RGBA", (168, 104), (0, 0, 0, 0))
    foil_bg = pixelize_rgba(p1, 164, 98, colors=28, outline=True)
    f_card.paste(foil_bg, (2, 2), foil_bg)
    df = ImageDraw.Draw(f_card)
    df.polygon([(20, 12), (154, 12), (154, 88), (12, 88), (12, 24)], fill=PAPER, outline=INK)
    df.rectangle([14, 80, 152, 86], fill=PAPER_SH)
    df.ellipse([18, 18, 32, 32], fill=BRASS_MID, outline=INK)
    df.ellipse([22, 22, 28, 28], fill=PANEL_DK)
    df.rectangle([40, 18, 144, 28], fill=PANEL_DK, outline=INK)
    df.rectangle([44, 21, 90, 25], fill=AMBER)
    for zx in [22, 66, 110]:
        df.rectangle([zx, 36, zx + 36, 70], fill=PAPER_DK, outline=INK)
    f_card = add_shadow(f_card, pad_y=5, inset=12)
    f_card.save(OUT / "carrier_tag_F.png")

    st_f = pixelize_rgba(p1, 80, 56, colors=28, outline=True)
    df2 = ImageDraw.Draw(st_f)
    df2.rectangle([12, 12, 68, 44], fill=PAPER, outline=INK)
    for zx in [17, 33, 49]:
        df2.rectangle([zx, 20, zx + 11, 36], fill=FOIL_MID, outline=INK)
    st_f = add_shadow(st_f, pad_y=4, inset=8)
    st_f.save(OUT / "stack_F.png")

    # P: Strapped transport crate from p2_wrap.png + brass latches
    p2 = Image.open(ART / "parcels" / "p2_wrap.png").convert("RGBA")
    cr_closed = pixelize_rgba(p2, 160, 112, colors=36, outline=True)
    dp = ImageDraw.Draw(cr_closed)
    dp.rectangle([28, 80, 50, 96], fill=BRASS_MID, outline=INK)
    dp.rectangle([32, 84, 46, 92], fill=BRASS_LT)
    dp.rectangle([110, 80, 132, 96], fill=BRASS_MID, outline=INK)
    dp.rectangle([114, 84, 128, 92], fill=BRASS_LT)
    dp.rectangle([62, 16, 98, 28], fill=PANEL_DK, outline=EDGE)
    cr_closed = add_shadow(cr_closed, pad_y=6, inset=10)
    cr_closed.save(OUT / "carrier_crate_P.png")

    cr_open = pixelize_rgba(p2, 160, 112, colors=32, outline=True)
    dpo = ImageDraw.Draw(cr_open)
    dpo.rectangle([20, 26, 140, 86], fill=PANEL_DK, outline=INK)
    for fy in range(34, 82, 10):
        dpo.line([(26, fy), (134, fy)], fill=(38, 48, 56, 255))
    cr_open = add_shadow(cr_open, pad_y=6, inset=10)
    cr_open.save(OUT / "carrier_crate_P_open.png")

    st_p = pixelize_rgba(p2, 80, 56, colors=28, outline=True)
    dp2 = ImageDraw.Draw(st_p)
    dp2.rectangle([30, 24, 50, 38], fill=BRASS_MID, outline=INK)
    st_p = add_shadow(st_p, pad_y=4, inset=8)
    st_p.save(OUT / "stack_P.png")

    # C: Thermal receipt audit roll stack (shaded pixel cylinder)
    st_c = Image.new("RGBA", (80, 56), (0, 0, 0, 0))
    dc = ImageDraw.Draw(st_c)
    dc.rectangle([18, 12, 62, 46], fill=PAPER, outline=INK)
    dc.rectangle([48, 14, 61, 44], fill=PAPER_SH)
    dc.ellipse([18, 6, 62, 20], fill=PAPER_SH, outline=INK)
    dc.ellipse([30, 9, 50, 17], fill=PANEL_DK, outline=INK)
    for ly in [24, 31, 38]:
        dc.line([(24, ly), (54, ly)], fill=CORAL_DK if ly == 31 else EDGE)
    st_c = add_shadow(st_c, pad_y=4, inset=12)
    st_c.save(OUT / "stack_C.png")

    # Carrier C backing roll
    rc = Image.new("RGBA", (160, 104), (0, 0, 0, 0))
    drc = ImageDraw.Draw(rc)
    drc.rectangle([16, 10, 144, 94], fill=PANEL_DK, outline=CYAN)
    drc.rectangle([20, 14, 140, 20], fill=EDGE)
    rc.save(OUT / "carrier_roll_C.png")


def build_items():
    item_map = {
        "003": "dym_003.png",
        "004": "dym_004.png",
        "005": "dym_005.png",
        "006": "dym_006.png",
        "010": "dym_010.png",
        "012": "dym_012.png",
        "013": "dym_013.png",
        "016": "dym_016.png",
        "017": "dym_017.png",
        "019": "dym_019.png",
        "022": "dym_022.png",
        "026": "dym_026.png",
        "032": "dym_032.png",
    }
    name_map = {
        "003": "item_003_receipt.png",
        "004": "item_004_pod.png",
        "005": "item_005_foil.png",
        "006": "item_006_bottle.png",
        "010": "item_010_card.png",
        "012": "item_012_can.png",
        "013": "item_013_stool.png",
        "016": "item_016_box.png",
        "017": "item_017_receipt_pair.png",
        "019": "item_019_badge.png",
        "022": "item_022_kkt.png",
        "026": "item_026_spool.png",
        "032": "item_032_coin.png",
    }
    for iid, src_name in item_map.items():
        sp = ART / "items" / src_name
        if not sp.exists():
            continue
        im = Image.open(sp).convert("RGBA")
        # Crisp 48x48 -> 96x96 nearest pixel art with dark outline & warm rim
        small = pixelize_rgba(im, 48, 48, colors=32, outline=True, warm_rim=True)
        out = small.resize((96, 96), Image.NEAREST)
        out.save(OUT / name_map[iid])
    print("Harmonized", len(item_map), "item sprites")


if __name__ == "__main__":
    build_desk_bg()
    build_auto_opener()
    build_carriers_and_stacks()
    build_items()
    print(f"Total PNGs in {OUT}: {len(list(OUT.glob('*.png')))}")
