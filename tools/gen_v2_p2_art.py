#!/usr/bin/env python3
"""Generate upgraded original palette-locked pixel-art assets for DYM'OK V2 P2.

Strict §10 palette, crisp nearest pixels, ZERO blur, ZERO noise filters,
ZERO photo textures. Smoke stays strictly outside window & upper-right vent.
"""
from pathlib import Path
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parent.parent / "assets" / "v2"
OUT.mkdir(parents=True, exist_ok=True)

# §10 Core Palette
NIGHT = (16, 24, 32, 255)          # #101820
NIGHT_DEEP = (10, 15, 22, 255)     # #0A0F16
PANEL = (25, 41, 50, 255)          # #192932
PANEL_DK = (18, 30, 38, 255)       # #121E26
EDGE = (69, 97, 107, 255)          # #45616B
EDGE_LT = (104, 136, 146, 255)     # #688892
PAPER = (242, 230, 201, 255)       # #F2E6C9
PAPER_SH = (210, 195, 162, 255)    # #D2C3A2
PAPER_DK = (164, 148, 118, 255)    # #A49476
INK = (24, 33, 39, 255)            # #182127
AMBER = (255, 197, 101, 255)       # #FFC565
AMBER_DK = (204, 138, 52, 255)     # #CC8A34
AMBER_GLOW = (255, 220, 148, 255)  # #FFDC94
CYAN = (120, 222, 201, 255)        # #78DEC9
CYAN_DK = (54, 134, 126, 255)      # #36867E
CYAN_DEEP = (28, 72, 74, 255)      # #1C484A
CORAL = (255, 145, 134, 255)       # #FF9186
CORAL_DK = (168, 66, 62, 255)      # #A8423E
SMOKE = (121, 109, 145, 255)       # #796D91

# Derived material ramps
WALL_DK = (20, 32, 40, 255)
WALL_MID = (29, 44, 54, 255)
WALL_LT = (41, 61, 72, 255)
WALL_HI = (54, 78, 90, 255)
WOOD_VDK = (28, 20, 17, 255)
WOOD_DK = (42, 30, 24, 255)
WOOD_MID = (64, 46, 36, 255)
WOOD_LT = (88, 64, 48, 255)
WOOD_HI = (118, 86, 62, 255)
MAT_DK = (20, 46, 50, 255)
MAT_MID = (28, 63, 67, 255)
MAT_LINE = (44, 88, 92, 255)
MAT_EDGE = (68, 124, 126, 255)

KRAFT_DK = (102, 72, 46, 255)
KRAFT_MID = (154, 118, 78, 255)
KRAFT_LT = (196, 160, 114, 255)
KRAFT_HI = (224, 194, 150, 255)

CRATE_DK = (76, 56, 38, 255)
CRATE_MID = (118, 90, 62, 255)
CRATE_LT = (156, 124, 88, 255)

FOIL_DK = (78, 92, 102, 255)
FOIL_MID = (134, 148, 158, 255)
FOIL_LT = (198, 210, 218, 255)

BRASS_DK = (118, 84, 36, 255)
BRASS_MID = (188, 144, 68, 255)
BRASS_LT = (242, 206, 124, 255)

STEEL_DK = (44, 56, 64, 255)
STEEL_MID = (82, 102, 112, 255)
STEEL_LT = (138, 158, 168, 255)
OLIVE_DK = (52, 62, 44, 255)
OLIVE_MID = (78, 92, 66, 255)
OLIVE_LT = (114, 130, 96, 255)
SHADOW = (10, 16, 22, 150)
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
    d.rectangle([x0, y0, x1, y1], fill=fill, outline=outline)


def blend_px(img, x, y, col, alpha=0.22):
    if 0 <= x < img.width and 0 <= y < img.height:
        br, bg, bb, ba = img.getpixel((x, y))
        r = int(br * (1 - alpha) + col[0] * alpha)
        g = int(bg * (1 - alpha) + col[1] * alpha)
        b = int(bb * (1 - alpha) + col[2] * alpha)
        img.putpixel((x, y), (r, g, b, ba))


def dither_pool(img, cx, cy, rx, ry, col, strength=0.34):
    """Crisp Bayer-4x4 ordered dither lamp pool (zero blur!)."""
    for y in range(max(0, int(cy - ry)), min(img.height, int(cy + ry) + 1)):
        for x in range(max(0, int(cx - rx)), min(img.width, int(cx + rx) + 1)):
            nx = (x - cx) / max(1.0, rx)
            ny = (y - cy) / max(1.0, ry)
            dist = nx * nx + ny * ny
            if dist >= 1.0:
                continue
            level = (1.0 - dist)
            t = (BAYER4[y & 3][x & 3] + 0.5) / 16.0
            if level > t:
                band = 0.28 + 0.72 * level
                blend_px(img, x, y, col, strength * band)


