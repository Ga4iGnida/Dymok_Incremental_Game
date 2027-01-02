#!/usr/bin/env python3
"""Generate original palette-locked pixel-art assets for DYM'OK V2 P1.

Strict §10 palette, crisp nearest pixels, ZERO blur, ZERO noise filters,
ZERO photo textures. Smoke stays strictly outside window & upper-right vent.
"""
from pathlib import Path
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parent.parent / "assets" / "v2"
OUT.mkdir(parents=True, exist_ok=True)

# §10 Core Palette
NIGHT = (16, 24, 32, 255)         # #101820
NIGHT_DEEP = (10, 15, 22, 255)    # #0A0F16
PANEL = (25, 41, 50, 255)         # #192932
PANEL_DK = (18, 30, 38, 255)      # #121E26
EDGE = (69, 97, 107, 255)         # #45616B
EDGE_LT = (104, 136, 146, 255)    # #688892
PAPER = (242, 230, 201, 255)      # #F2E6C9
PAPER_SH = (210, 195, 162, 255)   # #D2C3A2
PAPER_DK = (164, 148, 118, 255)   # #A49476
INK = (24, 33, 39, 255)           # #182127
AMBER = (255, 197, 101, 255)      # #FFC565
AMBER_DK = (204, 138, 52, 255)    # #CC8A34
AMBER_GLOW = (255, 220, 148, 255) # #FFDC94
CYAN = (120, 222, 201, 255)       # #78DEC9
CYAN_DK = (54, 134, 126, 255)     # #36867E
CYAN_DEEP = (28, 72, 74, 255)     # #1C484A
CORAL = (255, 145, 134, 255)      # #FF9186
CORAL_DK = (168, 66, 62, 255)     # #A8423E
SMOKE = (121, 109, 145, 255)      # #796D91
SMOKE_DK = (76, 68, 96, 255)      # #4C4460

# Derived material ramps
WALL_DK = (20, 32, 40, 255)
WALL_MID = (29, 44, 54, 255)
WALL_LT = (41, 61, 72, 255)
WOOD_DK = (36, 27, 23, 255)
WOOD_MID = (56, 42, 34, 255)
WOOD_LT = (78, 58, 45, 255)
WOOD_HI = (102, 77, 58, 255)
MAT_DK = (22, 48, 52, 255)
MAT_MID = (30, 65, 69, 255)
MAT_LINE = (44, 88, 92, 255)
MAT_EDGE = (66, 118, 120, 255)

KRAFT_DK = (106, 78, 50, 255)
KRAFT_MID = (156, 122, 82, 255)
KRAFT_LT = (196, 162, 118, 255)
KRAFT_HI = (222, 194, 150, 255)

FOIL_DK = (82, 95, 104, 255)
FOIL_MID = (138, 152, 162, 255)
FOIL_LT = (198, 210, 218, 255)

BRASS_DK = (120, 88, 40, 255)
BRASS_MID = (188, 146, 72, 255)
BRASS_LT = (240, 204, 122, 255)

STEEL_DK = (48, 60, 68, 255)
STEEL_MID = (86, 104, 114, 255)
STEEL_LT = (138, 158, 168, 255)
TRANSP = (0, 0, 0, 0)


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


