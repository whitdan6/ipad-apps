#!/usr/bin/env python3
"""Redraw Bingo holiday/party icons as simple black-and-white line art.

Christmas PNGs already in assets/png are kept. Shared dinosaurs, unicorns,
birthday, Halloween, and party icons are redrawn so they read at bingo-card
size. No photos are packaged.
"""
from __future__ import print_function

import math
import os
import tarfile

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
PNG_DIR = os.path.join(ROOT, "assets", "png")
TAR_PATH = os.path.join(ROOT, "assets", "cb_assets.tar.gz")
OUT = 220
SCALE = 4
SIZE = OUT * SCALE
INK = 18
W = 5 * SCALE


def canvas():
    im = Image.new("L", (SIZE, SIZE), 255)
    return im, ImageDraw.Draw(im)


def finish(im):
    return im.resize((OUT, OUT), Image.Resampling.LANCZOS)


def save(im, name):
    path = os.path.join(PNG_DIR, name + ".png")
    finish(im).save(path, "PNG")
    return path


def S(v):
    return v * SCALE


def oval(d, box, fill=255, width=W):
    d.ellipse(tuple(S(v) for v in box), outline=INK, fill=fill, width=width)


def rect(d, box, fill=255, width=W):
    d.rectangle(tuple(S(v) for v in box), outline=INK, fill=fill, width=width)


def poly(d, pts, fill=255, width=W):
    sp = [(S(x), S(y)) for x, y in pts]
    d.polygon(sp, outline=INK, fill=fill)
    d.line(sp + [sp[0]], fill=INK, width=width)


def line(d, a, b, width=W):
    d.line([(S(a[0]), S(a[1])), (S(b[0]), S(b[1]))], fill=INK, width=width)


def arc(d, box, start, end, width=W):
    d.arc(tuple(S(v) for v in box), start, end, fill=INK, width=width)


def pieslice(d, box, start, end, fill=255, width=W):
    d.pieslice(tuple(S(v) for v in box), start, end, outline=INK, fill=fill, width=width)


def eye(d, x, y, r=5):
    d.ellipse((S(x - r), S(y - r), S(x + r), S(y + r)), fill=INK)
    d.ellipse((S(x - r * 0.35), S(y - r * 0.55), S(x + r * 0.15), S(y - r * 0.05)), fill=255)


def smile(d, box, width=None):
    arc(d, box, 15, 165, width=width or max(3 * SCALE, W - SCALE))


def star(d, cx, cy, r, fill=255):
    pts = []
    for i in range(10):
        ang = -math.pi / 2 + i * math.pi / 5.0
        rad = r if i % 2 == 0 else r * 0.42
        pts.append((cx + rad * math.cos(ang), cy + rad * math.sin(ang)))
    poly(d, pts, fill=fill, width=max(3 * SCALE, W - SCALE))


def heart(d, cx, cy, s):
    oval(d, (cx - s, cy - s * 0.75, cx + 0.15 * s, cy + 0.35 * s))
    oval(d, (cx - 0.15 * s, cy - s * 0.75, cx + s, cy + 0.35 * s))
    poly(d, [(cx - s * 0.98, cy + 0.05 * s), (cx + s * 0.98, cy + 0.05 * s), (cx, cy + s * 1.2)])


def bez(p0, p1, p2, p3, n=28):
    pts = []
    for i in range(n + 1):
        t = i / float(n)
        u = 1.0 - t
        x = u ** 3 * p0[0] + 3 * u ** 2 * t * p1[0] + 3 * u * t ** 2 * p2[0] + t ** 3 * p3[0]
        y = u ** 3 * p0[1] + 3 * u ** 2 * t * p1[1] + 3 * u * t ** 2 * p2[1] + t ** 3 * p3[1]
        pts.append((x, y))
    return pts


def curve(d, p0, p1, p2, p3, width=W):
    pts = [(S(x), S(y)) for x, y in bez(p0, p1, p2, p3)]
    d.line(pts, fill=INK, width=width)


def draw_trex(d):
    # tail
    poly(d, [(78, 128), (28, 108), (22, 128), (34, 146), (82, 148)])
    # body
    oval(d, (62, 96, 148, 168))
    # neck / head
    oval(d, (112, 48, 176, 112))
    oval(d, (154, 68, 206, 108))
    # jaw
    curve(d, (166, 94), (184, 112), (200, 102), (206, 90), width=W)
    # teeth
    for x in (174, 184, 194):
        line(d, (x, 94), (x + 1, 104), width=3 * SCALE)
    eye(d, 146, 74, 6)
    # tiny arm
    oval(d, (118, 118, 142, 138))
    line(d, (136, 132), (148, 142), width=W)
    # legs
    oval(d, (78, 150, 108, 204))
    oval(d, (112, 150, 142, 204))
    oval(d, (74, 190, 110, 210))
    oval(d, (110, 190, 146, 210))
    # toes
    line(d, (82, 204), (74, 210), width=3 * SCALE)
    line(d, (96, 206), (96, 212), width=3 * SCALE)
    line(d, (122, 206), (122, 212), width=3 * SCALE)


