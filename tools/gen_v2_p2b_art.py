#!/usr/bin/env python3
"""Generate high-craft original palette-locked pixel-art assets for DYM'OK V2 P2b.

Strict §10 palette with rich warm/cool material ramps, Bayer 4x4 dithering,
rim highlights, curved forms, and contact shadows.
ZERO blur, ZERO noise filters, ZERO photo textures.
Smoke stays strictly outside window & upper-right vent.
"""
from pathlib import Path
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parent.parent / "assets" / "v2"
OUT.mkdir(parents=True, exist_ok=True)

# §10 Palette + warm/cool ramps
NIGHT = (16, 24, 32, 255)
NIGHT_DEEP = (10, 15, 22, 255)
PANEL = (25, 41, 50, 255)
PANEL_DK = (18, 30, 38, 255)
EDGE = (69, 97, 107, 255)
EDGE_LT = (104, 136, 146, 255)
PAPER = (242, 230, 201, 255)
PAPER_SH = (210, 194, 160, 255)
PAPER_DK = (160, 142, 110, 255)
INK = (20, 28, 34, 255)
AMBER = (255, 197, 101, 255)
AMBER_DK = (204, 138, 52, 255)
AMBER_GLOW = (255, 224, 156, 255)
CYAN = (120, 222, 201, 255)
CYAN_DK = (48, 128, 120, 255)
CYAN_DEEP = (24, 68, 70, 255)
CORAL = (255, 145, 134, 255)
CORAL_DK = (168, 66, 62, 255)
SMOKE = (121, 109, 145, 255)

WALL_VDK = (16, 25, 32, 255)
WALL_DK = (22, 34, 44, 255)
WALL_MID = (32, 48, 58, 255)
WALL_LT = (44, 66, 78, 255)
WALL_HI = (60, 86, 98, 255)

WOOD_VDK = (26, 18, 14, 255)
WOOD_DK = (44, 30, 22, 255)
WOOD_MID = (68, 48, 36, 255)
WOOD_LT = (96, 68, 50, 255)
WOOD_HI = (128, 94, 66, 255)

MAT_DK = (18, 44, 48, 255)
MAT_MID = (28, 64, 68, 255)
MAT_LINE = (46, 92, 96, 255)
MAT_EDGE = (72, 132, 134, 255)

KRAFT_DK = (98, 70, 44, 255)
KRAFT_MID = (152, 116, 76, 255)
KRAFT_LT = (198, 162, 116, 255)
KRAFT_HI = (228, 198, 152, 255)

CRATE_DK = (72, 52, 34, 255)
CRATE_MID = (116, 86, 58, 255)
CRATE_LT = (158, 124, 86, 255)

FOIL_DK = (72, 86, 96, 255)
FOIL_MID = (132, 148, 160, 255)
FOIL_LT = (202, 214, 222, 255)

BRASS_DK = (116, 82, 32, 255)
BRASS_MID = (192, 146, 66, 255)
BRASS_LT = (244, 210, 126, 255)

STEEL_DK = (42, 54, 62, 255)
STEEL_MID = (82, 102, 112, 255)
STEEL_LT = (142, 164, 174, 255)
SHADOW = (8, 12, 18, 155)
TRANSP = (0, 0, 0, 0)

BAYER4 = (
    (0, 8, 2, 10),
    (12, 4, 14, 6),
    (3, 11, 1, 9),
    (15, 7, 13, 5),
)


def px(img, x, y, c):
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), c)


def rect(d, x0, y0, x1, y1, fill=None, outline=None):
    if x1 < x0 or y1 < y0:
        return
    d.rectangle([x0, y0, x1, y1], fill=fill, outline=outline)


def blend_px(img, x, y, col, alpha=0.22):
    if 0 <= x < img.width and 0 <= y < img.height:
        br, bg, bb, ba = img.getpixel((x, y))
        r = int(br * (1 - alpha) + col[0] * alpha)
        g = int(bg * (1 - alpha) + col[1] * alpha)
        b = int(bb * (1 - alpha) + col[2] * alpha)
        img.putpixel((x, y), (r, g, b, ba))


def dither_pool(img, cx, cy, rx, ry, col, strength=0.32):
    for y in range(max(0, int(cy - ry)), min(img.height, int(cy + ry) + 1)):
        for x in range(max(0, int(cx - rx)), min(img.width, int(cx + rx) + 1)):
            nx = (x - cx) / max(1.0, rx)
            ny = (y - cy) / max(1.0, ry)
            dist = nx * nx + ny * ny
            if dist >= 1.0:
                continue
            level = 1.0 - dist
            t = (BAYER4[y & 3][x & 3] + 0.5) / 16.0
            if level > t:
                blend_px(img, x, y, col, strength * (0.28 + 0.72 * level))