def draw_tiny_glyphs(d, x, y, text, color):
    """Tiny 3x5 decorative pixel lettering (non-essential signage only)."""
    font = {
        "Д": ["01110", "01010", "01010", "11111", "10001"],
        "Ы": ["10001", "10001", "11101", "10101", "11101"],
        "М": ["10001", "11011", "10101", "10001", "10001"],
        "'": ["1", "1", "0", "0", "0"],
        "О": ["01110", "10001", "10001", "10001", "01110"],
        "К": ["1001", "1010", "1100", "1010", "1001"],
        "2": ["111", "001", "111", "100", "111"],
        "3": ["111", "001", "111", "001", "111"],
        "1": ["010", "110", "010", "010", "111"],
        "4": ["101", "101", "111", "001", "001"],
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


def gen_desk_room():
    """400x225 seated cashier 1-point perspective at Nemirovicha 156."""
    W, H = 400, 225
    img = Image.new("RGBA", (W, H), NIGHT)
    d = ImageDraw.Draw(img)

    # Back tiled concrete wall
    rect(d, 0, 0, W - 1, 126, WALL_MID)
    for y in range(0, 126, 16):
        d.line([(0, y), (W - 1, y)], fill=WALL_DK)
        off = 12 if (y // 16) % 2 else 0
        for x in range(off, W, 24):
            d.line([(x, y), (x, min(125, y + 15))], fill=WALL_DK)
    # Subtle top wainscot shadow & baseboard
    rect(d, 0, 0, W - 1, 8, PANEL_DK)
    rect(d, 0, 118, W - 1, 126, WALL_DK)
    d.line([(0, 117), (W - 1, 117)], fill=EDGE)

    # Perspective side walls
    d.polygon([(0, 0), (54, 0), (54, 126), (0, 146)], fill=WALL_DK)
    d.line([(54, 0), (54, 126)], fill=NIGHT_DEEP)
    d.polygon([(W - 1, 0), (W - 55, 0), (W - 55, 126), (W - 1, 146)], fill=WALL_DK)
    d.line([(W - 55, 0), (W - 55, 126)], fill=NIGHT_DEEP)

    # Upper-right wall vent (smoke exits strictly here & outside window)
    rect(d, 304, 18, 336, 40, NIGHT_DEEP, EDGE)
    for vy in range(22, 38, 4):
        d.line([(307, vy), (333, vy)], fill=PANEL)
        d.line([(307, vy + 1), (333, vy + 1)], fill=EDGE)

    # Wall clock locked at 23:14 (no countdown!)
    rect(d, 258, 18, 294, 42, PANEL_DK, EDGE)
    rect(d, 260, 20, 292, 40, NIGHT_DEEP)
    draw_tiny_glyphs(d, 265, 27, "23:14", CYAN)

    # Night window (top quarter: x=92..242, y=14..78)
    wx0, wy0, wx1, wy1 = 92, 14, 242, 78
    rect(d, wx0 - 4, wy0 - 4, wx1 + 4, wy1 + 4, PANEL_DK, EDGE)
    rect(d, wx0, wy0, wx1, wy1, NIGHT_DEEP)
    # Distant indigo sky band + snowy apartment skyline
    rect(d, wx0, wy0 + 18, wx1, wy1, (18, 26, 38, 255))
    rect(d, wx0 + 8, wy0 + 26, wx0 + 38, wy1, (13, 20, 29, 255))
    rect(d, wx0 + 46, wy0 + 16, wx0 + 84, wy1, (14, 22, 32, 255))
    rect(d, wx0 + 96, wy0 + 22, wx0 + 140, wy1, (12, 18, 28, 255))
    # Tiny lit windows
    for lx, ly in [(106, 46), (114, 54), (144, 38), (154, 48), (164, 38), (200, 44), (218, 52)]:
        rect(d, lx, ly, lx + 2, ly + 3, AMBER_DK)
    # Snowy road & bus stop shelter
    rect(d, wx0, 62, wx1, wy1, (38, 52, 62, 255))
    d.line([(wx0, 62), (wx1, 62)], fill=EDGE_LT)
    rect(d, 106, 52, 130, 62, PANEL_DK, EDGE)
    rect(d, 108, 54, 128, 60, (26, 40, 50, 255))
    # Streetlamp cone outside
    rect(d, 148, 30, 150, 62, EDGE)
    rect(d, 145, 29, 153, 31, AMBER)
    for r in range(1, 5):
        for gx in range(145 - r * 2, 154 + r * 2):
            blend_px(img, gx, 31 + r * 3, AMBER_GLOW, 0.08)
    # Departing white "Gazelle" van with red taillights!
    rect(d, 174, 50, 212, 63, PAPER_SH, INK)
    rect(d, 174, 50, 200, 54, PAPER)
    rect(d, 201, 51, 211, 57, NIGHT_DEEP) # windshield
    rect(d, 174, 59, 177, 62, CORAL)      # taillight
    rect(d, 179, 62, 185, 65, INK)        # rear wheel
    rect(d, 201, 62, 207, 65, INK)        # front wheel
    # Falling snow specks outside glass only
    for sx, sy in [(98, 22), (118, 34), (138, 20), (168, 28), (190, 22), (222, 32), (234, 44), (126, 48)]:
        px(img, sx, sy, PAPER)
    # Distant reflected neon sign in glass (decorative)
    draw_tiny_glyphs(d, 102, 20, "ДЫМ'ОК", CYAN_DK)
    # Window mullions & frost corners
    rect(d, 166, wy0, 168, wy1, PANEL_DK)
    rect(d, wx0, 44, wx1, 46, PANEL_DK)
    for fx, fy in [(93, 75), (94, 76), (96, 77), (240, 75), (239, 76), (237, 77)]:
        px(img, fx, fy, EDGE_LT)

    # Small shelf on left wall with 3 clean muted silhouette jars (non-interactive atmosphere)
    rect(d, 60, 88, 86, 91, WOOD_DK, NIGHT_DEEP)
    rect(d, 64, 78, 69, 87, STEEL_DK, INK)
    rect(d, 71, 80, 76, 87, PANEL_DK, INK)
    rect(d, 78, 76, 83, 87, WOOD_MID, INK)

    # Countertop / Desk surface (1-point perspective trapezoid)
    d.polygon([(0, 146), (54, 126), (345, 126), (W - 1, 146), (W - 1, H - 1), (0, H - 1)], fill=WOOD_MID)
    rect(d, 0, 146, W - 1, H - 1, WOOD_MID)
    # Perspective plank lines
    for i in range(-4, 5):
        tx = 200 + i * 36
        bx = 200 + i * 54
        d.line([(tx, 126), (bx, H - 1)], fill=WOOD_DK)
    # Counter front apron lip
    rect(d, 0, 212, W - 1, H - 1, WOOD_DK)
    d.line([(0, 212), (W - 1, 212)], fill=WOOD_LT)
    d.line([(0, 126), (W - 1, 126)], fill=WOOD_HI)

    # Clean dark-teal PVC cutting mat centered on the desk (x=96..304, y=132..204)
    d.polygon([(112, 134), (288, 134), (308, 204), (92, 204)], fill=MAT_DK, outline=INK)
    d.polygon([(114, 136), (286, 136), (304, 201), (96, 201)], fill=MAT_MID)
    # Crisp perspective mat grid
    for gy in [146, 158, 170, 182, 194]:
        t = (gy - 134) / 70.0
        lx = int(114 - 18 * t)
        rx = int(286 + 18 * t)
        d.line([(lx, gy), (rx, gy)], fill=MAT_LINE)
    for gi in range(-5, 6):
        d.line([(200 + gi * 15, 136), (200 + gi * 18, 201)], fill=MAT_LINE)
    d.line([(114, 136), (286, 136)], fill=MAT_EDGE)

    # Wired handset phone on far-left counter edge (subtle prop)
    rect(d, 16, 146, 56, 178, PANEL_DK, INK)
    rect(d, 20, 150, 52, 164, PANEL)
    # coiled cord leading off to side
    for cy in range(168, 196, 4):
        d.arc([12, cy, 22, cy + 5], 90, 270, fill=NIGHT_DEEP)
    # handset body
    rect(d, 14, 142, 58, 149, EDGE, INK)
    rect(d, 16, 143, 56, 145, EDGE_LT)

    # Empty metal intake tray on far-right edge
    d.polygon([(334, 138), (382, 138), (390, 172), (328, 172)], fill=STEEL_DK, outline=INK)
    d.polygon([(337, 141), (379, 141), (385, 168), (333, 168)], fill=PANEL_DK)
    d.line([(337, 141), (379, 141)], fill=STEEL_LT)

    # Hanging enamel lamp centered above mat
    rect(d, 198, 0, 201, 20, NIGHT_DEEP)
    d.polygon([(178, 34), (222, 34), (210, 20), (190, 20)], fill=PANEL_DK, outline=INK)
    rect(d, 182, 33, 218, 36, AMBER_GLOW)
    # Stepped warm lamp cone (clean pixel tint over mat only)
    for ly in range(126, 206):
        rad = 58 + int((ly - 126) * 0.65)
        for lx in range(max(0, 200 - rad), min(W, 200 + rad)):
            dist = abs(lx - 200)
            if dist < rad - 18:
                blend_px(img, lx, ly, AMBER_GLOW, 0.08)
            elif dist < rad:
                blend_px(img, lx, ly, AMBER, 0.04)

    img.save(OUT / "desk_room_v2.png")


def gen_title_facade():
    """400x225 night facade of Nemirovicha 156 with departing white Gazelle."""
    W, H = 400, 225
    img = Image.new("RGBA", (W, H), NIGHT_DEEP)
    d = ImageDraw.Draw(img)

    # Sky gradient bands (stepped pixel bands, zero blur)
    rect(d, 0, 0, W - 1, 50, (12, 18, 28, 255))
    rect(d, 0, 50, W - 1, 100, (16, 24, 34, 255))
    rect(d, 0, 100, W - 1, 150, (22, 32, 44, 255))

    # Distant panelka blocks
    rect(d, 14, 48, 86, 154, (14, 20, 29, 255))
    rect(d, 290, 38, 388, 154, (14, 20, 29, 255))
    for bx, by in [(24, 62), (40, 74), (62, 62), (308, 56), (332, 72), (360, 56), (324, 98)]:
        rect(d, bx, by, bx + 6, by + 8, AMBER_DK)

    # Main shop building facade (center-right for title text space on left)
    rect(d, 118, 66, 336, 162, WALL_MID, NIGHT_DEEP)
    rect(d, 114, 60, 340, 68, PANEL_DK, EDGE) # roof cornice
    # Glowing shop sign strip
    rect(d, 142, 74, 312, 96, PANEL_DK, CYAN)
    draw_tiny_glyphs(d, 194, 82, "ДЫМ'ОК", CYAN)
    # Doorway with warm interior glow
    rect(d, 160, 104, 202, 162, PANEL_DK, EDGE)
    rect(d, 164, 108, 198, 158, AMBER_DK)
    rect(d, 168, 114, 194, 148, AMBER)
    # Shop window reflecting snow
    rect(d, 218, 104, 304, 146, NIGHT_DEEP, EDGE)
    rect(d, 222, 108, 300, 142, (24, 44, 52, 255))
    d.line([(224, 112), (242, 140)], fill=CYAN_DK)

    # Snowy sidewalk & street
    rect(d, 0, 160, W - 1, 178, (48, 64, 74, 255))
    d.line([(0, 160), (W - 1, 160)], fill=EDGE_LT)
    rect(d, 0, 178, W - 1, H - 1, (20, 28, 36, 255))

    # White Gazelle van parked / pulling away
    rect(d, 226, 146, 342, 186, PAPER_SH, INK)
    rect(d, 226, 146, 310, 156, PAPER)
    rect(d, 310, 148, 338, 164, NIGHT_DEEP) # cab glass
    rect(d, 228, 170, 236, 178, CORAL)      # taillight
    rect(d, 240, 182, 260, 196, INK)
    rect(d, 245, 187, 255, 191, EDGE)
    rect(d, 308, 182, 328, 196, INK)
    rect(d, 313, 187, 323, 191, EDGE)

    # Distant streetlamp left
    rect(d, 82, 82, 86, 166, PANEL_DK)
    rect(d, 74, 80, 96, 84, AMBER_GLOW)
    for r in range(1, 7):
        for gx in range(74 - r * 3, 96 + r * 3):
            blend_px(img, gx, 86 + r * 4, AMBER, 0.06)

    # Crisp falling snowflakes
    for i in range(36):
        sx = (i * 53 + 17) % W
        sy = (i * 29 + 11) % 172
        px(img, sx, sy, PAPER if i % 2 else EDGE_LT)

    img.save(OUT / "title_facade_v2.png")


def gen_carrier_sleeve_closed():
    """128x84 crumpled kraft return sleeve with blue peeking tag & left pull-tab."""
    W, H = 128, 84
    img = Image.new("RGBA", (W, H), TRANSP)
    d = ImageDraw.Draw(img)

    # Contact shadow
    rect(d, 10, 74, 120, 79, (8, 14, 18, 170))
    # Main crumpled kraft body
    rect(d, 10, 14, 118, 74, KRAFT_MID, INK)
    # 3-step shading + folded flap seam
    rect(d, 12, 16, 116, 26, KRAFT_LT)
    rect(d, 12, 64, 116, 72, KRAFT_DK)
    d.line([(12, 27), (116, 27)], fill=KRAFT_DK)
    # Subtle crease lines & glued edge pinholes
    d.line([(28, 30), (42, 62)], fill=KRAFT_DK)
    d.line([(86, 30), (76, 56)], fill=KRAFT_LT)
    for hx in range(16, 114, 8):
        px(img, hx, 18, KRAFT_DK)
        px(img, hx, 70, INK)

    # Decorative faded return stamp mark (no critical text baked in)
    rect(d, 74, 42, 108, 60, None, CORAL_DK)
    d.line([(78, 48), (104, 48)], fill=CORAL_DK)
    d.line([(78, 54), (98, 54)], fill=CORAL_DK)

    # Blue return tag peeking under upper seam!
    rect(d, 48, 8, 82, 15, CYAN_DK, INK)
    rect(d, 50, 10, 80, 13, CYAN)

    # Tear-strip track across y=32..38
    rect(d, 10, 32, 118, 38, KRAFT_HI, INK)
    for tx in range(16, 114, 6):
        rect(d, tx, 34, tx + 2, 36, KRAFT_DK)

    # Distinct blue pull-tab ear sticking out on left side
    rect(d, 2, 29, 14, 41, CYAN, INK)
    rect(d, 4, 31, 12, 39, CYAN_DK)
    d.line([(6, 35), (10, 35)], fill=PAPER)
    d.line([(9, 32), (11, 35)], fill=PAPER)
    d.line([(9, 38), (11, 35)], fill=PAPER)

    img.save(OUT / "carrier_sleeve_closed.png")


def gen_carrier_sleeve_open():
    """128x84 torn-open sleeve splayed flat on dark backing."""
    W, H = 128, 84
    img = Image.new("RGBA", (W, H), TRANSP)
    d = ImageDraw.Draw(img)

    rect(d, 8, 72, 120, 79, (8, 14, 18, 170))
    # Torn outer sleeve back
    rect(d, 8, 12, 120, 72, KRAFT_DK, INK)
    # Interior cardboard liner
    rect(d, 14, 18, 114, 66, PANEL_DK, EDGE)
    # Ragged top torn flap edge
    for tx in range(10, 118, 4):
        th = 4 if (tx // 4) % 2 else 7
        rect(d, tx, 12, tx + 3, 12 + th, KRAFT_LT)
    # Hanging torn blue strip stub on right
    rect(d, 116, 26, 124, 36, CYAN_DK, INK)
    rect(d, 118, 28, 122, 34, CYAN)
    img.save(OUT / "carrier_sleeve_open.png")


def gen_item_005_foil():
    """96x96 item 005: crumpled hookah-bowl circular foil cutout + tiny price tag."""
    W, H = 96, 96
    img = Image.new("RGBA", (W, H), TRANSP)
    d = ImageDraw.Draw(img)

    # Soft pixel drop shadow
    d.ellipse([16, 62, 74, 82], fill=(8, 14, 18, 165))
    # Crumpled circular foil disc (3-step grey + sharp highlight + ragged rim)
    d.ellipse([14, 22, 72, 76], fill=FOIL_DK, outline=INK)
    d.ellipse([18, 25, 68, 71], fill=FOIL_MID)
    d.ellipse([22, 29, 60, 62], fill=FOIL_LT)
    # Ragged tear notches around edge
    for nx, ny in [(15, 42), (17, 56), (69, 36), (67, 58), (44, 22)]:
        rect(d, nx, ny, nx + 2, ny + 2, TRANSP)
    # Sharp 1px specular crease highlights
    d.line([(24, 36), (38, 44), (52, 34)], fill=PAPER)
    d.line([(30, 56), (46, 52), (58, 60)], fill=FOIL_DK)
    d.line([(26, 48), (42, 46)], fill=PAPER)
    # Classic punched hookah bowl pinholes!
    for hx, hy in [(32, 38), (40, 34), (48, 38), (36, 46), (44, 46), (52, 46),
                   (32, 54), (40, 58), (48, 54), (42, 40)]:
        rect(d, hx, hy, hx + 1, hy + 1, INK)
    # Store price tag tied with string on the right
    d.line([(66, 48), (76, 40)], fill=PAPER_SH)
    rect(d, 72, 22, 92, 50, PAPER, INK)
    rect(d, 74, 24, 90, 48, PAPER_SH)
    rect(d, 75, 25, 89, 32, CORAL)
    d.line([(76, 36), (87, 36)], fill=INK)
    d.line([(76, 41), (84, 41)], fill=INK)
    px(img, 76, 26, INK)
    img.save(OUT / "item_005_foil.png")


def gen_item_clean_bundle():
    """96x96 stack of 3 neatly sealed routine consumable return boxes."""
    W, H = 96, 96
    img = Image.new("RGBA", (W, H), TRANSP)
    d = ImageDraw.Draw(img)

    rect(d, 14, 72, 84, 80, (8, 14, 18, 165))
    # Bottom-left box
    rect(d, 14, 44, 52, 74, KRAFT_MID, INK)
    rect(d, 16, 46, 50, 52, KRAFT_LT)
    rect(d, 28, 44, 38, 74, CYAN_DK)
    # Bottom-right box
    rect(d, 46, 44, 82, 74, KRAFT_DK, INK)
    rect(d, 48, 46, 80, 52, KRAFT_MID)
    rect(d, 60, 44, 68, 74, CYAN_DK)
    # Top box
    rect(d, 28, 18, 68, 48, KRAFT_LT, INK)
    rect(d, 30, 20, 66, 28, KRAFT_HI)
    rect(d, 42, 18, 52, 48, CYAN)
    rect(d, 34, 33, 40, 40, PAPER, INK)
    img.save(OUT / "item_clean_bundle.png")


def gen_carrier_receipt_017():
    """120x112 dual receipt backdrop (actual text drawn cleanly via UI font)."""
    W, H = 120, 112
    img = Image.new("RGBA", (W, H), TRANSP)
    d = ImageDraw.Draw(img)

    # Dispenser roller bar at top
    rect(d, 6, 4, 114, 14, STEEL_DK, INK)
    rect(d, 10, 6, 110, 9, STEEL_LT)
    # Left receipt strip (NSK register)
    rect(d, 8, 14, 58, 102, PAPER, INK)
    rect(d, 10, 16, 56, 22, PANEL_DK)
    # Right carbon-copy strip (Krasny 45)
    rect(d, 62, 14, 112, 102, PAPER_SH, INK)
    rect(d, 64, 16, 110, 22, CORAL_DK)
    # Sawtooth bottom edges
    for rx in range(8, 58, 4):
        rect(d, rx, 102, rx + 2, 105, PAPER)
    for rx in range(62, 112, 4):
        rect(d, rx, 102, rx + 2, 105, PAPER_SH)
    img.save(OUT / "carrier_receipt_017.png")


def gen_item_017_receipt_pair():
    """96x96 paired carbon-copy + thermal receipt with crimson circled discrepancy."""
    W, H = 96, 96
    img = Image.new("RGBA", (W, H), TRANSP)
    d = ImageDraw.Draw(img)

    rect(d, 16, 76, 82, 84, (8, 14, 18, 165))
    # Back carbon copy
    rect(d, 34, 14, 78, 74, PAPER_SH, INK)
    rect(d, 36, 16, 76, 24, CORAL_DK)
    for ry in range(30, 64, 6):
        d.line([(40, ry), (70, ry)], fill=INK)
    # Front thermal receipt
    rect(d, 16, 20, 62, 80, PAPER, INK)
    rect(d, 18, 22, 60, 28, CYAN_DK)
    for ry in range(34, 66, 6):
        d.line([(22, ry), (54, ry)], fill=INK)
    # Highlighted crimson discrepancy oval
    d.ellipse([20, 44, 58, 58], outline=CORAL, width=2)
    # Paperclip at top-left
    rect(d, 26, 12, 34, 28, None, STEEL_LT)
    rect(d, 28, 14, 32, 24, None, STEEL_DK)
    img.save(OUT / "item_017_receipt_pair.png")


def gen_prop_clamp():
    """48x48 steel desk spring clamp."""
    img = Image.new("RGBA", (48, 48), TRANSP)
    d = ImageDraw.Draw(img)
    rect(d, 10, 36, 38, 42, (8, 14, 18, 160))
    rect(d, 12, 18, 36, 38, STEEL_MID, INK)
    rect(d, 14, 20, 34, 26, STEEL_LT)
    rect(d, 16, 6, 32, 18, CYAN_DK, INK)
    rect(d, 20, 8, 28, 16, CYAN)
    rect(d, 8, 24, 12, 32, AMBER_DK, INK)
    img.save(OUT / "prop_clamp.png")


def gen_prop_loupe():
    """48x48 brass-rimmed inspection loupe."""
    img = Image.new("RGBA", (48, 48), TRANSP)
    d = ImageDraw.Draw(img)
    d.ellipse([8, 36, 40, 44], fill=(8, 14, 18, 150))
    # Handle
    d.polygon([(30, 28), (42, 38), (38, 42), (26, 32)], fill=WOOD_LT, outline=INK)
    # Brass rim + cyan glass lens
    d.ellipse([8, 6, 34, 32], fill=BRASS_MID, outline=INK)
    d.ellipse([11, 9, 31, 29], fill=CYAN_DEEP, outline=BRASS_LT)
    d.line([(15, 15), (21, 12)], fill=PAPER)
    img.save(OUT / "prop_loupe.png")


def gen_prop_feeder():
    """64x48 shift-mate intake clip rail."""
    img = Image.new("RGBA", (64, 48), TRANSP)
    d = ImageDraw.Draw(img)
    rect(d, 6, 38, 58, 44, (8, 14, 18, 160))
    rect(d, 6, 14, 58, 38, PANEL_DK, INK)
    rect(d, 8, 16, 56, 22, EDGE)
    # 3 roller rollers
    for rx in [14, 28, 42]:
        rect(d, rx, 24, rx + 8, 34, STEEL_MID, INK)
        d.line([(rx + 1, 26), (rx + 7, 26)], fill=STEEL_LT)
    # Amber ready indicator LED
    rect(d, 50, 10, 56, 16, AMBER, INK)
    img.save(OUT / "prop_feeder.png")


if __name__ == "__main__":
    gen_desk_room()
    gen_title_facade()
    gen_carrier_sleeve_closed()
    gen_carrier_sleeve_open()
    gen_item_005_foil()
    gen_item_clean_bundle()
    gen_carrier_receipt_017()
    gen_item_017_receipt_pair()
    gen_prop_clamp()
    gen_prop_loupe()
    gen_prop_feeder()
    print(f"Generated 11 V2 P1 pixel-art PNGs in {OUT}")