def icon_dino_trex():
    im, d = canvas()
    draw_trex(d)
    return im


def icon_dino_trike():
    im, d = canvas()
    # tail
    poly(d, [(62, 128), (22, 118), (18, 138), (36, 150), (66, 146)])
    # body
    oval(d, (48, 100, 150, 168))
    # frill
    oval(d, (108, 42, 176, 118))
    # head
    oval(d, (132, 78, 196, 136))
    # horns
    poly(d, [(150, 78), (142, 28), (164, 76)])
    poly(d, [(168, 86), (198, 36), (182, 92)])
    poly(d, [(186, 112), (214, 108), (190, 126)])
    eye(d, 162, 104, 5)
    smile(d, (172, 112, 196, 130))
    # four legs
    oval(d, (62, 150, 86, 204))
    oval(d, (90, 152, 114, 206))
    oval(d, (116, 150, 140, 204))
    return im


def icon_dino_stego():
    im, d = canvas()
    poly(d, [(58, 132), (18, 118), (14, 140), (34, 154), (62, 150)])
    oval(d, (42, 104, 168, 168))
    oval(d, (150, 96, 206, 138))
    eye(d, 180, 112, 5)
    smile(d, (184, 118, 202, 132))
    # plates
    for x, h in ((62, 42), (88, 54), (116, 50), (140, 36)):
        poly(d, [(x, 112), (x + 12, 112 - h), (x + 26, 112)])
    # tail spikes
    poly(d, [(22, 122), (8, 92), (34, 116)])
    poly(d, [(28, 138), (6, 128), (30, 150)])
    oval(d, (64, 150, 90, 204))
    oval(d, (96, 152, 122, 206))
    oval(d, (126, 150, 152, 204))
    return im


def icon_dino_bronto():
    im, d = canvas()
    poly(d, [(54, 146), (14, 158), (20, 176), (60, 164)])
    oval(d, (40, 116, 158, 178))
    # smooth long neck built from overlapping circles
    neck = bez((128, 128), (118, 78), (142, 36), (176, 44), n=22)
    for i, (x, y) in enumerate(neck):
        r = 17 - i * 0.28
        d.ellipse((S(x - r), S(y - r), S(x + r), S(y + r)), fill=255)
    # neck outline
    left, right = [], []
    for i, (x, y) in enumerate(neck):
        r = 17 - i * 0.28
        left.append((x - r, y))
        right.append((x + r, y))
    d.line([(S(x), S(y)) for x, y in left], fill=INK, width=W)
    d.line([(S(x), S(y)) for x, y in right], fill=INK, width=W)
    oval(d, (156, 26, 208, 70))
    eye(d, 184, 44, 4)
    smile(d, (186, 48, 204, 64))
    oval(d, (56, 160, 82, 208))
    oval(d, (88, 162, 114, 210))
    oval(d, (118, 160, 144, 208))
    return im


def icon_dino_ptero():
    im, d = canvas()
    # large membrane wings, classic flying pterosaur silhouette
    poly(d, [
        (104, 112), (16, 58), (28, 96), (22, 128), (48, 108),
        (42, 146), (70, 122), (78, 150), (104, 128)
    ])
    poly(d, [
        (130, 108), (208, 48), (198, 90), (206, 124), (176, 104),
        (184, 144), (154, 120), (146, 148), (124, 124)
    ])
    line(d, (104, 114), (30, 70), width=3 * SCALE)
    line(d, (102, 122), (48, 136), width=3 * SCALE)
    line(d, (132, 110), (196, 62), width=3 * SCALE)
    line(d, (130, 120), (176, 132), width=3 * SCALE)
    # body
    oval(d, (96, 100, 138, 148))
    # head
    oval(d, (120, 72, 160, 112))
    # backward crest
    poly(d, [(128, 80), (96, 36), (146, 76)])
    # long pointed beak
    poly(d, [(154, 86), (214, 72), (214, 86), (156, 100)])
    eye(d, 142, 88, 4)
    line(d, (110, 144), (104, 176), width=W)
    line(d, (126, 146), (134, 176), width=W)
    return im


