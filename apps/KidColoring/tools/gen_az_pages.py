#!/usr/bin/env python3
"""Generate 52 unique A–Z coloring-book PNG pages (26 dino + 26 fairy).
Bold closed outlines on white for flood-fill. Reuses refined silhouettes per letter.
"""
import math, os, struct, zlib

OUT = os.path.join(os.path.dirname(__file__), "..", "public", "pages")
W, H = 768, 1024

def chunk(tag, payload):
    return struct.pack(">I", len(payload)) + tag + payload + struct.pack(">I", zlib.crc32(tag + payload) & 0xffffffff)

def save_rgb(path, pixels):
    # pixels: list of H rows, each bytes length W*3
    rows = []
    for y in range(H):
        rows.append(b"\x00" + pixels[y])
    ihdr = struct.pack(">IIBBBBB", W, H, 8, 2, 0, 0, 0)
    blob = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", zlib.compress(b"".join(rows), 9)) + chunk(b"IEND", b"")
    open(path, "wb").write(blob)

class Canvas:
    def __init__(self):
        self.pix = [bytearray([255, 255, 255]) * W for _ in range(H)]

    def set(self, x, y, rgb=(10, 10, 10)):
        if 0 <= x < W and 0 <= y < H:
            i = x * 3
            self.pix[y][i:i+3] = bytes(rgb)

    def line(self, x0, y0, x1, y1, thick=6):
        x0, y0, x1, y1 = int(x0), int(y0), int(x1), int(y1)
        dx, dy = abs(x1 - x0), abs(y1 - y0)
        sx = 1 if x0 < x1 else -1
        sy = 1 if y0 < y1 else -1
        err = dx - dy
        while True:
            for oy in range(-thick // 2, thick // 2 + 1):
                for ox in range(-thick // 2, thick // 2 + 1):
                    if ox * ox + oy * oy <= (thick // 2) * (thick // 2) + 1:
                        self.set(x0 + ox, y0 + oy)
            if x0 == x1 and y0 == y1:
                break
            e2 = 2 * err
            if e2 > -dy:
                err -= dy
                x0 += sx
            if e2 < dx:
                err += dx
                y0 += sy

    def polyline(self, pts, thick=6, close=False):
        if not pts:
            return
        for i in range(len(pts) - 1):
            self.line(pts[i][0], pts[i][1], pts[i + 1][0], pts[i + 1][1], thick)
        if close and len(pts) > 2:
            self.line(pts[-1][0], pts[-1][1], pts[0][0], pts[0][1], thick)

    def circle(self, cx, cy, r, thick=5):
        steps = max(24, int(r * 2))
        pts = []
        for i in range(steps + 1):
            a = 2 * math.pi * i / steps
            pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
        self.polyline(pts, thick)

    def ellipse(self, cx, cy, rx, ry, thick=5):
        steps = max(28, int((rx + ry)))
        pts = []
        for i in range(steps + 1):
            a = 2 * math.pi * i / steps
            pts.append((cx + rx * math.cos(a), cy + ry * math.sin(a)))
        self.polyline(pts, thick)

    def letter_badge(self, ch):
        # Big hollow letter top-left for kids, closed shapes where possible
        self.circle(90, 90, 55, 7)
        # Simple block letter via polylines
        L = {
            "A": [[(60, 130), (90, 45), (120, 130)], [(72, 95), (108, 95)]],
            "B": [[(65, 45), (65, 130)], [(65, 45), (105, 45), (115, 65), (105, 85), (65, 85)], [(65, 85), (110, 85), (120, 110), (105, 130), (65, 130)]],
            "C": [[(120, 60), (90, 45), (65, 70), (65, 110), (90, 130), (120, 115)]],
            "D": [[(65, 45), (65, 130)], [(65, 45), (100, 45), (120, 70), (120, 105), (100, 130), (65, 130)]],
            "E": [[(115, 45), (65, 45), (65, 130), (115, 130)], [(65, 87), (100, 87)]],
            "F": [[(65, 130), (65, 45), (115, 45)], [(65, 87), (100, 87)]],
            "G": [[(120, 60), (90, 45), (65, 70), (65, 110), (90, 130), (120, 115), (120, 95), (95, 95)]],
            "H": [[(65, 45), (65, 130)], [(115, 45), (115, 130)], [(65, 87), (115, 87)]],
            "I": [[(70, 45), (110, 45)], [(90, 45), (90, 130)], [(70, 130), (110, 130)]],
            "J": [[(70, 45), (115, 45)], [(100, 45), (100, 115), (85, 130), (65, 115)]],
            "K": [[(65, 45), (65, 130)], [(115, 45), (65, 87)], [(65, 87), (115, 130)]],
            "L": [[(65, 45), (65, 130), (115, 130)]],
            "M": [[(55, 130), (55, 45), (90, 95), (125, 45), (125, 130)]],
            "N": [[(65, 130), (65, 45), (115, 130), (115, 45)]],
            "O": [[(90, 45), (115, 60), (120, 90), (115, 120), (90, 130), (65, 120), (60, 90), (65, 60), (90, 45)]],
            "P": [[(65, 130), (65, 45)], [(65, 45), (105, 45), (120, 65), (105, 90), (65, 90)]],
            "Q": [[(90, 45), (115, 60), (120, 90), (115, 120), (90, 130), (65, 120), (60, 90), (65, 60), (90, 45)], [(100, 110), (125, 135)]],
            "R": [[(65, 130), (65, 45)], [(65, 45), (105, 45), (120, 65), (105, 90), (65, 90)], [(90, 90), (120, 130)]],
            "S": [[(115, 55), (95, 45), (70, 55), (70, 75), (110, 95), (110, 120), (90, 130), (65, 120)]],
            "T": [[(55, 45), (125, 45)], [(90, 45), (90, 130)]],
            "U": [[(65, 45), (65, 105), (80, 130), (100, 130), (115, 105), (115, 45)]],
            "V": [[(55, 45), (90, 130), (125, 45)]],
            "W": [[(50, 45), (70, 130), (90, 80), (110, 130), (130, 45)]],
            "X": [[(60, 45), (120, 130)], [(120, 45), (60, 130)]],
            "Y": [[(55, 45), (90, 90)], [(125, 45), (90, 90), (90, 130)]],
            "Z": [[(60, 45), (120, 45), (60, 130), (120, 130)]],
        }
        for stroke in L.get(ch, L["A"]):
            self.polyline([(p[0], p[1]) for p in stroke], thick=6)

def dino_body(c, kind):
    """Unique silhouette per letter kind key."""
    # Shared helpers positioned mid/lower canvas
    cx, cy = 400, 560
    if kind == "anky":
        c.ellipse(cx, cy, 220, 110, 8)
        for i in range(7):
            c.circle(220 + i * 55, cy - 40, 22, 6)
        c.ellipse(180, cy - 10, 70, 50, 7)
        c.polyline([(560, cy), (680, cy - 20), (720, cy + 30), (680, cy + 50), (560, cy + 20)], 7, True)
        c.circle(700, cy + 15, 40, 7)
        for x in (280, 360, 460, 540):
            c.polyline([(x, cy + 80), (x - 15, 780), (x + 35, 780), (x + 20, cy + 90)], 7, True)
    elif kind == "brach":
        c.ellipse(cx + 40, cy + 40, 160, 90, 8)
        c.polyline([(300, 520), (260, 360), (240, 220), (280, 180), (340, 220), (360, 400)], 8)
        c.ellipse(270, 200, 55, 40, 7)
        c.circle(255, 190, 6, 4)
        for x in (340, 420, 500, 560):
            c.polyline([(x, 620), (x - 10, 820), (x + 40, 820), (x + 30, 630)], 7, True)
        c.polyline([(560, 560), (680, 500), (720, 560), (640, 600)], 7, True)
        c.polyline([(200, 200), (160, 120), (200, 140)], 6)  # tree nibble
    elif kind == "carno":
        c.ellipse(cx, cy, 150, 100, 8)
        c.polyline([(480, 500), (560, 420), (620, 380), (660, 400), (620, 460), (540, 520)], 8)
        c.ellipse(640, 400, 45, 35, 7)
        c.circle(655, 390, 6, 4)
        c.polyline([(620, 410), (700, 430), (690, 450), (620, 430)], 6, True)  # horns/snout
        c.polyline([(600, 370), (590, 320), (620, 340)], 6, True)
        c.polyline([(650, 365), (670, 310), (690, 350)], 6, True)
        for x in (320, 400, 480):
            c.polyline([(x, 640), (x - 10, 820), (x + 40, 820), (x + 25, 650)], 7, True)
        c.polyline([(280, 560), (200, 500), (180, 560), (260, 600)], 7, True)
    elif kind == "diplo":
        c.ellipse(cx, cy + 20, 180, 80, 8)
        c.polyline([(250, 560), (180, 420), (140, 280), (160, 200), (220, 220), (240, 360)], 8)
        c.ellipse(180, 210, 40, 30, 7)
        c.polyline([(560, 560), (680, 600), (740, 700), (700, 740), (640, 680)], 8)
        for x in (320, 400, 480, 540):
            c.polyline([(x, 640), (x, 820), (x + 40, 820), (x + 30, 650)], 7, True)
    elif kind == "egg":
        c.ellipse(cx, 520, 140, 180, 9)
        c.polyline([(320, 420), (360, 380), (400, 420), (440, 370), (480, 430)], 7)
        c.ellipse(cx, 400, 70, 55, 7)  # hatchling head
        c.circle(cx - 15, 390, 7, 4)
        c.circle(cx + 15, 390, 7, 4)
        c.ellipse(cx, 480, 90, 60, 7)
        for i in range(6):
            c.circle(340 + i * 40, 600 + (i % 2) * 20, 12, 5)
    elif kind == "fossil":
        c.ellipse(cx, cy - 40, 160, 120, 8)  # skull
        c.circle(cx - 40, cy - 60, 25, 6)
        c.circle(cx + 40, cy - 60, 25, 6)
        c.polyline([(cx - 20, cy + 20), (cx - 80, cy + 80), (cx + 20, cy + 40)], 7, True)
        c.polyline([(200, 700), (300, 650), (400, 720), (500, 640), (600, 710)], 8)  # bones
        c.circle(250, 780, 30, 6)
        c.circle(550, 780, 30, 6)
    elif kind == "galli":
        c.ellipse(cx, cy, 130, 70, 8)
        c.polyline([(480, 520), (560, 450), (600, 400), (640, 420), (600, 480)], 8)
        c.ellipse(620, 410, 35, 28, 7)
        c.polyline([(300, 560), (220, 480), (180, 520)], 7)
        for x in (340, 420, 500):
            c.polyline([(x, 620), (x - 5, 800), (x + 35, 800), (x + 20, 630)], 7, True)
        c.polyline([(520, 560), (600, 620), (580, 640), (500, 580)], 7, True)
    elif kind == "hadro":
        c.ellipse(cx, cy, 170, 95, 8)
        c.polyline([(500, 500), (580, 430), (640, 400), (680, 430), (640, 480)], 8)
        c.ellipse(650, 420, 50, 35, 7)
        c.polyline([(640, 390), (660, 320), (700, 360)], 6, True)  # crest
        for x in (300, 380, 480, 560):
            c.polyline([(x, 640), (x, 820), (x + 45, 820), (x + 30, 650)], 7, True)
    elif kind == "iguan":
        c.ellipse(cx, cy, 160, 90, 8)
        c.polyline([(500, 510), (580, 440), (650, 400), (690, 430)], 8)
        c.ellipse(680, 415, 40, 30, 7)
        c.polyline([(300, 560), (220, 640), (260, 660), (320, 580)], 7, True)
        for x in (360, 450, 540):
            c.polyline([(x, 630), (x, 820), (x + 40, 820), (x + 25, 640)], 7, True)
        c.polyline([(250, 500), (180, 420), (160, 480), (230, 540)], 7, True)
    elif kind == "jura":
        c.ellipse(cx, cy, 120, 70, 8)
        c.polyline([(470, 520), (540, 450), (600, 400), (640, 430)], 8)
        c.ellipse(630, 415, 35, 28, 7)
        c.polyline([(620, 430), (700, 450), (690, 470)], 6)  # jaws
        for x in (340, 420, 500):
            c.polyline([(x, 620), (x + 10, 800), (x + 45, 795), (x + 25, 630)], 7, True)
        c.polyline([(520, 560), (600, 640), (560, 650)], 7)
    elif kind == "kentro":
        c.ellipse(cx, cy, 190, 90, 8)
        for i in range(8):
            x = 250 + i * 50
            c.polyline([(x, cy - 60), (x + 10, cy - 140), (x + 25, cy - 60)], 6, True)
        c.ellipse(200, cy, 55, 40, 7)
        c.polyline([(560, cy), (680, cy + 40), (700, cy + 80), (640, cy + 60)], 7)
        for x in (300, 400, 500):
            c.polyline([(x, 640), (x, 800), (x + 40, 800), (x + 25, 650)], 7, True)
    elif kind == "lambeo":
        c.ellipse(cx, cy, 165, 90, 8)
        c.polyline([(500, 500), (580, 430), (650, 390)], 8)
        c.ellipse(660, 400, 45, 32, 7)
        c.polyline([(650, 370), (700, 280), (740, 340), (680, 380)], 7, True)  # hatchet crest
        for x in (320, 420, 520):
            c.polyline([(x, 640), (x, 820), (x + 40, 820), (x + 25, 650)], 7, True)
    elif kind == "mosa":
        c.ellipse(cx, cy, 220, 80, 8)
        c.polyline([(560, 520), (680, 480), (740, 500), (700, 540), (600, 560)], 8, True)
        c.ellipse(720, 500, 40, 28, 7)
        c.polyline([(720, 510), (780, 530), (760, 550)], 6, True)
        for flip in ((280, 560), (380, 600), (480, 560), (560, 600)):
            c.polyline([(flip[0], flip[1]), (flip[0] - 40, flip[1] + 80), (flip[0] + 40, flip[1] + 70)], 7, True)
        c.polyline([(220, 560), (140, 600), (160, 640), (240, 600)], 7, True)
    elif kind == "nodo":
        c.ellipse(cx, cy, 200, 100, 8)
        for i in range(6):
            c.circle(260 + i * 60, cy - 50, 20, 6)
            c.circle(280 + i * 55, cy + 10, 16, 5)
        c.ellipse(190, cy, 60, 45, 7)
        c.polyline([(580, cy), (680, cy + 20), (700, cy + 60), (640, cy + 50)], 7)
        for x in (300, 400, 500):
            c.polyline([(x, 650), (x, 810), (x + 40, 810), (x + 25, 660)], 7, True)
    elif kind == "ovi":
        c.ellipse(cx, cy, 110, 70, 8)
        c.polyline([(470, 520), (540, 440), (600, 400), (640, 430)], 8)
        c.ellipse(630, 415, 40, 30, 7)
        c.circle(cx, 700, 55, 7)  # egg
        c.polyline([(cx - 20, 670), (cx, 640), (cx + 25, 675)], 6)
        for x in (340, 430, 510):
            c.polyline([(x, 620), (x, 800), (x + 35, 800), (x + 20, 630)], 7, True)
    elif kind == "ptera":
        c.polyline([(400, 480), (200, 360), (80, 400), (160, 480), (320, 500)], 8, True)
        c.polyline([(400, 480), (600, 360), (720, 400), (640, 480), (480, 500)], 8, True)
        c.ellipse(400, 500, 50, 40, 7)
        c.polyline([(420, 480), (520, 420), (560, 400), (540, 440)], 7)
        c.ellipse(550, 410, 45, 25, 7)
        c.polyline([(560, 400), (620, 360), (600, 390)], 6, True)  # crest
        c.polyline([(380, 530), (360, 620), (400, 620)], 7, True)
        c.polyline([(420, 530), (440, 620), (400, 620)], 7, True)
    elif kind == "quetz":
        c.polyline([(380, 500), (120, 320), (40, 380), (140, 460), (300, 520)], 8, True)
        c.polyline([(380, 500), (640, 300), (760, 360), (620, 460), (460, 520)], 8, True)
        c.ellipse(380, 520, 45, 35, 7)
        c.polyline([(400, 500), (500, 420), (560, 380)], 7)
        c.ellipse(560, 380, 50, 28, 7)
        c.polyline([(560, 360), (620, 280), (640, 330)], 6, True)
    elif kind == "raptor":
        c.ellipse(cx, cy, 120, 70, 8)
        c.polyline([(480, 520), (560, 440), (620, 390), (660, 420)], 8)
        c.ellipse(650, 405, 40, 30, 7)
        c.polyline([(640, 420), (720, 440), (700, 460)], 6)
        c.polyline([(620, 400), (640, 340), (660, 370)], 6, True)
        for x in (340, 430):
            c.polyline([(x, 620), (x - 20, 820), (x + 30, 820), (x + 25, 630)], 7, True)
        c.polyline([(500, 620), (560, 780), (600, 770), (540, 620)], 7, True)
        c.polyline([(560, 780), (620, 800)], 5)  # claw
        c.polyline([(280, 540), (200, 480), (180, 520)], 7)
    elif kind == "stego":
        c.ellipse(cx, cy, 210, 100, 8)
        for i in range(7):
            x = 250 + i * 55
            c.polyline([(x, cy - 70), (x + 20, cy - 170), (x + 45, cy - 70)], 7, True)
        c.ellipse(190, cy + 10, 60, 45, 7)
        c.circle(170, cy, 6, 4)
        c.polyline([(580, cy + 20), (680, cy + 60), (700, cy + 100), (640, cy + 70)], 7)
        for i in range(4):
            c.polyline([(660 + i * 8, cy + 80), (680 + i * 10, cy + 130 + i * 5)], 5)
        for x in (300, 400, 500):
            c.polyline([(x, 650), (x, 810), (x + 45, 810), (x + 30, 660)], 7, True)
    elif kind == "trex":
        c.ellipse(cx - 20, cy + 20, 140, 100, 8)
        c.polyline([(450, 500), (540, 400), (600, 340), (660, 360), (620, 430), (540, 500)], 8)
        c.ellipse(640, 360, 55, 40, 7)
        c.circle(660, 350, 7, 4)
        c.polyline([(640, 370), (720, 390), (710, 410), (640, 390)], 6, True)
        # teeth
        for i in range(4):
            c.polyline([(650 + i * 12, 385), (655 + i * 12, 405)], 3)
        c.polyline([(360, 620), (340, 820), (400, 820), (400, 640)], 8, True)
        c.polyline([(420, 620), (440, 820), (500, 810), (470, 630)], 8, True)
        c.polyline([(300, 560), (240, 520), (220, 560), (280, 580)], 7, True)
        c.polyline([(520, 560), (620, 620), (600, 650), (500, 580)], 7, True)
        for i in range(5):
            c.polyline([(300 + i * 30, 480), (310 + i * 30, 500)], 4)
    elif kind == "utah":
        c.ellipse(cx, cy, 140, 80, 8)
        c.polyline([(490, 510), (580, 420), (650, 370), (690, 400)], 8)
        c.ellipse(680, 385, 45, 32, 7)
        c.polyline([(670, 400), (760, 420), (740, 450)], 6)
        for x in (330, 430):
            c.polyline([(x, 630), (x - 15, 830), (x + 40, 825), (x + 30, 640)], 7, True)
        c.polyline([(510, 630), (580, 800), (630, 790), (560, 630)], 7, True)
        c.polyline([(280, 540), (200, 470)], 7)
    elif kind == "vulc":
        c.ellipse(cx, cy, 150, 85, 8)
        c.polyline([(280, 540), (200, 400), (180, 300), (220, 260), (280, 320)], 8)
        c.ellipse(210, 280, 40, 30, 7)
        for x in (340, 440, 540):
            c.polyline([(x, 640), (x, 820), (x + 40, 820), (x + 25, 650)], 7, True)
        c.polyline([(560, 560), (660, 520), (700, 580)], 7)
    elif kind == "wuer":
        c.ellipse(cx, cy, 200, 95, 8)
        for i in range(6):
            x = 260 + i * 55
            c.polyline([(x, cy - 70), (x + 15, cy - 150), (x + 40, cy - 70)], 7, True)
        c.ellipse(200, cy, 55, 40, 7)
        for x in (320, 420, 520):
            c.polyline([(x, 650), (x, 810), (x + 40, 810), (x + 25, 660)], 7, True)
        c.polyline([(580, cy), (680, cy + 40), (660, cy + 70)], 7)
    elif kind == "xeno":
        c.ellipse(cx, cy, 150, 90, 8)
        c.polyline([(500, 500), (580, 440), (640, 420)], 8)
        c.ellipse(650, 420, 50, 35, 7)
        c.polyline([(620, 400), (600, 320), (640, 340)], 6, True)
        c.polyline([(650, 395), (670, 300), (700, 340)], 6, True)
        c.polyline([(680, 400), (740, 340), (760, 380)], 6, True)
        c.circle(620, 450, 50, 7)  # frill
        for x in (330, 430, 530):
            c.polyline([(x, 640), (x, 820), (x + 40, 820), (x + 25, 650)], 7, True)
    elif kind == "yang":
        c.ellipse(cx, cy, 150, 95, 8)
        c.polyline([(480, 500), (560, 420), (630, 370), (670, 400)], 8)
        c.ellipse(660, 385, 45, 32, 7)
        c.polyline([(650, 400), (730, 420), (710, 445)], 6)
        for x in (340, 440):
            c.polyline([(x, 640), (x, 830), (x + 45, 825), (x + 30, 650)], 8, True)
        c.polyline([(500, 640), (560, 800), (610, 790)], 7)
        c.polyline([(280, 540), (200, 480)], 7)
    else:  # zuni
        c.ellipse(cx, cy, 145, 85, 8)
        c.polyline([(490, 510), (570, 450), (630, 430)], 8)
        c.ellipse(640, 430, 45, 32, 7)
        c.circle(600, 460, 55, 7)
        c.polyline([(620, 410), (610, 340), (645, 360)], 6, True)
        c.polyline([(650, 405), (680, 330), (710, 370)], 6, True)
        for x in (330, 430, 520):
            c.polyline([(x, 640), (x, 820), (x + 40, 820), (x + 25, 650)], 7, True)

def fairy_body(c, kind):
    cx, cy = 400, 520
    if kind in ("aurora", "crystal", "heart", "ice", "luna", "ocean", "rainbow", "star", "unicorn", "zodiac"):
        # unicorn family variants
        c.ellipse(cx, cy + 40, 150, 85, 8)
        c.polyline([(300, 520), (260, 400), (240, 320), (290, 280), (340, 320), (350, 450)], 8)
        c.ellipse(280, 300, 48, 36, 7)
        c.circle(265, 290, 6, 4)
        c.polyline([(280, 260), (300, 160), (320, 260)], 7, True)  # horn
        # mane variant
        if kind == "rainbow":
            for dy in (0, 20, 40):
                c.polyline([(300, 300 + dy), (380, 260 + dy), (420, 320 + dy)], 5)
        elif kind == "star":
            c.polyline([(340, 300), (360, 250), (380, 300), (370, 280), (350, 280)], 5, True)
        elif kind == "heart":
            c.polyline([(320, 340), (340, 310), (360, 340), (340, 370)], 5, True)
        elif kind == "ice":
            c.polyline([(300, 280), (330, 220), (360, 280)], 5)
            c.polyline([(320, 250), (350, 200)], 4)
        elif kind == "ocean":
            c.polyline([(300, 320), (360, 300), (400, 340), (360, 360)], 5)
        elif kind == "luna":
            c.circle(360, 280, 25, 5)
            c.circle(370, 275, 18, 4)
        elif kind == "zodiac":
            c.circle(360, 270, 30, 5)
            for i in range(6):
                a = i * math.pi / 3
                c.line(360 + 20 * math.cos(a), 270 + 20 * math.sin(a), 360 + 40 * math.cos(a), 270 + 40 * math.sin(a), 3)
        elif kind == "aurora":
            c.polyline([(300, 300), (360, 240), (420, 300)], 5)
            c.polyline([(310, 320), (370, 270), (430, 330)], 5)
        elif kind == "crystal":
            c.polyline([(290, 270), (310, 210), (330, 270)], 6, True)
            c.polyline([(310, 270), (330, 220), (350, 270)], 6, True)
        for x in (320, 400, 480, 540):
            c.polyline([(x, 600), (x - 5, 820), (x + 40, 820), (x + 25, 610)], 7, True)
        c.polyline([(540, 520), (660, 460), (700, 520), (620, 560)], 7, True)
    elif kind == "pegasus":
        c.ellipse(cx, cy + 40, 145, 80, 8)
        c.polyline([(300, 520), (260, 400), (250, 300), (300, 270), (340, 320)], 8)
        c.ellipse(280, 295, 42, 32, 7)
        c.polyline([(280, 260), (300, 170), (320, 260)], 6, True)
        c.polyline([(340, 480), (220, 380), (120, 360), (100, 420), (200, 460)], 7, True)
        c.polyline([(460, 480), (580, 380), (680, 360), (700, 420), (560, 460)], 7, True)
        for x in (330, 420, 500, 560):
            c.polyline([(x, 600), (x, 820), (x + 40, 820), (x + 25, 610)], 7, True)
    else:
        # fairy variants
        c.circle(cx, 280, 55, 7)
        c.circle(cx - 18, 270, 7, 4)
        c.circle(cx + 18, 270, 7, 4)
        c.ellipse(cx, 295, 14, 8, 4)
        c.polyline([(cx - 40, 340), (cx - 60, 400), (cx - 100, 620), (cx + 100, 620), (cx + 60, 400), (cx + 40, 340)], 8, True)
        c.ellipse(cx, 450, 55, 70, 7)
        # wings
        wing_style = kind
        if wing_style in ("butterfly", "flower"):
            c.polyline([(cx - 40, 380), (cx - 160, 300), (cx - 200, 380), (cx - 140, 440), (cx - 50, 400)], 7, True)
            c.polyline([(cx + 40, 380), (cx + 160, 300), (cx + 200, 380), (cx + 140, 440), (cx + 50, 400)], 7, True)
            c.circle(cx - 150, 360, 25, 5)
            c.circle(cx + 150, 360, 25, 5)
        else:
            c.polyline([(cx - 40, 380), (cx - 150, 280), (cx - 220, 360), (cx - 160, 440), (cx - 60, 400)], 7, True)
            c.polyline([(cx + 40, 380), (cx + 150, 280), (cx + 220, 360), (cx + 160, 440), (cx + 60, 400)], 7, True)
        # wand
        c.line(cx + 70, 420, cx + 180, 300, 5)
        c.polyline([(cx + 180, 300), (cx + 195, 270), (cx + 210, 300), (cx + 195, 320)], 5, True)
        if kind == "queen":
            c.polyline([(cx - 40, 230), (cx, 190), (cx + 40, 230)], 6)
            c.circle(cx, 200, 8, 4)
        if kind == "jewel":
            c.polyline([(cx, 230), (cx - 15, 250), (cx + 15, 250)], 5, True)
        if kind == "night":
            c.circle(cx + 120, 220, 20, 5)
            c.circle(cx + 128, 215, 14, 4)
        if kind == "wish":
            for i in range(5):
                a = -math.pi / 2 + i * 2 * math.pi / 5
                c.line(cx + 180, 280, cx + 180 + 25 * math.cos(a), 280 + 25 * math.sin(a), 3)
        c.ellipse(cx - 40, 640, 28, 14, 5)
        c.ellipse(cx + 40, 640, 28, 14, 5)

DINO_MAP = [
    ("a", "anky"), ("b", "brach"), ("c", "carno"), ("d", "diplo"), ("e", "egg"),
    ("f", "fossil"), ("g", "galli"), ("h", "hadro"), ("i", "iguan"), ("j", "jura"),
    ("k", "kentro"), ("l", "lambeo"), ("m", "mosa"), ("n", "nodo"), ("o", "ovi"),
    ("p", "ptera"), ("q", "quetz"), ("r", "raptor"), ("s", "stego"), ("t", "trex"),
    ("u", "utah"), ("v", "vulc"), ("w", "wuer"), ("x", "xeno"), ("y", "yang"), ("z", "zuni"),
]

FAIRY_MAP = [
    ("a", "aurora"), ("b", "butterfly"), ("c", "crystal"), ("d", "dream"), ("e", "elf"),
    ("f", "flower"), ("g", "garden"), ("h", "heart"), ("i", "ice"), ("j", "jewel"),
    ("k", "kind"), ("l", "luna"), ("m", "magic"), ("n", "night"), ("o", "ocean"),
    ("p", "pegasus"), ("q", "queen"), ("r", "rainbow"), ("s", "star"), ("t", "twinkle"),
    ("u", "unicorn"), ("v", "violet"), ("w", "wish"), ("x", "xfairy"), ("y", "yellow"), ("z", "zodiac"),
]

def main():
    os.makedirs(OUT, exist_ok=True)
    n = 0
    for letter, kind in DINO_MAP:
        c = Canvas()
        c.letter_badge(letter.upper())
        dino_body(c, kind)
        path = os.path.join(OUT, "dino-%s.png" % letter)
        save_rgb(path, c.pix)
        n += 1
        print("wrote", path)
    for letter, kind in FAIRY_MAP:
        c = Canvas()
        c.letter_badge(letter.upper())
        # map elf/dream/etc to fairy body styles
        style = kind
        if kind in ("dream", "elf", "garden", "kind", "magic", "twinkle", "violet", "xfairy", "yellow"):
            style = "flower" if kind in ("flower", "garden") else "butterfly" if kind == "butterfly" else kind if kind in ("queen", "jewel", "night", "wish", "butterfly", "flower") else "default"
            if kind == "elf":
                style = "default"
        fairy_body(c, style if style != "default" else "twinkle")
        # unique tweak per letter so sheets aren't identical
        c.circle(650, 180, 20 + (ord(letter) % 5) * 4, 5)
        path = os.path.join(OUT, "fairy-%s.png" % letter)
        save_rgb(path, c.pix)
        n += 1
        print("wrote", path)
    print("TOTAL_SHEETS", n)

if __name__ == "__main__":
    main()
