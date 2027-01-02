#!/usr/bin/env python3
"""Harmonize repo-local assets/art/ pixel assets for DYM'OK V2 P3.

- Rooms: krsk_room.png, slot_room.png (768x512 BOX), ending_a/b_scene.png (768x432 BOX).
- Props/Machines: krsk_tank.png (128x160), slot_cabinet.png (240x240) with outline + shadow.
- Carriers K & S: from p5_wrap.png / p4_wrap.png + stacks.
- Remaining 6 core clue item sprites: dym_014, 023, 035, 037, 040, 001 (48x48 -> 96x96 NEAREST).
"""
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
ART = ROOT / "assets" / "art"
OUT = ROOT / "assets" / "v2"
OUT.mkdir(parents=True, exist_ok=True)

INK = (24, 18, 16, 255)
SHADOW = (12, 10, 12, 150)
CYAN = (120, 222, 201, 255)
AMBER = (255, 197, 101, 255)
BRASS_MID = (192, 146, 66, 255)
BRASS_LT = (244, 210, 126, 255)
PANEL_DK = (22, 30, 36, 255)
EDGE = (74, 96, 104, 255)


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


def add_shadow(im: Image.Image, pad_y: int = 5, inset: int = 10) -> Image.Image:
    w, h = im.size
    sh = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(sh)
    d.ellipse([inset, h - pad_y - 6, w - inset, h - 1], fill=SHADOW)
    return Image.alpha_composite(sh, im)


def build_rooms_and_endings():
    rooms = [
        ("krsk_room.png", "krsk_room_v2.png", (768, 512)),
        ("slot_room.png", "slot_room_v2.png", (768, 512)),
        ("ending_a_scene.png", "ending_a_v2.png", (768, 432)),
        ("ending_b_scene.png", "ending_b_v2.png", (768, 432)),
    ]
    for src_name, dst_name, sz in rooms:
        src = ART / src_name
        if not src.exists():
            raise FileNotFoundError(f"Missing source art: {src}")
        im = Image.open(src).convert("RGB")
        # Crisp BOX downsample to unified pixel scale without blur
        ds = im.resize(sz, Image.BOX)
        ds.save(OUT / dst_name)
        print(f"{dst_name}: {ds.size}")


def detect_slot_reels(im: Image.Image):
    """Detect approximate dark recessed reel row in slot_cabinet_v2.png."""
    w, h = im.size
    px = im.load()
    row_dark = []
    for y in range(int(h * 0.25), int(h * 0.65)):
        dark = 0
        for x in range(int(w * 0.15), int(w * 0.72)):
            r, g, b, a = px[x, y]
            if a > 200 and (r + g + b) < 120:
                dark += 1
        row_dark.append((dark, y))
    if row_dark:
        best_dark, best_y = max(row_dark)
        print(f"slot_cabinet_v2 bbox={im.getbbox()} densest_dark_y={best_y} count={best_dark}")


def build_machines():
    # KRSK tank
    kt_src = ART / "krsk_tank.png"
    if not kt_src.exists():
        raise FileNotFoundError(f"Missing {kt_src}")
    kt = pixelize_rgba(Image.open(kt_src), 128, 160, colors=36, outline=True, warm_rim=True)
    kt = add_shadow(kt, pad_y=6, inset=16)
    kt.save(OUT / "krsk_tank_v2.png")
    print(f"krsk_tank_v2.png: {kt.size} bbox={kt.getbbox()}")

    # Slot 777 cabinet
    sc_src = ART / "slot_cabinet.png"
    if not sc_src.exists():
        raise FileNotFoundError(f"Missing {sc_src}")
    sc = pixelize_rgba(Image.open(sc_src), 240, 240, colors=40, outline=True, warm_rim=True)
    sc = add_shadow(sc, pad_y=6, inset=22)
    sc.save(OUT / "slot_cabinet_v2.png")
    print(f"slot_cabinet_v2.png: {sc.size}")
    detect_slot_reels(sc)