def draw_unicorn(d):
    # tail
    curve(d, (62, 128), (28, 118), (22, 150), (48, 162), width=7 * SCALE)
    curve(d, (58, 136), (34, 140), (30, 164), (54, 170), width=5 * SCALE)
    # body
    oval(d, (54, 100, 150, 164))
    # neck
    oval(d, (118, 62, 158, 122))
    # head profile
    oval(d, (136, 52, 196, 108))
    oval(d, (176, 72, 210, 102))
    eye(d, 166, 76, 5)
    smile(d, (184, 84, 206, 100))
    # horn
    poly(d, [(158, 56), (168, 12), (176, 56)])
    line(d, (162, 46), (172, 42), width=3 * SCALE)
    line(d, (163, 36), (173, 32), width=3 * SCALE)
    # ear
    poly(d, [(146, 60), (140, 32), (160, 56)])
    # mane
    curve(d, (142, 58), (118, 48), (112, 78), (128, 96), width=6 * SCALE)
    curve(d, (136, 70), (116, 78), (118, 104), (134, 112), width=5 * SCALE)
    # four legs
    oval(d, (64, 148, 82, 204))
    oval(d, (84, 150, 102, 206))
    oval(d, (108, 150, 126, 206))
    oval(d, (128, 148, 146, 204))
    oval(d, (60, 192, 84, 210))
    oval(d, (82, 194, 106, 212))
    oval(d, (106, 194, 130, 212))
    oval(d, (126, 192, 150, 210))


def icon_unicorn():
    im, d = canvas()
    draw_unicorn(d)
    return im


def icon_unicorn_rainbow():
    im, d = canvas()
    draw_unicorn(d)
    arc(d, (16, 18, 92, 94), 200, 350, width=5 * SCALE)
    arc(d, (24, 26, 84, 86), 200, 350, width=5 * SCALE)
    arc(d, (32, 34, 76, 78), 200, 350, width=5 * SCALE)
    return im


def icon_unicorn_star():
    im, d = canvas()
    draw_unicorn(d)
    star(d, 40, 46, 18)
    star(d, 196, 34, 12)
    return im


def icon_unicorn_heart():
    im, d = canvas()
    draw_unicorn(d)
    heart(d, 40, 52, 18)
    return im


def icon_unicorn_moon():
    im, d = canvas()
    draw_unicorn(d)
    outer, inner = [], []
    for i in range(0, 181, 6):
        a = math.radians(90 + i)
        outer.append((42 + 26 * math.cos(a), 46 + 26 * math.sin(a)))
    for i in range(180, -1, -6):
        a = math.radians(90 + i)
        inner.append((52 + 20 * math.cos(a), 46 + 20 * math.sin(a)))
    poly(d, outer + inner)
    return im


def icon_cake():
    im, d = canvas()
    rect(d, (42, 118, 178, 192))
    rect(d, (58, 78, 162, 122))
    # frosting
    for x in (58, 82, 106, 130, 150):
        oval(d, (x, 108, x + 22, 132))
    # plate
    oval(d, (30, 184, 190, 206))
    for x in (82, 110, 138):
        rect(d, (x, 40, x + 8, 78), width=3 * SCALE)
        oval(d, (x - 3, 24, x + 11, 44), width=3 * SCALE)
        line(d, (x + 4, 24), (x + 4, 16), width=3 * SCALE)
    return im


def icon_balloons():
    im, d = canvas()
    oval(d, (28, 28, 92, 112))
    oval(d, (78, 16, 146, 106))
    oval(d, (128, 34, 192, 118))
    poly(d, [(56, 108), (64, 108), (60, 118)])
    poly(d, [(108, 102), (116, 102), (112, 112)])
    poly(d, [(156, 114), (164, 114), (160, 124)])
    curve(d, (60, 118), (70, 150), (90, 168), (110, 196), width=3 * SCALE)
    curve(d, (112, 112), (112, 150), (110, 172), (110, 196), width=3 * SCALE)
    curve(d, (160, 124), (148, 156), (128, 176), (110, 196), width=3 * SCALE)
    return im


def icon_present():
    im, d = canvas()
    rect(d, (44, 86, 176, 190))
    rect(d, (36, 60, 184, 92))
    line(d, (110, 60), (110, 190), width=7 * SCALE)
    line(d, (44, 136), (176, 136), width=7 * SCALE)
    oval(d, (74, 28, 112, 66))
    oval(d, (108, 28, 146, 66))
    poly(d, [(110, 48), (98, 64), (122, 64)])
    return im


def icon_party_hat():
    im, d = canvas()
    poly(d, [(110, 22), (46, 178), (174, 178)])
    oval(d, (96, 10, 124, 38))
    # stripes
    line(d, (78, 92), (142, 92), width=4 * SCALE)
    line(d, (66, 124), (154, 124), width=4 * SCALE)
    line(d, (56, 154), (164, 154), width=4 * SCALE)
    oval(d, (40, 170, 180, 196))
    return im