def draw_tiny_glyphs(d, x, y, text, color):
    font = {
        "Д": ["01110", "01010", "01010", "11111", "10001"],
        "Ы": ["10001", "10001", "11101", "10101", "11101"],
        "М": ["10001", "11011", "10101", "10001", "10001"],
        "'": ["1", "1", "0", "0", "0"],
        "О": ["01110", "10001", "10001", "10001", "01110"],
        "К": ["1001", "1010", "1100", "1010", "1001"],
        "0": ["111", "101", "101", "101", "111"],
        "1": ["010", "110", "010", "010", "111"],
        "2": ["111", "001", "111", "100", "111"],
        "3": ["111", "001", "111", "001", "111"],
        "4": ["101", "101", "111", "001", "001"],
        "5": ["111", "100", "111", "001", "111"],
        "6": ["111", "100", "111", "101", "111"],
        "7": ["111", "001", "010", "010", "010"],
        "8": ["111", "101", "111", "101", "111"],
        "9": ["111", "101", "111", "001", "111"],
        ":": ["0", "1", "0", "1", "0"],
        "-": ["000", "000", "111", "000", "000"],
        "A": ["010", "101", "111", "101", "101"],
        "B": ["110", "101", "110", "101", "110"],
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
    """400x225 rich seated-cashier backroom at Nemirovicha 156."""
    W, H = 400, 225
    img = Image.new("RGBA", (W, H), NIGHT)
    d = ImageDraw.Draw(img)

    # Back tiled/brick concrete wall with subtle mortar variation
    rect(d, 0, 0, W - 1, 126, WALL_MID)
    for row_i, y in enumerate(range(0, 126, 12)):
        off = 12 if (row_i % 2) else 0
        for x in range(off - 24, W, 24):
            tone = WALL_LT if ((x * 7 + y * 13) % 11 == 0) else (WALL_DK if ((x * 3 + y * 5) % 9 == 0) else WALL_MID)
            rx0, rx1 = max(0, x + 1), min(W - 1, x + 23)
            if rx1 >= rx0:
                rect(d, rx0, y + 1, rx1, min(125, y + 11), tone)
            if (x * 5 + y * 11) % 13 == 0:
                lx0, lx1 = max(0, x + 2), min(W - 1, x + 14)
                if lx1 >= lx0:
                    d.line([(lx0, y + 2), (lx1, y + 2)], fill=WALL_HI)
        d.line([(0, y), (W - 1, y)], fill=WALL_DK)
    rect(d, 0, 0, W - 1, 7, PANEL_DK)
    rect(d, 0, 118, W - 1, 126, WALL_DK)
    d.line([(0, 117), (W - 1, 117)], fill=EDGE)

    # Perspective side walls
    d.polygon([(0, 0), (50, 0), (50, 126), (0, 148)], fill=WALL_DK)
    d.line([(50, 0), (50, 126)], fill=NIGHT_DEEP)
    d.polygon([(W - 1, 0), (W - 51, 0), (W - 51, 126), (W - 1, 148)], fill=WALL_DK)
    d.line([(W - 51, 0), (W - 51, 126)], fill=NIGHT_DEEP)

    # Left pegboard & Dym'OK shelf props (foil roll, clipboard, boxed packs)
    rect(d, 56, 36, 88, 88, PANEL_DK, EDGE)
    for py in range(42, 86, 6):
        for px_i in range(62, 86, 6):
            px(img, px_i, py, NIGHT_DEEP)
    # Foil roll dispenser on small shelf
    rect(d, 56, 94, 88, 97, WOOD_LT, INK)
    rect(d, 60, 82, 82, 93, FOIL_MID, INK)
    d.line([(61, 84), (81, 84)], fill=FOIL_LT)
    rect(d, 60, 88, 82, 90, FOIL_DK)
    # Tiny amber jar / tea mug
    rect(d, 80, 74, 85, 81, PAPER_SH, INK)
    rect(d, 80, 74, 85, 76, AMBER_DK)

    # Right wall shelf with stacked Dym'OK boxes & clipboard
    rect(d, 256, 56, 344, 60, WOOD_LT, INK)
    rect(d, 260, 42, 286, 55, KRAFT_MID, INK)
    rect(d, 262, 46, 284, 49, CYAN_DEEP)
    rect(d, 288, 36, 314, 55, CRATE_MID, INK)
    rect(d, 292, 42, 308, 45, PAPER_SH)
    # Hanging clipboard
    rect(d, 320, 68, 342, 102, KRAFT_DK, INK)
    rect(d, 323, 73, 339, 98, PAPER, INK)
    rect(d, 327, 66, 335, 71, STEEL_MID, INK)
    for ly in range(77, 94, 4):
        d.line([(326, ly), (336, ly)], fill=EDGE)

    # Upper-right wall vent (smoke exits strictly here & outside window)
    rect(d, 304, 14, 342, 38, NIGHT_DEEP, EDGE)
    for vy in range(18, 36, 4):
        d.line([(307, vy), (339, vy)], fill=PANEL)
        d.line([(307, vy + 1), (339, vy + 1)], fill=EDGE)

    # Wall clock locked at 23:14 (no countdown!)
    rect(d, 256, 14, 296, 38, PANEL_DK, EDGE)
    rect(d, 258, 16, 294, 36, NIGHT_DEEP)
    draw_tiny_glyphs(d, 263, 23, "23:14", CYAN)

    # Night window (x=94..246, y=12..82) with snowy road, Gazelle & ДЫМ'ОК reflection
    wx0, wy0, wx1, wy1 = 94, 12, 246, 82
    rect(d, wx0 - 4, wy0 - 4, wx1 + 4, wy1 + 4, PANEL_DK, EDGE)
    rect(d, wx0, wy0, wx1, wy1, NIGHT_DEEP)
    rect(d, wx0, wy0 + 18, wx1, wy1, (18, 26, 38, 255))
    # Distant apartment silhouettes
    rect(d, wx0 + 4, wy0 + 22, wx0 + 36, wy1, (13, 20, 29, 255))
    rect(d, wx0 + 42, wy0 + 14, wx0 + 82, wy1, (14, 22, 32, 255))
    rect(d, wx0 + 92, wy0 + 20, wx0 + 148, wy1, (12, 18, 28, 255))
    for lx, ly in [(106, 44), (116, 52), (144, 36), (156, 46), (168, 36), (202, 42), (222, 50), (232, 38)]:
        rect(d, lx, ly, lx + 2, ly + 3, AMBER_DK)
    # Streetlight glow & snow bank
    d.line([(wx0 + 48, wy0 + 28), (wx0 + 48, wy1 - 16)], fill=EDGE)
    rect(d, wx0 + 46, wy0 + 26, wx0 + 53, wy0 + 29, AMBER)
    dither_pool(img, wx0 + 49, wy0 + 40, 22, 16, AMBER_DK, 0.20)
    # Snowy road edge
    rect(d, wx0, wy1 - 17, wx1, wy1, (38, 50, 62, 255))
    rect(d, wx0, wy1 - 11, wx1, wy1 - 9, (64, 80, 94, 255))
    # White Gazelle cargo van parked outside
    gx, gy = wx0 + 96, wy1 - 24
    rect(d, gx, gy, gx + 34, gy + 11, PAPER_SH, INK)
    rect(d, gx + 34, gy + 3, gx + 43, gy + 11, PAPER_SH, INK)
    rect(d, gx + 36, gy + 4, gx + 41, gy + 7, CYAN_DEEP)
    rect(d, gx + 4, gy + 11, gx + 9, gy + 14, INK)
    rect(d, gx + 31, gy + 11, gx + 36, gy + 14, INK)
    rect(d, gx + 41, gy + 8, gx + 43, gy + 10, AMBER)
    # Subtle window mullion + ДЫМ'ОК reflection
    rect(d, (wx0 + wx1) // 2 - 2, wy0, (wx0 + wx1) // 2 + 2, wy1, PANEL_DK)
    draw_tiny_glyphs(d, wx0 + 12, wy0 + 8, "ДЫМ'ОК", CYAN_DK)
    # Falling snow specks inside window only
    for sx, sy in [(108, 28), (124, 58), (138, 24), (160, 64), (186, 30), (208, 54), (228, 26), (238, 46)]:
        px(img, sx, sy, PAPER_SH)
    # Exterior smoke wisp strictly inside window upper-left sky
    for ex, ey in [(wx0 + 16, wy0 + 18), (wx0 + 20, wy0 + 16), (wx0 + 26, wy0 + 16), (wx0 + 30, wy0 + 15)]:
        blend_px(img, ex, ey, SMOKE, 0.35)

    # Counter top oak plank perspective (y=122..224)
    d.polygon([(0, 146), (50, 122), (W - 51, 122), (W - 1, 146), (W - 1, H - 1), (0, H - 1)], fill=WOOD_MID)
    d.line([(50, 122), (W - 51, 122)], fill=WOOD_HI)
    d.line([(0, 146), (50, 122)], fill=WOOD_HI)
    d.line([(W - 1, 146), (W - 51, 122)], fill=WOOD_HI)
    # Wood plank seams & subtle grain streaks
    for py in [136, 154, 174, 198, 218]:
        d.line([(0, py), (W - 1, py)], fill=WOOD_DK)
        if py + 1 < H:
            d.line([(0, py + 1), (W - 1, py + 1)], fill=WOOD_LT)
    for gx_s, gy_s, gw in [(18, 162, 26), (34, 184, 34), (12, 206, 40), (318, 160, 46), (332, 186, 38), (308, 208, 52)]:
        d.line([(gx_s, gy_s), (gx_s + gw, gy_s)], fill=WOOD_VDK)
    # Counter edge brass nail heads
    for nx in [26, 78, 140, 260, 322, 374]:
        px(img, nx, 221, BRASS_MID)
        px(img, nx + 1, 221, BRASS_DK)

    # Dark-teal PVC cutting mat centered on counter (x=96..304, y=134..216)
    d.polygon([(94, 134), (306, 134), (324, 214), (76, 214)], fill=MAT_DK, outline=INK)
    d.polygon([(98, 137), (302, 137), (319, 211), (81, 211)], fill=MAT_MID, outline=MAT_EDGE)
    # Perspective grid lines on cutting mat
    for i in range(1, 9):
        t = i / 9.0
        tx = int(98 + (302 - 98) * t)
        bx = int(81 + (319 - 81) * t)
        d.line([(tx, 137), (bx, 211)], fill=MAT_LINE)
    for ry in [151, 166, 181, 196]:
        frac = (ry - 137) / (211 - 137)
        lx = int(98 - 17 * frac)
        rx = int(302 + 17 * frac)
        d.line([(lx, ry), (rx, ry)], fill=MAT_LINE)
    # Brass corner rivets on mat
    for cx, cy in [(101, 140), (299, 140), (85, 208), (315, 208)]:
        px(img, cx, cy, BRASS_MID)

    # Left-side corded phone handset (KRSK line ready visually, inactive in P2)
    rect(d, 16, 130, 56, 158, STEEL_DK, INK)
    rect(d, 20, 125, 52, 134, STEEL_MID, INK)
    rect(d, 22, 138, 42, 148, NIGHT_DEEP, EDGE)
    for cy_c in range(158, 188, 4):
        d.arc([16, cy_c, 26, cy_c + 5], 90, 270, fill=INK)

    # Upper-right 3-slot steel exception tray (receives deferred disputes)
    d.polygon([(318, 128), (382, 128), (390, 148), (324, 148)], fill=STEEL_DK, outline=INK)
    d.polygon([(322, 131), (379, 131), (385, 145), (327, 145)], fill=NIGHT_DEEP, outline=STEEL_MID)
    for sx_t in [342, 362]:
        d.line([(sx_t, 131), (sx_t + 3, 145)], fill=EDGE)

    # Lower-right built-in shredder slot
    d.polygon([(334, 178), (386, 178), (394, 202), (340, 202)], fill=STEEL_DK, outline=INK)
    rect(d, 344, 183, 382, 190, NIGHT_DEEP, EDGE)
    for tx in range(347, 380, 5):
        rect(d, tx, 185, tx + 2, 188, STEEL_MID)
    px(img, 346, 196, CYAN)

    # Hanging industrial desk lamp shade + crisp Bayer-dithered amber light pool!
    d.line([(200, 0), (200, 20)], fill=INK)
    d.line([(201, 0), (201, 20)], fill=STEEL_MID)
    d.polygon([(176, 36), (224, 36), (212, 20), (188, 20)], fill=PANEL_DK, outline=INK)
    rect(d, 182, 36, 218, 40, AMBER_GLOW)
    dither_pool(img, 200, 168, 118, 62, AMBER, 0.24)
    dither_pool(img, 200, 86, 56, 48, AMBER_GLOW, 0.14)

    img.save(OUT / "desk_room_v2.png")


def gen_title_facade():
    """400x225 night facade of Nemirovicha 156 with glowing window & Gazelle."""
    W, H = 400, 225
    img = Image.new("RGBA", (W, H), NIGHT)
    d = ImageDraw.Draw(img)

    # Night sky gradient bands
    rect(d, 0, 0, W - 1, 148, NIGHT_DEEP)
    rect(d, 0, 56, W - 1, 148, NIGHT)
    # Distant block apartments
    for bx0, by0, bx1 in [(12, 46, 86), (98, 28, 184), (210, 38, 300), (314, 52, 392)]:
        rect(d, bx0, by0, bx1, 150, (14, 21, 30, 255))
        for wy in range(by0 + 10, 138, 12):
            for wx in range(bx0 + 8, bx1 - 10, 14):
                if (wx * 3 + wy * 7) % 5 == 0:
                    rect(d, wx, wy, wx + 4, wy + 5, AMBER_DK)

    # Shop facade block (center-left)
    rect(d, 72, 92, 284, 178, WALL_MID, INK)
    rect(d, 68, 86, 288, 95, PANEL_DK, INK)
    # Cyan neon awning sign
    rect(d, 108, 72, 248, 90, NIGHT_DEEP, CYAN)
    draw_tiny_glyphs(d, 142, 78, "ДЫМ'ОК", CYAN)
    dither_pool(img, 178, 92, 78, 28, CYAN, 0.16)
    # Glowing interior window & door
    rect(d, 90, 106, 200, 162, AMBER_DK, INK)
    rect(d, 94, 110, 196, 158, AMBER_GLOW)
    rect(d, 94, 134, 196, 158, (142, 98, 52, 255))
    rect(d, 216, 104, 260, 178, PANEL_DK, INK)
    rect(d, 224, 112, 252, 142, AMBER_DK, INK)
    # Warm sidewalk spill
    dither_pool(img, 150, 176, 86, 26, AMBER, 0.22)

    # Snowy street & sidewalk
    rect(d, 0, 176, W - 1, 188, (54, 70, 84, 255))
    rect(d, 0, 188, W - 1, H - 1, (26, 36, 46, 255))
    for rx in range(18, W, 42):
        rect(d, rx, 206, rx + 20, 208, EDGE)

    # White Gazelle cargo van idling near door
    gx, gy = 258, 154
    rect(d, gx, gy, gx + 76, gy + 28, PAPER, INK)
    rect(d, gx + 76, gy + 8, gx + 96, gy + 28, PAPER, INK)
    rect(d, gx + 80, gy + 11, gx + 93, gy + 18, CYAN_DEEP, INK)
    rect(d, gx + 10, gy + 26, gx + 22, gy + 34, INK)
    rect(d, gx + 68, gy + 26, gx + 80, gy + 34, INK)
    rect(d, gx + 93, gy + 22, gx + 97, gy + 26, AMBER_GLOW)
    dither_pool(img, gx + 116, gy + 25, 24, 12, AMBER, 0.24)
    # Tail smoke strictly behind van exhaust
    for sx, sy in [(gx - 8, gy + 26), (gx - 14, gy + 24), (gx - 22, gy + 22)]:
        blend_px(img, sx, sy, SMOKE, 0.40)
        blend_px(img, sx + 1, sy, SMOKE, 0.35)

    # Crisp falling snowflakes
    for i in range(42):
        sx = (i * 97 + 19) % W
        sy = (i * 53 + 11) % 190
        px(img, sx, sy, PAPER_SH if i % 2 else WHITE_SOFT())

    img.save(OUT / "title_facade_v2.png")


def WHITE_SOFT():
    return (226, 232, 236, 255)


def gen_carrier_sleeve():
    """128x84 kraft return sleeve closed & open with contact shadow & barcode."""
    for is_open in [False, True]:
        img = Image.new("RGBA", (128, 84), TRANSP)
        d = ImageDraw.Draw(img)
        # Contact shadow
        rect(d, 10, 72, 122, 80, SHADOW)
        if not is_open:
            rect(d, 12, 12, 118, 74, KRAFT_MID, INK)
            rect(d, 14, 14, 116, 28, KRAFT_LT)
            rect(d, 14, 62, 116, 72, KRAFT_DK)
            # Shipping label & barcode
            rect(d, 48, 46, 108, 66, PAPER, INK)
            draw_barcode(d, 54, 52, 46, 8, INK)
            # Cyan pull-tab & tear strip (y=31..39)
            rect(d, 6, 30, 18, 41, CYAN, INK)
            rect(d, 18, 32, 118, 38, FOIL_MID, INK)
            d.line([(20, 34), (114, 34)], fill=FOIL_LT)
            # Subtle diagonal crease folds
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


def gen_carrier_tag_F():
    """128x92 return tag card with twin scratch-off metallic foil windows."""
    img = Image.new("RGBA", (128, 92), TRANSP)
    d = ImageDraw.Draw(img)
    # Contact shadow
    rect(d, 10, 80, 120, 88, SHADOW)
    # Thick cream tag card with clipped left corner & eyelet
    d.polygon([(20, 8), (118, 8), (118, 82), (10, 82), (10, 20)], fill=PAPER, outline=INK)
    rect(d, 12, 74, 116, 80, PAPER_SH)
    # Brass eyelet ring top-left
    d.ellipse([16, 16, 28, 28], fill=BRASS_MID, outline=INK)
    d.ellipse([20, 20, 24, 24], fill=NIGHT_DEEP)
    # Decorative header bar & barcode
    rect(d, 34, 14, 110, 24, PANEL_DK, INK)
    draw_tiny_glyphs(d, 40, 16, "006-019", AMBER)
    draw_barcode(d, 34, 68, 76, 8, INK)
    # Subtle window frames (live metallic foil/revealed text drawn dynamically by Godot!)
    rect(d, 20, 31, 61, 61, PAPER_DK, INK)
    rect(d, 67, 31, 108, 61, PAPER_DK, INK)
    img.save(OUT / "carrier_tag_F.png")


def gen_carrier_crate_P():
    """128x96 heavy transport crate closed & open with twin brass latches."""
    for is_open in [False, True]:
        img = Image.new("RGBA", (128, 96), TRANSP)
        d = ImageDraw.Draw(img)
        rect(d, 8, 82, 120, 92, SHADOW)
        if not is_open:
            rect(d, 10, 14, 118, 84, CRATE_MID, INK)
            rect(d, 12, 16, 116, 28, CRATE_LT)
            rect(d, 12, 72, 116, 82, CRATE_DK)
            # Horizontal wooden slats
            for sy in [38, 56]:
                d.line([(12, sy), (116, sy)], fill=CRATE_DK)
                d.line([(12, sy + 1), (116, sy + 1)], fill=CRATE_LT)
            # Steel corner brackets
            for cx, cy in [(10, 14), (108, 14), (10, 74), (108, 74)]:
                rect(d, cx, cy, cx + 10, cy + 10, STEEL_MID, INK)
                px(img, cx + 3, cy + 3, STEEL_LT)
                px(img, cx + 6, cy + 6, NIGHT_DEEP)
            # Seal wire recess across center
            rect(d, 44, 42, 84, 54, NIGHT_DEEP, EDGE)
            # Twin brass latch housings
            rect(d, 28, 60, 44, 72, BRASS_MID, INK)
            rect(d, 31, 63, 41, 69, BRASS_LT)
            rect(d, 84, 60, 100, 72, BRASS_MID, INK)
            rect(d, 87, 63, 97, 69, BRASS_LT)
        else:
            rect(d, 10, 26, 118, 86, CRATE_DK, INK)
            rect(d, 16, 30, 112, 70, PANEL_DK, INK)
            # Foam interior ribs
            for fy in range(36, 68, 8):
                d.line([(20, fy), (108, fy)], fill=NIGHT)
            # Open lid raised behind
            d.polygon([(10, 26), (118, 26), (112, 8), (16, 8)], fill=CRATE_LT, outline=INK)
        img.save(OUT / ("carrier_crate_P_open.png" if is_open else "carrier_crate_P.png"))


def _base_item(bg_halo=None):
    img = Image.new("RGBA", (96, 96), TRANSP)
    d = ImageDraw.Draw(img)
    if bg_halo:
        d.ellipse([14, 14, 82, 82], fill=bg_halo)
    return img, d


def gen_items():
    # 005 crumpled foil with bowl cap cutout
    img, d = _base_item()
    d.polygon([(18, 22), (76, 18), (82, 70), (22, 78)], fill=FOIL_MID, outline=INK)
    d.polygon([(22, 26), (72, 22), (66, 52), (24, 54)], fill=FOIL_LT)
    d.ellipse([36, 36, 60, 60], fill=NIGHT_DEEP, outline=INK)
    d.ellipse([39, 39, 57, 57], fill=PANEL_DK)
    rect(d, 56, 56, 80, 74, PAPER, INK)
    draw_tiny_glyphs(d, 60, 62, "005", CORAL_DK)
    img.save(OUT / "item_005_foil.png")

    # clean 3-pack consumables bundle
    img, d = _base_item()
    for off, col in [(16, KRAFT_DK), (10, KRAFT_MID), (4, KRAFT_LT)]:
        rect(d, 18 + off, 20 - off // 2, 62 + off, 70 - off // 2, col, INK)
    rect(d, 30, 32, 54, 52, CYAN_DK, INK)
    draw_tiny_glyphs(d, 35, 40, "3", WHITE_SOFT())
    img.save(OUT / "item_clean_bundle.png")

    # 017 receipt pair
    img, d = _base_item()
    rect(d, 18, 16, 54, 78, PAPER_SH, INK)
    rect(d, 42, 20, 78, 82, PAPER, INK)
    for ly in range(28, 72, 8):
        d.line([(24, ly), (46, ly)], fill=EDGE)
        d.line([(48, ly + 4), (72, ly + 4)], fill=CORAL_DK if ly == 44 else EDGE)
    img.save(OUT / "item_017_receipt_pair.png")

    # 003 receipt -404
    img, d = _base_item()
    rect(d, 26, 12, 70, 84, PAPER, INK)
    for ly in range(22, 74, 8):
        d.line([(32, ly), (64, ly)], fill=CORAL_DK if ly == 46 else EDGE)
    draw_tiny_glyphs(d, 34, 30, "03:17", INK)
    img.save(OUT / "item_003_receipt.png")

    # 004 pod "pulls itself"
    img, d = _base_item()
    rect(d, 34, 18, 62, 78, STEEL_MID, INK)
    rect(d, 38, 20, 58, 34, NIGHT_DEEP, INK)
    rect(d, 42, 46, 54, 52, CYAN, INK)
    rect(d, 36, 66, 60, 76, STEEL_DK)
    img.save(OUT / "item_004_pod.png")

    # 006 bottle "KRSK tear"
    img, d = _base_item()
    rect(d, 38, 16, 58, 28, CYAN_DK, INK)
    rect(d, 30, 28, 66, 80, CYAN, INK)
    rect(d, 34, 42, 62, 64, PAPER, INK)
    draw_tiny_glyphs(d, 38, 50, "006", INK)
    img.save(OUT / "item_006_bottle.png")

    # 010 discount card
    img, d = _base_item()
    rect(d, 14, 28, 82, 68, CORAL_DK, INK)
    rect(d, 14, 38, 82, 46, NIGHT_DEEP)
    rect(d, 22, 54, 56, 62, AMBER, INK)
    img.save(OUT / "item_010_card.png")

    # 012 tin can "2007"
    img, d = _base_item()
    d.ellipse([26, 18, 70, 32], fill=FOIL_LT, outline=INK)
    rect(d, 26, 25, 70, 74, STEEL_MID, INK)
    d.ellipse([26, 66, 70, 80], fill=STEEL_DK, outline=INK)
    rect(d, 28, 42, 68, 58, CORAL_DK)
    d.arc([38, 20, 52, 28], 180, 360, fill=INK) # crescent dent clue
    img.save(OUT / "item_012_can.png")

    # 013 stool leg with T. mark
    img, d = _base_item()
    rect(d, 22, 22, 74, 34, WOOD_LT, INK)
    rect(d, 28, 34, 36, 80, STEEL_MID, INK)
    rect(d, 60, 34, 68, 80, STEEL_MID, INK)
    rect(d, 34, 54, 62, 60, BRASS_MID, INK)
    img.save(OUT / "item_013_stool.png")

    # 016 sealed collector box
    img, d = _base_item()
    rect(d, 18, 22, 78, 74, CRATE_MID, INK)
    rect(d, 20, 24, 76, 36, CRATE_LT)
    rect(d, 38, 44, 58, 56, CORAL_DK, INK)
    draw_tiny_glyphs(d, 42, 48, "A", WHITE_SOFT())
    img.save(OUT / "item_016_box.png")

    # 019 trainee badge
    img, d = _base_item()
    rect(d, 26, 16, 70, 80, PAPER, INK)
    rect(d, 34, 24, 62, 48, PANEL_DK, INK)
    rect(d, 42, 29, 54, 41, EDGE_LT)
    d.line([(32, 58), (64, 58)], fill=INK)
    d.line([(32, 66), (56, 66)], fill=CYAN_DK)
    img.save(OUT / "item_019_badge.png")

    # 022 dead KKT terminal
    img, d = _base_item()
    rect(d, 22, 18, 74, 76, STEEL_DK, INK)
    rect(d, 28, 24, 68, 44, NIGHT_DEEP, CYAN)
    draw_tiny_glyphs(d, 34, 32, "022", CYAN)
    for ky in [52, 62]:
        for kx in [30, 42, 54]:
            rect(d, kx, ky, kx + 8, ky + 6, STEEL_LT, INK)
    img.save(OUT / "item_022_kkt.png")

    # 026 receipt spool
    img, d = _base_item()
    d.ellipse([24, 20, 72, 68], fill=PAPER, outline=INK)
    d.ellipse([38, 34, 58, 54], fill=PANEL_DK, outline=INK)
    rect(d, 50, 48, 82, 82, PAPER_SH, INK)
    d.line([(56, 60), (76, 60)], fill=CORAL_DK)
    img.save(OUT / "item_026_spool.png")

    # 032 two-faced coin
    img, d = _base_item()
    d.ellipse([20, 20, 76, 76], fill=BRASS_MID, outline=INK)
    d.ellipse([26, 26, 70, 70], fill=BRASS_LT, outline=BRASS_DK)
    d.line([(34, 36), (62, 60)], fill=INK)
    draw_tiny_glyphs(d, 41, 44, "77", INK)
    img.save(OUT / "item_032_coin.png")


def gen_props():
    # Clamp (48x48)
    img = Image.new("RGBA", (48, 48), TRANSP)
    d = ImageDraw.Draw(img)
    rect(d, 6, 36, 42, 42, SHADOW)
    rect(d, 8, 28, 40, 38, STEEL_DK, INK)
    rect(d, 10, 14, 18, 28, STEEL_MID, INK)
    rect(d, 30, 14, 38, 28, STEEL_MID, INK)
    rect(d, 10, 10, 38, 16, BRASS_MID, INK)
    d.line([(12, 12), (36, 12)], fill=BRASS_LT)
    img.save(OUT / "prop_clamp.png")

    # Loupe (48x48)
    img = Image.new("RGBA", (48, 48), TRANSP)
    d = ImageDraw.Draw(img)
    rect(d, 12, 36, 40, 42, SHADOW)
    d.line([(30, 28), (42, 40)], fill=WOOD_LT, width=5)
    d.ellipse([8, 6, 34, 32], fill=BRASS_MID, outline=INK)
    d.ellipse([12, 10, 30, 28], fill=CYAN_DEEP, outline=INK)
    d.line([(16, 14), (22, 14)], fill=CYAN)
    img.save(OUT / "prop_loupe.png")

    # Copier (48x48)
    img = Image.new("RGBA", (48, 48), TRANSP)
    d = ImageDraw.Draw(img)
    rect(d, 6, 36, 42, 42, SHADOW)
    rect(d, 8, 14, 40, 38, STEEL_MID, INK)
    rect(d, 12, 18, 36, 26, NIGHT_DEEP, CYAN)
    rect(d, 14, 30, 34, 36, PAPER, INK)
    img.save(OUT / "prop_copier.png")

    # Stand (48x48)
    img = Image.new("RGBA", (48, 48), TRANSP)
    d = ImageDraw.Draw(img)
    rect(d, 6, 38, 42, 44, SHADOW)
    rect(d, 8, 30, 40, 38, STEEL_DK, INK)
    rect(d, 14, 12, 34, 30, STEEL_MID, INK)
    rect(d, 18, 16, 30, 22, AMBER, INK)
    img.save(OUT / "prop_stand.png")

    # Feeder (64x48)
    img = Image.new("RGBA", (64, 48), TRANSP)
    d = ImageDraw.Draw(img)
    rect(d, 4, 38, 60, 44, SHADOW)
    rect(d, 6, 20, 58, 40, PANEL_DK, INK)
    rect(d, 8, 22, 56, 26, STEEL_LT)
    for rx in [14, 28, 42]:
        rect(d, rx, 29, rx + 8, 35, EDGE_LT, INK)
    rect(d, 48, 12, 54, 20, AMBER, INK)
    img.save(OUT / "prop_feeder.png")

    # Cart (64x48)
    img = Image.new("RGBA", (64, 48), TRANSP)
    d = ImageDraw.Draw(img)
    rect(d, 6, 38, 58, 44, SHADOW)
    rect(d, 10, 14, 52, 34, CRATE_MID, INK)
    rect(d, 12, 16, 50, 24, KRAFT_LT, INK)
    d.ellipse([12, 32, 22, 42], fill=INK)
    d.ellipse([40, 32, 50, 42], fill=INK)
    img.save(OUT / "prop_cart.png")

    # Splitter (48x48)
    img = Image.new("RGBA", (48, 48), TRANSP)
    d = ImageDraw.Draw(img)
    rect(d, 6, 36, 42, 42, SHADOW)
    rect(d, 8, 12, 40, 38, STEEL_DK, INK)
    d.line([(12, 34), (24, 20)], fill=CYAN, width=3)
    d.line([(24, 20), (36, 34)], fill=AMBER, width=3)
    img.save(OUT / "prop_splitter.png")

    # Link Frame (48x48)
    img = Image.new("RGBA", (48, 48), TRANSP)
    d = ImageDraw.Draw(img)
    rect(d, 8, 36, 40, 42, SHADOW)
    rect(d, 8, 10, 40, 36, CYAN_DK, INK)
    rect(d, 12, 14, 22, 32, PAPER, INK)
    rect(d, 26, 14, 36, 32, PAPER_SH, INK)
    img.save(OUT / "prop_frame.png")


if __name__ == "__main__":
    gen_desk_room()
    gen_title_facade()
    gen_carrier_sleeve()
    gen_carrier_tag_F()
    gen_carrier_crate_P()
    gen_items()
    gen_props()
    print(f"Generated {len(list(OUT.glob('*.png')))} PNGs in {OUT}")