def draw_tiny(d, x, y, text, color):
    font = {
        "Д": ["01110", "01010", "01010", "11111", "10001"],
        "Ы": ["10001", "10001", "11101", "10101", "11101"],
        "М": ["10001", "11011", "10101", "10001", "10001"],
        "'": ["1", "1", "0", "0", "0"],
        "О": ["01110", "10001", "10001", "10001", "01110"],
        "К": ["1001", "1010", "1100", "1010", "1001"],
        "Л": ["0111", "0101", "0101", "0101", "1001"],
        "Ф": ["01110", "10101", "10101", "01110", "00100"],
        "П": ["1111", "1001", "1001", "1001", "1001"],
        "Ч": ["1001", "1001", "0111", "0001", "0001"],
        "0": ["111", "101", "101", "101", "111"],
        "1": ["010", "110", "010", "010", "111"],
        "2": ["111", "001", "111", "100", "111"],
        "3": ["111", "001", "111", "001", "111"],
        "4": ["101", "101", "111", "001", "001"],
        "5": ["111", "100", "111", "001", "111"],
        "7": ["111", "001", "010", "010", "010"],
        ":": ["0", "1", "0", "1", "0"],
    }
    cx = x
    for ch in text:
        g = font.get(ch)
        if not g:
            cx += 3
            continue
        for ry, row in enumerate(g):
            for rx, bit in enumerate(row):
                if bit == "1":
                    d.point((cx + rx, y + ry), fill=color)
        cx += len(g[0]) + 1


def draw_barcode(d, x, y, w, h, col=INK):
    cx = x
    pat = [2, 1, 1, 2, 1, 3, 1, 1, 2, 1, 2, 1, 1, 2]
    i = 0
    while cx < x + w - 1:
        bw = pat[i % len(pat)]
        if i % 2 == 0:
            rect(d, cx, y, min(x + w - 1, cx + bw - 1), y + h, col)
        cx += bw
        i += 1