def icon_confetti():
    im, d = canvas()
    bits = [
        (28, 30, 50, 52, "o"), (78, 22, 104, 44, "r"), (150, 28, 176, 54, "o"),
        (40, 78, 62, 104, "r"), (108, 70, 132, 96, "o"), (168, 86, 194, 110, "r"),
        (24, 140, 50, 164, "o"), (86, 132, 112, 158, "r"), (146, 148, 172, 176, "o"),
        (70, 176, 92, 200, "r"), (120, 186, 146, 208, "o"),
    ]
    for x0, y0, x1, y1, kind in bits:
        if kind == "o":
            oval(d, (x0, y0, x1, y1), width=3 * SCALE)
        else:
            rect(d, (x0, y0, x1, y1), width=3 * SCALE)
    star(d, 110, 108, 16)
    return im


def icon_cupcake():
    im, d = canvas()
    poly(d, [(62, 118), (78, 192), (142, 192), (158, 118)])
    for x in (86, 110, 134):
        line(d, (x, 124), (x - 4, 188), width=3 * SCALE)
    oval(d, (50, 68, 170, 132))
    oval(d, (74, 42, 146, 90))
    oval(d, (98, 22, 122, 48))
    return im


def icon_ice_cream():
    im, d = canvas()
    poly(d, [(74, 118), (110, 204), (146, 118)])
    line(d, (86, 140), (134, 140), width=3 * SCALE)
    line(d, (94, 162), (126, 162), width=3 * SCALE)
    oval(d, (58, 70, 162, 136))
    oval(d, (70, 34, 150, 96))
    oval(d, (96, 16, 124, 46))
    return im


def icon_pinata():
    im, d = canvas()
    oval(d, (62, 62, 158, 158))
    for ang in range(0, 360, 40):
        rad = math.radians(ang)
        x1 = 110 + 48 * math.cos(rad)
        y1 = 110 + 48 * math.sin(rad)
        x2 = 110 + 78 * math.cos(rad)
        y2 = 110 + 78 * math.sin(rad)
        line(d, (x1, y1), (x2, y2), width=6 * SCALE)
    line(d, (110, 16), (110, 62), width=4 * SCALE)
    oval(d, (100, 8, 120, 24), width=3 * SCALE)
    return im


def icon_party_horn():
    im, d = canvas()
    poly(d, [(28, 128), (148, 62), (168, 104), (48, 164)])
    oval(d, (146, 52, 204, 116))
    oval(d, (158, 66, 192, 102), width=3 * SCALE)
    curve(d, (40, 160), (28, 176), (36, 196), (52, 188), width=4 * SCALE)
    return im


def icon_gift_bag():
    im, d = canvas()
    poly(d, [(52, 78), (168, 78), (180, 194), (40, 194)])
    arc(d, (74, 28, 112, 90), 200, 20, width=5 * SCALE)
    arc(d, (108, 28, 146, 90), 160, 340, width=5 * SCALE)
    star(d, 110, 136, 18)
    return im


def icon_streamer():
    im, d = canvas()
    pts = []
    for i in range(22):
        x = 18 + i * 8.5
        y = 70 + 28 * math.sin(i * 0.65)
        pts.append((S(x), S(y)))
    d.line(pts, fill=INK, width=7 * SCALE)
    pts2 = []
    for i in range(22):
        x = 18 + i * 8.5
        y = 128 + 28 * math.sin(i * 0.65 + 1.2)
        pts2.append((S(x), S(y)))
    d.line(pts2, fill=INK, width=7 * SCALE)
    return im


def icon_candy():
    im, d = canvas()
    oval(d, (70, 70, 150, 150))
    poly(d, [(72, 110), (24, 70), (30, 150)])
    poly(d, [(148, 110), (196, 70), (190, 150)])
    arc(d, (86, 86, 134, 134), 40, 220, width=4 * SCALE)
    return im


def icon_juice():
    im, d = canvas()
    poly(d, [(68, 62), (152, 62), (142, 194), (78, 194)])
    oval(d, (68, 50, 152, 78))
    line(d, (128, 28), (140, 70), width=5 * SCALE)
    oval(d, (148, 78, 176, 118), width=4 * SCALE)
    return im


def icon_teddy():
    im, d = canvas()
    oval(d, (68, 86, 152, 172))
    oval(d, (72, 40, 148, 114))
    oval(d, (48, 36, 86, 76))
    oval(d, (134, 36, 172, 76))
    oval(d, (56, 44, 78, 68), width=3 * SCALE)
    oval(d, (142, 44, 164, 68), width=3 * SCALE)
    eye(d, 96, 74, 5)
    eye(d, 124, 74, 5)
    oval(d, (100, 86, 120, 104), width=3 * SCALE)
    smile(d, (96, 96, 124, 116))
    oval(d, (42, 112, 74, 148))
    oval(d, (146, 112, 178, 148))
    oval(d, (74, 158, 106, 200))
    oval(d, (114, 158, 146, 200))
    return im