def build_carriers_K_S():
    # K: Equipment case from p5_wrap.png
    p5_src = ART / "parcels" / "p5_wrap.png"
    if not p5_src.exists():
        raise FileNotFoundError(f"Missing {p5_src}")
    p5 = Image.open(p5_src).convert("RGBA")

    k_closed = pixelize_rgba(p5, 160, 112, colors=36, outline=True)
    dk = ImageDraw.Draw(k_closed)
    # Two brass latches clearly readable at left & right edges
    dk.rectangle([26, 78, 50, 96], fill=BRASS_MID, outline=INK)
    dk.rectangle([30, 82, 46, 92], fill=BRASS_LT)
    dk.rectangle([110, 78, 134, 96], fill=BRASS_MID, outline=INK)
    dk.rectangle([114, 82, 130, 92], fill=BRASS_LT)
    k_closed = add_shadow(k_closed, pad_y=6, inset=10)
    k_closed.save(OUT / "carrier_case_K.png")

    k_open = pixelize_rgba(p5, 160, 112, colors=30, outline=True)
    dko = ImageDraw.Draw(k_open)
    dko.rectangle([18, 22, 142, 88], fill=PANEL_DK, outline=EDGE)
    for fy in range(30, 84, 9):
        dko.line([(24, fy), (136, fy)], fill=(36, 48, 56, 255))
    k_open = add_shadow(k_open, pad_y=6, inset=10)
    k_open.save(OUT / "carrier_case_K_open.png")

    st_k = pixelize_rgba(p5, 80, 56, colors=28, outline=True)
    dsk = ImageDraw.Draw(st_k)
    dsk.rectangle([18, 34, 28, 42], fill=BRASS_MID, outline=INK)
    dsk.rectangle([52, 34, 62, 42], fill=BRASS_MID, outline=INK)
    st_k = add_shadow(st_k, pad_y=4, inset=8)
    st_k.save(OUT / "stack_K.png")

    # S: Cross-city linked folder from p4_wrap.png
    p4_src = ART / "parcels" / "p4_wrap.png"
    if not p4_src.exists():
        raise FileNotFoundError(f"Missing {p4_src}")
    p4 = Image.open(p4_src).convert("RGBA")

    s_closed = pixelize_rgba(p4, 168, 108, colors=34, outline=True)
    ds = ImageDraw.Draw(s_closed)
    # Dual city bands: amber (NSK) left, cyan (KRSK) right
    ds.rectangle([14, 14, 80, 22], fill=AMBER, outline=INK)
    ds.rectangle([88, 14, 154, 22], fill=CYAN, outline=INK)
    s_closed = add_shadow(s_closed, pad_y=5, inset=10)
    s_closed.save(OUT / "carrier_link_S.png")

    s_open = pixelize_rgba(p4, 168, 108, colors=28, outline=True)
    dso = ImageDraw.Draw(s_open)
    dso.rectangle([20, 20, 148, 86], fill=PANEL_DK, outline=CYAN)
    s_open = add_shadow(s_open, pad_y=5, inset=10)
    s_open.save(OUT / "carrier_link_S_open.png")

    st_s = pixelize_rgba(p4, 80, 56, colors=28, outline=True)
    dss = ImageDraw.Draw(st_s)
    dss.rectangle([10, 12, 38, 18], fill=AMBER, outline=INK)
    dss.rectangle([42, 12, 70, 18], fill=CYAN, outline=INK)
    st_s = add_shadow(st_s, pad_y=4, inset=8)
    st_s.save(OUT / "stack_S.png")
    print("Built K and S carriers & stacks")


def build_items():
    item_map = {
        "dym_014.png": "item_014_vhs.png",
        "dym_023.png": "item_023_cctv.png",
        "dym_035.png": "item_035_cable.png",
        "dym_037.png": "item_037_price.png",
        "dym_040.png": "item_040_hatch.png",
        "dym_001.png": "item_001_crate.png",
    }
    for src_name, dst_name in item_map.items():
        sp = ART / "items" / src_name
        if not sp.exists():
            raise FileNotFoundError(f"Missing item sprite: {sp}")
        small = pixelize_rgba(Image.open(sp), 48, 48, colors=32, outline=True, warm_rim=True)
        out = small.resize((96, 96), Image.NEAREST)
        out.save(OUT / dst_name)
    print(f"Harmonized {len(item_map)} P3 core clue item sprites")


if __name__ == "__main__":
    build_rooms_and_endings()
    build_machines()
    build_carriers_K_S()
    build_items()
    print(f"Total PNGs in {OUT}: {len(list(OUT.glob('*.png')))}")