def gen_desk_room():
    """400x225 atmospheric DYM'OK backroom with stock tray (left) & machine bay (right)."""
    W, H = 400, 225
    img = Image.new("RGBA", (W, H), NIGHT)
    d = ImageDraw.Draw(img)

    # Brick/plaster back wall with mortar depth
    rect(d, 0, 0, W - 1, 126, WALL_MID)
    for row_i, y in enumerate(range(0, 126, 10)):
        off = 11 if (row_i % 2) else 0
        for x in range(off - 22, W, 22):
            seed = (x * 7 + y * 13) % 17
            tone = WALL_LT if seed < 3 else (WALL_DK if seed > 12 else WALL_MID)
            rect(d, max(0, x + 1), y + 1, min(W - 1, x + 21), min(125, y + 9), tone)
            if seed == 1:
                d.line([(max(0, x + 2), y + 2), (min(W - 1, x + 14), y + 2)], fill=WALL_HI)
        d.line([(0, y), (W - 1, y)], fill=WALL_VDK)
    rect(d, 0, 0, W - 1, 6, PANEL_DK)
    rect(d, 0, 117, W - 1, 126, WALL_VDK)
    d.line([(0, 116), (W - 1, 116)], fill=EDGE)

    # Side walls with perspective shading
    d.polygon([(0, 0), (42, 0), (42, 124), (0, 146)], fill=WALL_DK)
    d.line([(42, 0), (42, 124)], fill=NIGHT_DEEP)
    d.polygon([(W - 1, 0), (W - 43, 0), (W - 43, 124), (W - 1, 146)], fill=WALL_DK)
    d.line([(W - 43, 0), (W - 43, 124)], fill=NIGHT_DEEP)

    # Left shelf: DYM'OK vape bottles, coal boxes, foil dispenser
    rect(d, 46, 72, 92, 76, WOOD_LT, INK)
    for bx, col in [(50, CYAN_DK), (58, CORAL_DK), (66, AMBER_DK), (74, STEEL_MID)]:
        rect(d, bx, 56, bx + 5, 71, col, INK)
        rect(d, bx + 1, 52, bx + 4, 55, INK)
        px(img, bx + 1, 58, PAPER_SH)
    rect(d, 82, 58, 90, 71, FOIL_MID, INK)
    d.line([(83, 60), (89, 60)], fill=FOIL_LT)
    # Lower pegboard hook rack
    rect(d, 46, 82, 92, 108, PANEL_DK, EDGE)
    for py in range(86, 106, 5):
        for px_i in range(51, 90, 6):
            px(img, px_i, py, NIGHT_DEEP)

    # Night window (x=100..248, y=10..84) with snowy street, bus stop, white Gazelle & ДЫМ'ОК neon reflection
    wx0, wy0, wx1, wy1 = 100, 10, 248, 84
    rect(d, wx0 - 4, wy0 - 4, wx1 + 4, wy1 + 4, PANEL_DK, EDGE)
    rect(d, wx0, wy0, wx1, wy1, NIGHT_DEEP)
    dither_pool(img, wx0 + 74, wy0 + 18, 84, 34, CYAN_DEEP, 0.25)
    # Apartment skyline
    for bx0, by0, bx1 in [(wx0 + 4, wy0 + 28, wx0 + 40), (wx0 + 46, wy0 + 18, wx0 + 86), (wx0 + 92, wy0 + 24, wx0 + 146)]:
        rect(d, bx0, by0, bx1, wy1 - 14, (13, 21, 30, 255))
    for lx, ly in [(112, 46), (124, 54), (154, 38), (168, 48), (176, 36), (206, 44), (222, 52), (236, 40)]:
        rect(d, lx, ly, lx + 2, ly + 3, AMBER_DK)
    # Streetlight & snowy road
    d.line([(wx0 + 46, wy0 + 28), (wx0 + 46, wy1 - 16)], fill=EDGE)
    rect(d, wx0 + 44, wy0 + 26, wx0 + 52, wy0 + 29, AMBER)
    dither_pool(img, wx0 + 48, wy0 + 40, 22, 16, AMBER_DK, 0.22)
    rect(d, wx0, wy1 - 16, wx1, wy1, (38, 52, 66, 255))
    rect(d, wx0, wy1 - 10, wx1, wy1 - 8, (74, 92, 108, 255))
    # White Gazelle cargo van outside
    gx, gy = wx0 + 96, wy1 - 24
    rect(d, gx, gy, gx + 34, gy + 11, PAPER, INK)
    rect(d, gx + 34, gy + 3, gx + 43, gy + 11, PAPER, INK)
    rect(d, gx + 36, gy + 4, gx + 41, gy + 7, CYAN_DEEP)
    rect(d, gx + 4, gy + 11, gx + 9, gy + 14, INK)
    rect(d, gx + 30, gy + 11, gx + 35, gy + 14, INK)
    rect(d, gx + 41, gy + 8, gx + 43, gy + 10, AMBER)
    # Mullion & neon reflection
    rect(d, (wx0 + wx1) // 2 - 2, wy0, (wx0 + wx1) // 2 + 2, wy1, PANEL_DK)
    draw_tiny(d, wx0 + 10, wy0 + 8, "ДЫМ'ОК", CYAN)
    for sx, sy in [(114, 26), (132, 54), (144, 22), (166, 60), (192, 28), (214, 52), (234, 24)]:
        px(img, sx, sy, PAPER_SH)
    # Exterior smoke wisp strictly inside window sky
    for ex, ey in [(wx0 + 14, wy0 + 18), (wx0 + 19, wy0 + 16), (wx0 + 25, wy0 + 16)]:
        blend_px(img, ex, ey, SMOKE, 0.36)

    # Right wall clock (23:14), vent, stocked cartons & clipboard
    rect(d, 258, 12, 298, 36, PANEL_DK, EDGE)
    rect(d, 260, 14, 296, 34, NIGHT_DEEP)
    draw_tiny(d, 265, 21, "23:14", CYAN)

    rect(d, 306, 12, 348, 36, NIGHT_DEEP, EDGE)
    for vy in range(16, 34, 4):
        d.line([(309, vy), (345, vy)], fill=PANEL)
        d.line([(309, vy + 1), (345, vy + 1)], fill=EDGE)

    rect(d, 258, 56, 348, 60, WOOD_LT, INK)
    rect(d, 262, 42, 288, 55, KRAFT_MID, INK)
    rect(d, 264, 46, 286, 49, CYAN_DK)
    rect(d, 292, 37, 320, 55, CRATE_MID, INK)
    rect(d, 296, 42, 314, 45, PAPER_SH)
    rect(d, 324, 42, 344, 55, CORAL_DK, INK)
    # Hanging manifest clipboard
    rect(d, 320, 68, 344, 102, KRAFT_DK, INK)
    rect(d, 323, 73, 341, 98, PAPER, INK)
    rect(d, 328, 66, 336, 71, STEEL_MID, INK)
    for ly in range(77, 94, 4):
        d.line([(326, ly), (338, ly)], fill=EDGE)

    # Thick weathered oak counter (y=120..224)
    d.polygon([(0, 144), (42, 120), (W - 43, 120), (W - 1, 144), (W - 1, H - 1), (0, H - 1)], fill=WOOD_MID)
    d.line([(42, 120), (W - 43, 120)], fill=WOOD_HI)
    d.line([(0, 144), (42, 120)], fill=WOOD_HI)
    d.line([(W - 1, 144), (W - 43, 120)], fill=WOOD_HI)
    for py in [136, 156, 178, 200, 218]:
        d.line([(0, py), (W - 1, py)], fill=WOOD_DK)
        d.line([(0, py + 1), (W - 1, py + 1)], fill=WOOD_LT)
    for gx_s, gy_s, gw in [(12, 166, 32), (24, 190, 28), (332, 164, 44), (316, 188, 36), (340, 208, 42)]:
        d.line([(gx_s, gy_s), (gx_s + gw, gy_s)], fill=WOOD_VDK)
    # Brass counter edge rivets
    for nx in [22, 68, 128, 272, 332, 378]:
        px(img, nx, 221, BRASS_LT)
        px(img, nx + 1, 221, BRASS_DK)

    # LEFT: Wooden stock tray for physical bought stacks!
    d.polygon([(8, 128), (94, 128), (84, 212), (2, 212)], fill=WOOD_DK, outline=INK)
    d.polygon([(12, 132), (89, 132), (80, 208), (7, 208)], fill=WOOD_VDK, outline=WOOD_LT)
    d.line([(10, 170), (84, 170)], fill=WOOD_MID)

    # CENTER: Dark-teal PVC cutting mat with brass corners
    d.polygon([(104, 130), (298, 130), (314, 214), (88, 214)], fill=MAT_DK, outline=INK)
    d.polygon([(108, 133), (294, 133), (309, 211), (93, 211)], fill=MAT_MID, outline=MAT_EDGE)
    for i in range(1, 9):
        t = i / 9.0
        tx = int(108 + (294 - 108) * t)
        bx = int(93 + (309 - 93) * t)
        d.line([(tx, 133), (bx, 211)], fill=MAT_LINE)
    for ry in [148, 164, 180, 196]:
        frac = (ry - 133) / (211 - 133)
        lx = int(108 - 15 * frac)
        rx = int(294 + 15 * frac)
        d.line([(lx, ry), (rx, ry)], fill=MAT_LINE)
    for cx, cy in [(111, 136), (291, 136), (96, 208), (306, 208)]:
        px(img, cx, cy, BRASS_LT)

    # RIGHT: Steel Auto-Opener Machine Bay pad
    d.polygon([(310, 132), (392, 132), (398, 212), (320, 212)], fill=STEEL_DK, outline=INK)
    d.polygon([(314, 136), (388, 136), (393, 208), (324, 208)], fill=PANEL_DK, outline=EDGE)
    for sy in range(148, 204, 14):
        d.line([(318, sy), (389, sy)], fill=NIGHT_DEEP)

    # Hanging tungsten industrial lamp + rich Bayer-dithered amber pool
    d.line([(201, 0), (201, 18)], fill=INK)
    d.line([(202, 0), (202, 18)], fill=STEEL_MID)
    d.polygon([(176, 36), (226, 36), (214, 18), (188, 18)], fill=PANEL_DK, outline=INK)
    rect(d, 182, 36, 220, 40, AMBER_GLOW)
    dither_pool(img, 201, 168, 122, 64, AMBER, 0.25)
    dither_pool(img, 201, 86, 60, 46, AMBER_GLOW, 0.14)

    img.save(OUT / "desk_room_v2.png")


def gen_stacks_and_auto():
    """Physical desk stack sprites (64x48) + Auto-Opener machine (80x68)."""
    # L stack (kraft sleeves)
    img = Image.new("RGBA", (64, 48), TRANSP)
    d = ImageDraw.Draw(img)
    rect(d, 8, 36, 56, 44, SHADOW)
    rect(d, 10, 10, 54, 38, KRAFT_MID, INK)
    rect(d, 12, 12, 52, 20, KRAFT_LT)
    rect(d, 10, 20, 54, 24, CYAN, INK)
    rect(d, 26, 27, 48, 35, PAPER, INK)
    draw_tiny(d, 15, 29, "Л", INK)
    img.save(OUT / "stack_L.png")

    # F stack (foil scratch cards)
    img = Image.new("RGBA", (64, 48), TRANSP)
    d = ImageDraw.Draw(img)
    rect(d, 8, 36, 56, 44, SHADOW)
    rect(d, 10, 10, 54, 38, PAPER, INK)
    rect(d, 10, 10, 54, 16, PANEL_DK, INK)
    for sx in [16, 28, 40]:
        rect(d, sx, 20, sx + 9, 32, FOIL_MID, INK)
        d.line([(sx + 1, 22), (sx + 7, 22)], fill=FOIL_LT)
    draw_tiny(d, 13, 11, "Ф", AMBER)
    img.save(OUT / "stack_F.png")

    # P stack (slatted transport crate)
    img = Image.new("RGBA", (64, 48), TRANSP)
    d = ImageDraw.Draw(img)
    rect(d, 8, 38, 56, 45, SHADOW)
    rect(d, 10, 8, 54, 40, CRATE_MID, INK)
    rect(d, 12, 10, 52, 18, CRATE_LT)
    rect(d, 10, 8, 16, 14, STEEL_MID, INK)
    rect(d, 48, 8, 54, 14, STEEL_MID, INK)
    rect(d, 24, 22, 40, 32, BRASS_MID, INK)
    draw_tiny(d, 18, 24, "П", PAPER)
    img.save(OUT / "stack_P.png")

    # C stack (thermal audit roll)
    img = Image.new("RGBA", (64, 48), TRANSP)
    d = ImageDraw.Draw(img)
    rect(d, 10, 38, 54, 45, SHADOW)
    rect(d, 16, 8, 48, 38, PAPER, INK)
    d.ellipse([16, 4, 48, 14], fill=PAPER_SH, outline=INK)
    d.ellipse([26, 7, 38, 11], fill=PANEL_DK, outline=INK)
    for ly in [18, 24, 30]:
        d.line([(20, ly), (44, ly)], fill=CORAL_DK if ly == 24 else EDGE)
    draw_tiny(d, 12, 20, "Ч", CYAN)
    img.save(OUT / "stack_C.png")

    # Tabletop Auto-Opener machine (80x68)
    img = Image.new("RGBA", (80, 68), TRANSP)
    d = ImageDraw.Draw(img)
    rect(d, 6, 54, 74, 64, SHADOW)
    # Main steel housing
    rect(d, 8, 18, 72, 56, STEEL_DK, INK)
    rect(d, 10, 20, 70, 32, STEEL_MID)
    d.line([(12, 21), (68, 21)], fill=STEEL_LT)
    # Brass input hopper on top
    d.polygon([(18, 6), (62, 6), (56, 20), (24, 20)], fill=BRASS_MID, outline=INK)
    d.line([(22, 8), (58, 8)], fill=BRASS_LT)
    # Conveyor rollers & slot
    rect(d, 16, 36, 64, 48, NIGHT_DEEP, EDGE)
    for rx in [22, 34, 46, 58]:
        d.ellipse([rx - 4, 38, rx + 4, 46], fill=EDGE_LT, outline=INK)
    # Status lamps
    rect(d, 14, 24, 20, 29, CYAN, INK)
    rect(d, 60, 24, 66, 29, AMBER, INK)
    # Rubber feet
    rect(d, 12, 56, 22, 61, INK)
    rect(d, 58, 56, 68, 61, INK)
    img.save(OUT / "prop_auto_opener.png")


def gen_carriers():
    # Carrier L sleeves (128x84)
    for is_open in [False, True]:
        img = Image.new("RGBA", (128, 84), TRANSP)
        d = ImageDraw.Draw(img)
        rect(d, 10, 72, 122, 80, SHADOW)
        if not is_open:
            rect(d, 12, 12, 118, 74, KRAFT_MID, INK)
            rect(d, 14, 14, 116, 28, KRAFT_LT)
            rect(d, 14, 62, 116, 72, KRAFT_DK)
            rect(d, 48, 46, 108, 66, PAPER, INK)
            draw_barcode(d, 54, 52, 46, 8, INK)
            rect(d, 6, 30, 18, 41, CYAN, INK)
            rect(d, 18, 32, 118, 38, FOIL_MID, INK)
            d.line([(20, 34), (114, 34)], fill=FOIL_LT)
            d.line([(26, 16), (40, 28)], fill=KRAFT_DK)
            d.line([(92, 42), (110, 70)], fill=KRAFT_DK)
        else:
            rect(d, 12, 20, 118, 74, KRAFT_DK, INK)
            rect(d, 16, 24, 114, 42, NIGHT_DEEP)
            rect(d, 14, 44, 116, 72, KRAFT_MID)
            d.polygon([(12, 20), (118, 20), (112, 6), (18, 6)], fill=KRAFT_LT, outline=INK)
            rect(d, 50, 50, 108, 66, PAPER_SH, INK)
            draw_barcode(d, 55, 54, 44, 8, INK)
        img.save(OUT / ("carrier_sleeve_open.png" if is_open else "carrier_sleeve_closed.png"))

    # Carrier F 3-zone scratch tag (144x92)
    img = Image.new("RGBA", (144, 92), TRANSP)
    d = ImageDraw.Draw(img)
    rect(d, 10, 80, 134, 88, SHADOW)
    d.polygon([(20, 8), (134, 8), (134, 82), (10, 82), (10, 20)], fill=PAPER, outline=INK)
    rect(d, 12, 74, 132, 80, PAPER_SH)
    d.ellipse([16, 15, 28, 27], fill=BRASS_MID, outline=INK)
    d.ellipse([20, 19, 24, 23], fill=NIGHT_DEEP)
    rect(d, 34, 14, 124, 24, PANEL_DK, INK)
    draw_tiny(d, 40, 16, "ДЫМ'ОК", AMBER)
    draw_barcode(d, 34, 68, 86, 8, INK)
    # 3 recessed metallic scratch zones
    for zx in [18, 56, 94]:
        rect(d, zx, 31, zx + 32, 61, PAPER_DK, INK)
    img.save(OUT / "carrier_tag_F.png")

    # Carrier P crate closed/open (128x96)
    for is_open in [False, True]:
        img = Image.new("RGBA", (128, 96), TRANSP)
        d = ImageDraw.Draw(img)
        rect(d, 8, 82, 120, 92, SHADOW)
        if not is_open:
            rect(d, 10, 14, 118, 84, CRATE_MID, INK)
            rect(d, 12, 16, 116, 28, CRATE_LT)
            rect(d, 12, 72, 116, 82, CRATE_DK)
            for sy in [38, 56]:
                d.line([(12, sy), (116, sy)], fill=CRATE_DK)
                d.line([(12, sy + 1), (116, sy + 1)], fill=CRATE_LT)
            for cx, cy in [(10, 14), (108, 14), (10, 74), (108, 74)]:
                rect(d, cx, cy, cx + 10, cy + 10, STEEL_MID, INK)
                px(img, cx + 3, cy + 3, STEEL_LT)
            rect(d, 44, 42, 84, 54, NIGHT_DEEP, EDGE)
            rect(d, 26, 62, 42, 74, BRASS_MID, INK)
            rect(d, 86, 62, 102, 74, BRASS_MID, INK)
        else:
            rect(d, 10, 26, 118, 86, CRATE_DK, INK)
            rect(d, 16, 30, 112, 70, PANEL_DK, INK)
            for fy in range(36, 68, 8):
                d.line([(20, fy), (108, fy)], fill=NIGHT)
            d.polygon([(10, 26), (118, 26), (112, 8), (16, 8)], fill=CRATE_LT, outline=INK)
        img.save(OUT / ("carrier_crate_P_open.png" if is_open else "carrier_crate_P.png"))

    # Dud / crushed damaged item sprite (96x96)
    img = Image.new("RGBA", (96, 96), TRANSP)
    d = ImageDraw.Draw(img)
    d.polygon([(20, 28), (74, 22), (80, 72), (24, 78)], fill=WALL_DK, outline=INK)
    d.line([(26, 34), (70, 68)], fill=CORAL_DK, width=4)
    d.line([(70, 30), (28, 72)], fill=CORAL, width=2)
    rect(d, 34, 42, 62, 58, PAPER_DK, INK)
    img.save(OUT / "item_dud_trash.png")


if __name__ == "__main__":
    gen_desk_room()
    gen_stacks_and_auto()
    gen_carriers()
    print(f"Total PNGs in {OUT}: {len(list(OUT.glob('*.png')))}")