def icon_music():
    im, d = canvas()
    oval(d, (42, 138, 92, 186))
    oval(d, (128, 118, 178, 166))
    line(d, (88, 156), (88, 42), width=6 * SCALE)
    line(d, (174, 136), (174, 28), width=6 * SCALE)
    poly(d, [(88, 42), (174, 28), (174, 52), (88, 66)])
    return im


def icon_banner():
    im, d = canvas()
    line(d, (18, 42), (202, 42), width=5 * SCALE)
    for x in (28, 74, 120, 166):
        poly(d, [(x, 42), (x + 34, 42), (x + 17, 112)])
    return im


def icon_sparkler():
    im, d = canvas()
    line(d, (62, 196), (128, 78), width=7 * SCALE)
    star(d, 150, 52, 30)
    star(d, 184, 92, 12)
    star(d, 122, 28, 10)
    star(d, 176, 28, 9)
    return im


def icon_popcorn():
    im, d = canvas()
    poly(d, [(58, 104), (74, 196), (146, 196), (162, 104)])
    line(d, (78, 104), (88, 196), width=3 * SCALE)
    line(d, (110, 104), (110, 196), width=3 * SCALE)
    line(d, (142, 104), (132, 196), width=3 * SCALE)
    oval(d, (52, 62, 96, 112))
    oval(d, (84, 42, 136, 102))
    oval(d, (124, 64, 170, 116))
    oval(d, (78, 82, 124, 124))
    return im


def icon_game():
    im, d = canvas()
    rect(d, (28, 68, 192, 162))
    oval(d, (48, 96, 78, 126), width=4 * SCALE)
    oval(d, (62, 82, 92, 112), width=4 * SCALE)
    oval(d, (128, 90, 168, 130), width=4 * SCALE)
    oval(d, (142, 104, 154, 116), fill=INK, width=1)
    oval(d, (154, 96, 166, 108), fill=INK, width=1)
    return im


def icon_candle():
    im, d = canvas()
    rect(d, (90, 78, 130, 196))
    oval(d, (90, 66, 130, 90))
    pieslice(d, (92, 18, 128, 72), 200, 340)
    line(d, (110, 66), (110, 52), width=3 * SCALE)
    return im


def icon_favor():
    im, d = canvas()
    oval(d, (68, 78, 152, 176))
    poly(d, [(88, 82), (110, 28), (132, 82)])
    line(d, (88, 82), (132, 82), width=W)
    star(d, 110, 126, 16)
    return im


def icon_pumpkin():
    im, d = canvas()
    oval(d, (30, 62, 190, 196))
    oval(d, (58, 62, 162, 196), width=3 * SCALE)
    oval(d, (84, 62, 136, 196), width=3 * SCALE)
    rect(d, (100, 34, 120, 68), width=4 * SCALE)
    curve(d, (118, 42), (142, 28), (156, 40), (148, 58), width=4 * SCALE)
    return im


def icon_jack():
    im, d = canvas()
    oval(d, (28, 58, 192, 200))
    oval(d, (58, 58, 162, 200), width=3 * SCALE)
    rect(d, (100, 30, 120, 64), width=4 * SCALE)
    poly(d, [(70, 100), (96, 100), (83, 126)], fill=INK)
    poly(d, [(124, 100), (150, 100), (137, 126)], fill=INK)
    poly(d, [(68, 142), (88, 162), (110, 142), (132, 162), (152, 142), (142, 176), (78, 176)])
    return im


def icon_ghost():
    im, d = canvas()
    oval(d, (52, 24, 168, 140))
    rect(d, (52, 82, 168, 156), width=0)
    d.rectangle((S(52), S(82), S(168), S(150)), fill=255)
    d.line([(S(52), S(82)), (S(52), S(168))], fill=INK, width=W)
    d.line([(S(168), S(82)), (S(168), S(168))], fill=INK, width=W)
    arc(d, (52, 24, 168, 140), 180, 360, width=W)
    for x in (52, 81, 110, 139):
        arc(d, (x, 148, x + 30, 190), 0, 180, width=W)
    eye(d, 90, 86, 7)
    eye(d, 130, 86, 7)
    oval(d, (100, 108, 120, 130), width=3 * SCALE)
    return im


def icon_bat():
    im, d = canvas()
    poly(d, [(96, 108), (16, 62), (28, 118), (52, 92), (70, 132), (92, 112)])
    poly(d, [(124, 108), (204, 62), (192, 118), (168, 92), (150, 132), (128, 112)])
    oval(d, (82, 86, 138, 142))
    poly(d, [(96, 92), (88, 58), (112, 88)])
    poly(d, [(124, 92), (132, 58), (108, 88)])
    eye(d, 100, 108, 4)
    eye(d, 120, 108, 4)
    return im


def icon_candy_corn():
    im, d = canvas()
    poly(d, [(110, 22), (58, 192), (162, 192)])
    line(d, (78, 112), (142, 112), width=4 * SCALE)
    line(d, (68, 152), (152, 152), width=4 * SCALE)
    return im


def icon_black_cat():
    im, d = canvas()
    oval(d, (58, 92, 162, 184))
    oval(d, (68, 42, 152, 122))
    poly(d, [(78, 62), (66, 18), (104, 54)])
    poly(d, [(142, 62), (154, 18), (116, 54)])
    eye(d, 94, 80, 6)
    eye(d, 126, 80, 6)
    poly(d, [(104, 94), (116, 94), (110, 104)], fill=INK)
    # whiskers
    line(d, (78, 100), (48, 92), width=3 * SCALE)
    line(d, (78, 108), (46, 112), width=3 * SCALE)
    line(d, (142, 100), (172, 92), width=3 * SCALE)
    line(d, (142, 108), (174, 112), width=3 * SCALE)
    curve(d, (156, 140), (196, 128), (206, 168), (176, 186), width=6 * SCALE)
    return im


def icon_witch_hat():
    im, d = canvas()
    poly(d, [(118, 16), (58, 148), (168, 148)])
    oval(d, (28, 136, 192, 180))
    rect(d, (78, 116, 148, 142), width=4 * SCALE)
    rect(d, (104, 116, 122, 142), fill=INK, width=1)
    return im


def icon_spider():
    im, d = canvas()
    oval(d, (76, 86, 144, 154))
    oval(d, (86, 52, 134, 98))
    eye(d, 100, 72, 4)
    eye(d, 120, 72, 4)
    legs = [
        ((80, 78), (36, 48)), ((78, 100), (28, 96)), ((80, 122), (34, 146)), ((86, 140), (52, 176)),
        ((140, 78), (184, 48)), ((142, 100), (192, 96)), ((140, 122), (186, 146)), ((134, 140), (168, 176)),
    ]
    for a, b in legs:
        line(d, a, b, width=4 * SCALE)
    return im


def icon_moon():
    im, d = canvas()
    # closed crescent from two circles
    outer = []
    inner = []
    for i in range(0, 181, 4):
        a = math.radians(90 + i)
        outer.append((110 + 78 * math.cos(a), 110 + 78 * math.sin(a)))
    for i in range(180, -1, -4):
        a = math.radians(90 + i)
        inner.append((138 + 62 * math.cos(a), 110 + 62 * math.sin(a)))
    poly(d, outer + inner)
    return im


def icon_haunted():
    im, d = canvas()
    rect(d, (48, 92, 172, 196))
    poly(d, [(34, 98), (110, 24), (186, 98)])
    rect(d, (96, 136, 124, 196), width=4 * SCALE)
    rect(d, (62, 112, 86, 138), width=3 * SCALE)
    rect(d, (134, 112, 158, 138), width=3 * SCALE)
    oval(d, (156, 28, 196, 68), width=4 * SCALE)
    return im


def icon_broom():
    im, d = canvas()
    line(d, (62, 22), (128, 142), width=7 * SCALE)
    poly(d, [(108, 132), (176, 200), (78, 200), (90, 142)])
    for x in (100, 118, 136, 154):
        line(d, (x, 150), (x + 8, 196), width=3 * SCALE)
    return im


def icon_owl():
    im, d = canvas()
    oval(d, (52, 48, 168, 184))
    oval(d, (64, 68, 112, 118))
    oval(d, (108, 68, 156, 118))
    eye(d, 88, 94, 8)
    eye(d, 132, 94, 8)
    poly(d, [(102, 116), (118, 116), (110, 134)], fill=INK)
    poly(d, [(68, 58), (54, 18), (92, 52)])
    poly(d, [(152, 58), (166, 18), (128, 52)])
    # wings
    curve(d, (58, 120), (36, 140), (48, 168), (70, 156), width=4 * SCALE)
    curve(d, (162, 120), (184, 140), (172, 168), (150, 156), width=4 * SCALE)
    return im


def icon_cauldron():
    im, d = canvas()
    oval(d, (40, 70, 180, 124))
    pieslice(d, (40, 62, 180, 196), 0, 180)
    d.line([(S(40), S(98)), (S(40), S(128))], fill=INK, width=W)
    d.line([(S(180), S(98)), (S(180), S(128))], fill=INK, width=W)
    oval(d, (28, 118, 52, 150), width=4 * SCALE)
    oval(d, (168, 118, 192, 150), width=4 * SCALE)
    oval(d, (78, 36, 104, 68), width=4 * SCALE)
    oval(d, (118, 28, 148, 64), width=4 * SCALE)
    return im


def icon_bucket():
    im, d = canvas()
    poly(d, [(52, 78), (168, 78), (152, 196), (68, 196)])
    arc(d, (68, 28, 152, 96), 200, 340, width=6 * SCALE)
    oval(d, (84, 108, 112, 136), width=3 * SCALE)
    oval(d, (114, 124, 142, 152), width=3 * SCALE)
    oval(d, (96, 146, 122, 172), width=3 * SCALE)
    return im


def icon_cobweb():
    im, d = canvas()
    cx, cy = 28, 28
    for r in (36, 64, 92, 120, 150, 178):
        arc(d, (cx - r, cy - r, cx + r, cy + r), 0, 90, width=4 * SCALE)
    for ang in (0, 18, 36, 54, 72, 90):
        rad = math.radians(ang)
        line(d, (cx, cy), (cx + 186 * math.cos(rad), cy + 186 * math.sin(rad)), width=4 * SCALE)
    return im


def icon_apple():
    im, d = canvas()
    oval(d, (46, 62, 174, 196))
    curve(d, (108, 66), (112, 36), (128, 22), (146, 34), width=5 * SCALE)
    oval(d, (128, 36, 164, 66), width=4 * SCALE)
    return im


def icon_lollipop():
    im, d = canvas()
    oval(d, (52, 22, 168, 138))
    curve(d, (110, 80), (86, 56), (86, 104), (110, 110), width=4 * SCALE)
    curve(d, (110, 80), (134, 56), (134, 104), (110, 110), width=4 * SCALE)
    line(d, (110, 138), (110, 204), width=6 * SCALE)
    return im


def icon_costume():
    im, d = canvas()
    # kid in a cape and eye mask
    oval(d, (78, 28, 142, 92))
    poly(d, [(70, 86), (36, 196), (184, 196), (150, 86)])
    # cape
    poly(d, [(78, 92), (48, 188), (86, 176), (110, 196), (134, 176), (172, 188), (142, 92)])
    # mask
    oval(d, (82, 50, 138, 74), width=4 * SCALE)
    eye(d, 98, 60, 4)
    eye(d, 122, 60, 4)
    return im


def icon_crow():
    im, d = canvas()
    # tail
    poly(d, [(58, 118), (18, 108), (22, 138), (62, 142)])
    oval(d, (54, 88, 150, 158))
    oval(d, (118, 58, 172, 112))
    poly(d, [(164, 78), (208, 86), (166, 100)])
    eye(d, 146, 80, 4)
    # folded wing
    oval(d, (72, 100, 128, 146), width=4 * SCALE)
    line(d, (96, 154), (88, 194), width=5 * SCALE)
    line(d, (126, 154), (138, 194), width=5 * SCALE)
    line(d, (88, 194), (76, 200), width=3 * SCALE)
    line(d, (138, 194), (150, 200), width=3 * SCALE)
    return im


def icon_pizza():
    im, d = canvas()
    poly(d, [(110, 22), (28, 196), (192, 196)])
    arc(d, (48, 150, 172, 210), 200, 340, width=5 * SCALE)
    oval(d, (96, 78, 118, 100), width=3 * SCALE)
    oval(d, (74, 128, 98, 152), width=3 * SCALE)
    oval(d, (124, 136, 150, 162), width=3 * SCALE)
    return im


def icon_soda():
    im, d = canvas()
    rect(d, (70, 58, 150, 196))
    oval(d, (70, 44, 150, 74))
    line(d, (128, 22), (140, 62), width=5 * SCALE)
    rect(d, (78, 96, 142, 128), width=3 * SCALE)
    return im


def icon_disco():
    im, d = canvas()
    oval(d, (42, 48, 178, 184))
    for y in (78, 110, 142):
        arc(d, (42, y - 28, 178, y + 28), 15, 165, width=3 * SCALE)
    line(d, (110, 48), (110, 78), width=3 * SCALE)
    line(d, (110, 48), (110, 22), width=4 * SCALE)
    oval(d, (100, 10, 120, 28), width=3 * SCALE)
    return im


def icon_sunglasses():
    im, d = canvas()
    oval(d, (22, 78, 100, 148))
    oval(d, (120, 78, 198, 148))
    line(d, (100, 110), (120, 110), width=5 * SCALE)
    line(d, (22, 98), (8, 86), width=5 * SCALE)
    line(d, (198, 98), (212, 86), width=5 * SCALE)
    return im


def icon_trophy():
    im, d = canvas()
    oval(d, (62, 28, 158, 118))
    rect(d, (96, 114, 124, 150), width=4 * SCALE)
    rect(d, (68, 150, 152, 176), width=4 * SCALE)
    rect(d, (56, 176, 164, 198), width=4 * SCALE)
    arc(d, (24, 48, 72, 116), 90, 270, width=5 * SCALE)
    arc(d, (148, 48, 196, 116), 270, 90, width=5 * SCALE)
    return im


def icon_ticket():
    im, d = canvas()
    rect(d, (22, 68, 198, 152))
    oval(d, (10, 94, 38, 126))
    oval(d, (182, 94, 210, 126))
    line(d, (78, 76), (78, 144), width=3 * SCALE)
    star(d, 132, 110, 16)
    return im


def icon_fireworks():
    im, d = canvas()
    star(d, 110, 96, 34)
    star(d, 46, 52, 16)
    star(d, 176, 64, 18)
    star(d, 64, 156, 14)
    star(d, 164, 160, 16)
    line(d, (110, 130), (110, 196), width=3 * SCALE)
    return im


def icon_die():
    im, d = canvas()
    rect(d, (42, 42, 178, 178))
    for x, y in ((78, 78), (142, 78), (110, 110), (78, 142), (142, 142)):
        oval(d, (x - 10, y - 10, x + 10, y + 10), fill=INK, width=1)
    return im


NEW_ICONS = {
    "dino_trex": icon_dino_trex,
    "dino_trike": icon_dino_trike,
    "dino_stego": icon_dino_stego,
    "dino_bronto": icon_dino_bronto,
    "dino_ptero": icon_dino_ptero,
    "unicorn": icon_unicorn,
    "unicorn_rainbow": icon_unicorn_rainbow,
    "unicorn_star": icon_unicorn_star,
    "unicorn_heart": icon_unicorn_heart,
    "unicorn_moon": icon_unicorn_moon,
    "bday_cake": icon_cake,
    "bday_balloons": icon_balloons,
    "bday_present": icon_present,
    "bday_hat": icon_party_hat,
    "bday_confetti": icon_confetti,
    "bday_cupcake": icon_cupcake,
    "bday_icecream": icon_ice_cream,
    "bday_pinata": icon_pinata,
    "bday_horn": icon_party_horn,
    "bday_bag": icon_gift_bag,
    "bday_streamer": icon_streamer,
    "bday_candy": icon_candy,
    "bday_juice": icon_juice,
    "bday_teddy": icon_teddy,
    "bday_music": icon_music,
    "bday_banner": icon_banner,
    "bday_sparkler": icon_sparkler,
    "bday_popcorn": icon_popcorn,
    "bday_game": icon_game,
    "bday_candle": icon_candle,
    "bday_favor": icon_favor,
    "hall_pumpkin": icon_pumpkin,
    "hall_jack": icon_jack,
    "hall_ghost": icon_ghost,
    "hall_bat": icon_bat,
    "hall_candycorn": icon_candy_corn,
    "hall_cat": icon_black_cat,
    "hall_witchhat": icon_witch_hat,
    "hall_spider": icon_spider,
    "hall_moon": icon_moon,
    "hall_house": icon_haunted,
    "hall_broom": icon_broom,
    "hall_owl": icon_owl,
    "hall_cauldron": icon_cauldron,
    "hall_bucket": icon_bucket,
    "hall_cobweb": icon_cobweb,
    "hall_apple": icon_apple,
    "hall_lollipop": icon_lollipop,
    "hall_costume": icon_costume,
    "hall_crow": icon_crow,
    "party_pizza": icon_pizza,
    "party_soda": icon_soda,
    "party_disco": icon_disco,
    "party_glasses": icon_sunglasses,
    "party_trophy": icon_trophy,
    "party_ticket": icon_ticket,
    "party_fireworks": icon_fireworks,
    "party_die": icon_die,
    "party_balloons": icon_balloons,
    "party_cake": icon_cake,
    "party_hat": icon_party_hat,
    "party_confetti": icon_confetti,
    "party_music": icon_music,
    "party_popcorn": icon_popcorn,
    "party_game": icon_game,
    "party_banner": icon_banner,
    "party_sparkler": icon_sparkler,
    "party_horn": icon_party_horn,
    "party_candy": icon_candy,
    "party_present": icon_present,
    "party_cupcake": icon_cupcake,
}


def extract_existing():
    os.makedirs(PNG_DIR, exist_ok=True)
    if os.path.isfile(TAR_PATH):
        with tarfile.open(TAR_PATH, "r:gz") as tf:
            tf.extractall(PNG_DIR)


def write_tar():
    names = sorted(fn for fn in os.listdir(PNG_DIR) if fn.endswith(".png"))
    with tarfile.open(TAR_PATH, "w:gz", format=tarfile.USTAR_FORMAT) as tf:
        for fn in names:
            path = os.path.join(PNG_DIR, fn)
            ti = tf.gettarinfo(path, arcname=fn)
            ti.uid = 0
            ti.gid = 0
            ti.uname = "root"
            ti.gname = "wheel"
            ti.pax_headers.clear()
            with open(path, "rb") as f:
                tf.addfile(ti, f)
    print("wrote", TAR_PATH, "files", len(names))


def main():
    extract_existing()
    for name, fn in NEW_ICONS.items():
        save(fn(), name)
    write_tar()
    print("redrew", len(NEW_ICONS), "icons")


if __name__ == "__main__":
    main()
