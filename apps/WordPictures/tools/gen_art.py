#!/usr/bin/env python3
"""Draw original lesson pictures and the home-screen icon."""
import math
import os
import sys

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))
from lessons import LESSONS

ART = os.path.join(ROOT, "content", "art")
W, H = 640, 400


def font(size):
    for path in (
        "/System/Library/Fonts/Supplemental/Arial Rounded Bold.ttf",
        "/System/Library/Fonts/Supplemental/Arial Bold.ttf",
        "/Library/Fonts/Arial Bold.ttf",
        "/System/Library/Fonts/Supplemental/Arial.ttf",
    ):
        if os.path.exists(path):
            return ImageFont.truetype(path, size)
    return ImageFont.load_default()


def sky(draw, top, bot):
    for y in range(H):
        t = y / float(H - 1)
        c = tuple(int(top[i] * (1 - t) + bot[i] * t) for i in range(3))
        draw.line([(0, y), (W, y)], fill=c)


def oval(draw, box, fill, outline=(40, 40, 50), width=3):
    if fill is None:
        draw.ellipse(box, outline=outline, width=width)
    elif outline is None:
        draw.ellipse(box, fill=fill)
    else:
        draw.ellipse(box, fill=fill, outline=outline, width=width)


def face(draw, cx, cy, r, smile=True, color=(255, 214, 140)):
    oval(draw, (cx - r, cy - r, cx + r, cy + r), color)
    oval(draw, (cx - r * 0.35, cy - r * 0.2, cx - r * 0.12, cy + r * 0.05), (40, 40, 50), width=1)
    oval(draw, (cx + r * 0.12, cy - r * 0.2, cx + r * 0.35, cy + r * 0.05), (40, 40, 50), width=1)
    if smile:
        draw.arc((cx - r * 0.4, cy - r * 0.05, cx + r * 0.4, cy + r * 0.5), 20, 160, fill=(40, 40, 50), width=3)
    else:
        draw.arc((cx - r * 0.4, cy + r * 0.15, cx + r * 0.4, cy + r * 0.6), 200, 340, fill=(40, 40, 50), width=3)


def label(draw, text, xy, size=36, fill=(40, 36, 48)):
    draw.text(xy, text, font=font(size), fill=fill)


SCENES = {}


def scene(name):
    def wrap(fn):
        SCENES[name] = fn
        return fn
    return wrap


@scene("banner")
def _(d, im):
    sky(d, (255, 226, 160), (255, 196, 120))
    face(d, 320, 230, 90, smile=False)
    d.rectangle((150, 70, 490, 150), fill=(196, 48, 64), outline=(80, 20, 30), width=3)
    label(d, "UN", (270, 82), 52, (255, 255, 255))


@scene("again")
def _(d, im):
    sky(d, (170, 214, 255), (120, 186, 120))
    d.polygon([(80, 300), (200, 180), (320, 300)], fill=(90, 150, 80))
    oval(d, (360, 150, 470, 250), (220, 80, 70))
    d.polygon([(470, 190), (560, 160), (500, 220)], fill=(220, 80, 70))
    d.arc((250, 80, 430, 220), 200, 20, fill=(40, 70, 120), width=8)
    label(d, "again", (250, 40), 40)


@scene("before")
def _(d, im):
    sky(d, (40, 50, 90), (90, 70, 120))
    oval(d, (480, 40, 560, 120), (240, 230, 160))
    d.rectangle((80, 220, 280, 340), fill=(210, 150, 80), outline=(80, 50, 30), width=3)
    d.rectangle((360, 180, 560, 340), fill=(230, 230, 240), outline=(40, 40, 60), width=3)
    label(d, "night before", (180, 40), 36, (255, 255, 255))


@scene("vanish")
def _(d, im):
    sky(d, (50, 40, 80), (30, 30, 50))
    d.polygon([(80, 80), (200, 40), (180, 200)], fill=(30, 30, 40))
    oval(d, (340, 160, 500, 320), (240, 240, 245))
    d.ellipse((390, 200, 420, 230), fill=(40, 40, 50))
    label(d, "poof", (250, 80), 48, (255, 220, 120))


@scene("wrong")
def _(d, im):
    sky(d, (255, 240, 210), (230, 210, 170))
    d.rectangle((80, 140, 240, 320), fill=(180, 60, 60), outline=(60, 20, 20), width=3)
    label(d, "JAM", (120, 200), 36, (255, 255, 255))
    d.polygon([(400, 180), (470, 140), (540, 180), (520, 300), (420, 300)], fill=(70, 110, 180))
    label(d, "wrong", (250, 40), 42)


@scene("overflow")
def _(d, im):
    sky(d, (255, 230, 180), (240, 190, 120))
    oval(d, (160, 200, 480, 340), (230, 180, 90))
    d.polygon([(200, 220), (320, 80), (440, 220)], fill=(180, 100, 40))
    d.rectangle((300, 40, 340, 120), fill=(160, 80, 30))
    label(d, "too much", (240, 350), 28)


@scene("under")
def _(d, im):
    sky(d, (140, 200, 120), (80, 140, 70))
    d.ellipse((80, 80, 360, 200), fill=(60, 140, 60), outline=(30, 70, 30), width=3)
    oval(d, (200, 220, 420, 340), (70, 130, 70))
    d.ellipse((250, 250, 290, 280), fill=(240, 240, 200))
    label(d, "under", (430, 40), 42)


@scene("stamp")
def _(d, im):
    sky(d, (200, 230, 255), (160, 200, 230))
    oval(d, (80, 180, 200, 340), (40, 40, 50))
    oval(d, (110, 210, 170, 300), (240, 240, 245))
    d.rectangle((280, 100, 560, 280), fill=(240, 240, 245), outline=(40, 40, 50), width=4)
    label(d, "NON", (340, 150), 64, (180, 40, 50))


@scene("mismatch")
def _(d, im):
    sky(d, (255, 236, 210), (240, 210, 170))
    d.rectangle((80, 140, 240, 300), fill=(80, 130, 200), outline=(30, 40, 70), width=3)
    oval(d, (360, 130, 540, 310), (220, 90, 70))
    label(d, "no fit", (250, 40), 42)


@scene("fence")
def _(d, im):
    sky(d, (180, 220, 255), (140, 190, 90))
    for x in range(80, 560, 50):
        d.rectangle((x, 140, x + 16, 320), fill=(150, 100, 50))
    d.rectangle((70, 180, 570, 200), fill=(150, 100, 50))
    oval(d, (120, 300, 170, 340), (40, 40, 40))
    oval(d, (200, 310, 250, 350), (40, 40, 40))
    label(d, "against", (240, 40), 42)


@scene("submarine")
def _(d, im):
    sky(d, (40, 110, 170), (20, 60, 110))
    oval(d, (120, 160, 500, 280), (240, 200, 50))
    d.rectangle((280, 110, 340, 170), fill=(240, 200, 50), outline=(80, 60, 20), width=3)
    oval(d, (200, 190, 250, 240), (180, 230, 255))
    label(d, "under", (270, 40), 42, (230, 240, 255))


@scene("starstep")
def _(d, im):
    sky(d, (255, 220, 140), (240, 160, 80))
    d.polygon([(200, 340), (280, 220), (360, 340)], fill=(180, 120, 60))
    d.polygon([(280, 340), (360, 140), (440, 340)], fill=(200, 140, 70))
    star(d, 360, 80, 36, (255, 220, 60))
    label(d, "above", (40, 40), 42)


@scene("bridge")
def _(d, im):
    sky(d, (140, 200, 240), (80, 160, 90))
    oval(d, (20, 220, 220, 380), (90, 160, 80))
    oval(d, (420, 220, 620, 380), (90, 160, 80))
    d.arc((160, 80, 480, 280), 200, 340, fill=(120, 70, 40), width=10)
    label(d, "between", (230, 40), 40)


@scene("across")
def _(d, im):
    sky(d, (160, 210, 255), (70, 140, 190))
    d.polygon([(40, 280), (160, 200), (200, 340), (20, 340)], fill=(90, 150, 70))
    d.polygon([(460, 280), (580, 200), (620, 340), (440, 340)], fill=(90, 150, 70))
    d.polygon([(280, 200), (360, 200), (390, 250), (250, 250)], fill=(240, 230, 200), outline=(80, 60, 40))
    label(d, "across", (250, 40), 42)


@scene("bicycle")
def _(d, im):
    sky(d, (200, 230, 255), (170, 200, 140))
    oval(d, (80, 180, 240, 340), None, (40, 40, 50), 8)
    oval(d, (380, 180, 540, 340), None, (40, 40, 50), 8)
    d.line((160, 260, 300, 180, 460, 260), fill=(200, 50, 50), width=8)
    d.line((300, 180, 300, 120), fill=(200, 50, 50), width=8)
    label(d, "two", (290, 40), 48)


@scene("triangle")
def _(d, im):
    sky(d, (255, 236, 200), (240, 200, 140))
    d.polygon([(320, 80), (120, 320), (520, 320)], outline=(180, 80, 40), width=10)
    oval(d, (200, 250, 250, 300), (240, 230, 200))
    oval(d, (300, 250, 350, 300), (240, 230, 200))
    oval(d, (400, 250, 450, 300), (240, 230, 200))
    label(d, "three", (260, 20), 42)


@scene("half")
def _(d, im):
    sky(d, (40, 50, 90), (20, 30, 60))
    d.pieslice((180, 80, 460, 360), 270, 90, fill=(240, 230, 170), outline=(80, 70, 40))
    label(d, "half", (280, 20), 42, (255, 255, 230))


@scene("crayons")
def _(d, im):
    sky(d, (255, 244, 220), (230, 210, 180))
    colors = [(220, 50, 50), (240, 160, 40), (240, 220, 50), (60, 160, 70), (50, 110, 200), (140, 70, 180)]
    for i, c in enumerate(colors):
        x = 70 + i * 90
        d.rectangle((x, 120, x + 50, 320), fill=c, outline=(40, 40, 40), width=2)
        d.polygon([(x, 120), (x + 25, 70), (x + 50, 120)], fill=c)
    label(d, "many", (270, 20), 42)


@scene("selfcar")
def _(d, im):
    sky(d, (190, 220, 255), (150, 180, 120))
    d.rounded_rectangle((160, 180, 480, 280), 20, fill=(220, 60, 60), outline=(60, 20, 20), width=3)
    oval(d, (190, 250, 260, 320), (40, 40, 40))
    oval(d, (380, 250, 450, 320), (40, 40, 40))
    label(d, "self", (280, 40), 48)


@scene("telescope")
def _(d, im):
    sky(d, (30, 40, 80), (20, 30, 50))
    d.polygon([(80, 300), (420, 120), (450, 160), (110, 340)], fill=(180, 180, 190), outline=(40, 40, 50))
    oval(d, (500, 60, 580, 140), (240, 230, 140))
    label(d, "far", (40, 40), 48, (255, 255, 230))


@scene("micro")
def _(d, im):
    sky(d, (230, 240, 255), (190, 210, 230))
    d.rectangle((250, 80, 310, 280), fill=(80, 90, 110))
    oval(d, (200, 40, 360, 140), (120, 140, 170))
    oval(d, (400, 180, 560, 340), (240, 240, 250), (40, 40, 50), 4)
    oval(d, (450, 230, 500, 280), (80, 160, 70))
    label(d, "tiny", (40, 40), 42)


@scene("fullcup")
def _(d, im):
    sky(d, (255, 230, 200), (230, 180, 140))
    d.polygon([(200, 120), (440, 120), (400, 320), (240, 320)], fill=(240, 240, 245), outline=(60, 40, 30))
    d.rectangle((230, 140, 410, 200), fill=(120, 70, 40))
    label(d, "full", (280, 40), 48)


@scene("emptybox")
def _(d, im):
    sky(d, (255, 240, 220), (230, 210, 180))
    d.rectangle((160, 140, 480, 320), fill=(210, 160, 90), outline=(80, 50, 30), width=4)
    d.polygon([(160, 140), (320, 60), (480, 140)], fill=(190, 140, 70), outline=(80, 50, 30))
    label(d, "empty", (250, 200), 40, (80, 50, 30))


@scene("softwalk")
def _(d, im):
    sky(d, (220, 235, 210), (180, 200, 160))
    oval(d, (80, 220, 200, 320), (200, 160, 90))
    face(d, 400, 160, 50)
    d.line((400, 210, 400, 300), fill=(40, 40, 50), width=6)
    d.line((400, 240, 340, 270), fill=(40, 40, 50), width=6)
    d.line((400, 240, 460, 270), fill=(40, 40, 50), width=6)
    label(d, "softly", (40, 40), 42)


@scene("baker")
def _(d, im):
    sky(d, (255, 236, 210), (230, 200, 160))
    face(d, 200, 180, 60)
    d.rectangle((140, 80, 260, 120), fill=(240, 240, 245), outline=(40, 40, 50), width=2)
    face(d, 440, 150, 80)
    label(d, "-er", (290, 40), 48)


@scene("tallest")
def _(d, im):
    sky(d, (180, 220, 255), (140, 190, 90))
    for x, h, c in ((140, 120, (240, 200, 50)), (300, 180, (240, 180, 40)), (460, 250, (240, 160, 30))):
        d.rectangle((x, 340 - h, x + 30, 340), fill=(50, 120, 50))
        oval(d, (x - 30, 340 - h - 50, x + 60, 340 - h + 20), c)
    label(d, "most", (280, 20), 42)


@scene("calm")
def _(d, im):
    sky(d, (170, 200, 220), (120, 160, 180))
    oval(d, (80, 240, 560, 340), (90, 150, 190))
    label(d, "calm", (270, 80), 48)


@scene("puzzle")
def _(d, im):
    sky(d, (255, 240, 210), (230, 210, 170))
    d.rectangle((120, 100, 300, 280), fill=(80, 140, 200), outline=(30, 40, 70), width=3)
    d.rectangle((300, 100, 500, 280), fill=(220, 90, 80), outline=(70, 30, 30), width=3)
    oval(d, (270, 160, 330, 220), (80, 140, 200))
    label(d, "can fit", (250, 30), 40)


@scene("drawing")
def _(d, im):
    sky(d, (255, 248, 230), (230, 220, 200))
    d.rectangle((140, 80, 500, 330), fill=(250, 250, 245), outline=(60, 50, 40), width=4)
    d.polygon([(200, 260), (280, 140), (360, 260)], fill=(80, 150, 90))
    oval(d, (380, 120, 460, 200), (240, 200, 60))
    label(d, "made", (40, 40), 40)


@scene("storm")
def _(d, im):
    sky(d, (70, 80, 100), (40, 50, 70))
    oval(d, (120, 60, 320, 180), (90, 100, 120))
    oval(d, (240, 50, 500, 190), (80, 90, 110))
    d.polygon([(300, 180), (340, 180), (310, 280), (350, 280), (280, 360), (300, 270), (270, 270)], fill=(250, 220, 60))
    label(d, "danger", (40, 20), 36, (255, 230, 180))


@scene("muddy")
def _(d, im):
    sky(d, (200, 220, 180), (140, 120, 80))
    oval(d, (160, 160, 480, 340), (150, 110, 70))
    face(d, 320, 180, 70, color=(180, 140, 90))
    label(d, "mud", (280, 30), 42)


@scene("piano")
def _(d, im):
    sky(d, (240, 230, 210), (210, 190, 170))
    d.rectangle((80, 160, 560, 320), fill=(30, 30, 35), outline=(10, 10, 10), width=3)
    for i in range(8):
        d.rectangle((100 + i * 55, 180, 145 + i * 55, 300), fill=(245, 245, 245), outline=(40, 40, 40))
    label(d, "player", (250, 40), 42)


@scene("card")
def _(d, im):
    sky(d, (255, 230, 240), (230, 200, 210))
    d.rectangle((180, 80, 460, 320), fill=(250, 245, 230), outline=(120, 60, 80), width=4)
    star(d, 320, 180, 40, (220, 80, 120))
    label(d, "made", (40, 40), 40)


@scene("friends")
def _(d, im):
    sky(d, (160, 210, 240), (90, 160, 190))
    d.polygon([(80, 260), (320, 180), (560, 260), (500, 320), (140, 320)], fill=(180, 100, 50))
    face(d, 250, 160, 40)
    face(d, 390, 160, 40)
    label(d, "friends", (250, 30), 40)


@scene("photo")
def _(d, im):
    sky(d, (240, 230, 210), (210, 190, 170))
    d.rectangle((160, 60, 480, 340), fill=(250, 250, 245), outline=(80, 60, 40), width=8)
    face(d, 320, 190, 70)
    label(d, "then", (40, 40), 40)


@scene("toward")
def _(d, im):
    sky(d, (180, 220, 255), (120, 180, 120))
    oval(d, (400, 220, 600, 340), (70, 140, 190))
    oval(d, (80, 200, 180, 280), (240, 220, 80))
    d.polygon([(180, 230), (230, 210), (230, 250)], fill=(230, 140, 40))
    d.polygon([(200, 80), (360, 120), (200, 160)], fill=(200, 60, 60))
    label(d, "toward", (40, 30), 40)


@scene("cutter")
def _(d, im):
    sky(d, (255, 236, 210), (230, 200, 160))
    d.rectangle((80, 180, 400, 320), fill=(230, 200, 150), outline=(120, 80, 40), width=3)
    star(d, 500, 200, 50, (200, 200, 210))
    label(d, "make", (40, 40), 42)


@scene("carry")
def _(d, im):
    sky(d, (200, 230, 180), (140, 180, 110))
    oval(d, (180, 180, 420, 320), (180, 130, 70))
    d.rectangle((250, 100, 360, 190), fill=(80, 110, 170), outline=(30, 40, 70), width=3)
    label(d, "carry", (260, 30), 42)


@scene("bubble")
def _(d, im):
    sky(d, (190, 220, 255), (150, 190, 230))
    oval(d, (200, 80, 440, 320), (200, 230, 255), (80, 120, 170), 4)
    d.line((300, 180, 360, 140), fill=(255, 255, 255), width=6)
    label(d, "pop", (280, 330), 36)


@scene("dictate")
def _(d, im):
    sky(d, (255, 244, 220), (230, 214, 180))
    face(d, 180, 180, 60)
    d.rectangle((300, 120, 540, 300), fill=(250, 250, 245), outline=(60, 50, 40), width=3)
    d.line((330, 170, 510, 170), fill=(80, 80, 90), width=3)
    d.line((330, 210, 490, 210), fill=(80, 80, 90), width=3)
    label(d, "say", (40, 30), 42)


@scene("write")
def _(d, im):
    sky(d, (230, 220, 190), (190, 170, 130))
    d.rectangle((80, 80, 400, 320), fill=(250, 245, 230), outline=(60, 50, 40), width=3)
    d.line((120, 140, 340, 180), fill=(40, 40, 80), width=4)
    d.polygon([(430, 80), (470, 60), (520, 280), (480, 300)], fill=(220, 180, 60), outline=(80, 60, 20))
    label(d, "write", (40, 340), 28)


@scene("owl")
def _(d, im):
    sky(d, (40, 50, 80), (20, 40, 30))
    oval(d, (220, 100, 420, 320), (120, 90, 50))
    oval(d, (250, 150, 310, 220), (240, 230, 160))
    oval(d, (330, 150, 390, 220), (240, 230, 160))
    oval(d, (268, 175, 292, 200), (30, 30, 30))
    oval(d, (348, 175, 372, 200), (30, 30, 30))
    label(d, "see", (40, 30), 42, (240, 240, 220))


@scene("hear")
def _(d, im):
    sky(d, (255, 230, 200), (230, 190, 160))
    oval(d, (80, 140, 220, 320), (210, 70, 60))
    d.rectangle((130, 80, 170, 160), fill=(210, 70, 60))
    face(d, 420, 200, 80)
    d.arc((500, 140, 580, 260), 280, 80, fill=(40, 70, 120), width=6)
    label(d, "hear", (40, 30), 42)


@scene("look")
def _(d, im):
    sky(d, (170, 210, 255), (140, 190, 100))
    oval(d, (80, 220, 180, 320), (240, 80, 80))
    oval(d, (200, 180, 300, 280), (80, 140, 220))
    face(d, 460, 200, 70)
    label(d, "look", (280, 30), 42)


@scene("tower")
def _(d, im):
    sky(d, (200, 230, 255), (160, 190, 140))
    colors = [(200, 70, 60), (70, 120, 190), (230, 180, 50), (70, 160, 90)]
    for i, c in enumerate(colors):
        d.rectangle((250, 280 - i * 50, 390, 330 - i * 50), fill=c, outline=(40, 40, 40), width=2)
    label(d, "build", (40, 30), 42)


@scene("throw")
def _(d, im):
    sky(d, (180, 220, 255), (140, 190, 100))
    oval(d, (400, 80, 500, 180), (230, 120, 40))
    d.arc((80, 80, 460, 280), 200, 350, fill=(40, 70, 120), width=6)
    face(d, 140, 260, 50)
    label(d, "throw", (40, 30), 42)


@scene("tractor")
def _(d, im):
    sky(d, (190, 220, 255), (150, 180, 90))
    d.rectangle((80, 180, 280, 270), fill=(50, 140, 60), outline=(20, 60, 20), width=3)
    oval(d, (90, 240, 170, 330), (40, 40, 40))
    oval(d, (200, 250, 270, 320), (40, 40, 40))
    d.rectangle((300, 220, 520, 290), fill=(160, 100, 50), outline=(60, 40, 20), width=3)
    label(d, "pull", (40, 30), 42)


@scene("feet")
def _(d, im):
    sky(d, (255, 236, 210), (220, 190, 150))
    for i in range(5):
        oval(d, (60 + i * 110, 180, 140 + i * 110, 280), (80, 60, 40))
    label(d, "feet", (280, 40), 42)


@scene("sprout")
def _(d, im):
    sky(d, (200, 230, 255), (150, 120, 70))
    d.rectangle((300, 180, 330, 320), fill=(50, 130, 50))
    oval(d, (220, 120, 320, 200), (70, 160, 70))
    oval(d, (320, 100, 430, 190), (70, 160, 70))
    label(d, "life", (280, 30), 42)


@scene("globe")
def _(d, im):
    sky(d, (20, 30, 60), (10, 20, 40))
    oval(d, (180, 60, 460, 340), (50, 110, 180))
    oval(d, (230, 120, 340, 220), (60, 150, 80))
    oval(d, (320, 200, 420, 290), (70, 160, 90))
    label(d, "earth", (40, 20), 36, (230, 230, 255))


@scene("water")
def _(d, im):
    sky(d, (180, 220, 255), (120, 180, 90))
    d.polygon([(280, 40), (360, 40), (400, 160), (240, 160)], fill=(80, 140, 200))
    for x in (260, 320, 380):
        d.line((x, 170, x - 10, 260), fill=(70, 130, 200), width=4)
    label(d, "water", (250, 320), 36)


@scene("flash")
def _(d, im):
    sky(d, (40, 40, 50), (20, 20, 30))
    d.rectangle((220, 160, 420, 280), fill=(60, 60, 70), outline=(200, 200, 210), width=3)
    oval(d, (280, 180, 360, 260), (180, 200, 220))
    star(d, 320, 80, 40, (255, 240, 140))
    label(d, "light", (40, 20), 36, (255, 240, 180))


@scene("phone")
def _(d, im):
    sky(d, (230, 240, 255), (190, 210, 230))
    d.rounded_rectangle((240, 60, 400, 340), 24, fill=(40, 40, 50))
    d.rounded_rectangle((255, 90, 385, 290), 8, fill=(160, 200, 230))
    label(d, "sound", (40, 30), 36)


@scene("graph")
def _(d, im):
    sky(d, (255, 248, 230), (230, 220, 200))
    d.line((100, 320, 100, 80), fill=(40, 40, 50), width=4)
    d.line((100, 320, 540, 320), fill=(40, 40, 50), width=4)
    d.line((100, 280, 220, 200, 340, 220, 500, 100), fill=(200, 60, 60), width=6)
    label(d, "draw", (40, 30), 36)


@scene("clock")
def _(d, im):
    sky(d, (255, 236, 210), (230, 200, 160))
    oval(d, (180, 60, 460, 340), (250, 250, 245), (40, 40, 50), 6)
    d.line((320, 200, 320, 110), fill=(40, 40, 50), width=6)
    d.line((320, 200, 400, 230), fill=(180, 50, 50), width=6)
    label(d, "time", (40, 20), 36)


@scene("heat")
def _(d, im):
    sky(d, (255, 220, 180), (230, 140, 90))
    d.rounded_rectangle((290, 60, 350, 280), 20, fill=(240, 240, 245), outline=(40, 40, 50), width=3)
    d.rectangle((305, 140, 335, 260), fill=(210, 50, 50))
    oval(d, (270, 250, 370, 350), (210, 50, 50))
    label(d, "heat", (40, 30), 42)


@scene("wheel")
def _(d, im):
    sky(d, (200, 230, 255), (160, 190, 140))
    oval(d, (180, 60, 460, 340), None, (40, 40, 50), 10)
    oval(d, (290, 170, 350, 230), (40, 40, 50))
    for a in range(0, 360, 45):
        rad = math.radians(a)
        d.line((320, 200, 320 + 120 * math.cos(rad), 200 + 120 * math.sin(rad)), fill=(40, 40, 50), width=4)
    label(d, "circle", (40, 20), 36)


@scene("clay")
def _(d, im):
    sky(d, (240, 220, 200), (200, 170, 140))
    oval(d, (180, 140, 460, 320), (180, 110, 70))
    oval(d, (230, 120, 410, 200), (160, 90, 60))
    label(d, "shape", (40, 30), 42)


@scene("measure")
def _(d, im):
    sky(d, (255, 244, 220), (230, 210, 180))
    d.rectangle((60, 170, 580, 230), fill=(240, 210, 70), outline=(80, 60, 20), width=3)
    for x in range(80, 560, 30):
        d.line((x, 170, x, 200 if (x // 30) % 2 == 0 else 190), fill=(40, 40, 40), width=2)
    label(d, "measure", (230, 40), 40)


@scene("looktube")
def _(d, im):
    sky(d, (180, 220, 255), (140, 180, 120))
    d.polygon([(80, 240), (400, 120), (430, 170), (110, 290)], fill=(90, 90, 100))
    oval(d, (430, 80, 600, 220), (90, 160, 80))
    label(d, "look", (40, 30), 42)


@scene("call")
def _(d, im):
    sky(d, (255, 230, 200), (230, 190, 150))
    face(d, 200, 200, 70)
    d.polygon([(270, 180), (360, 150), (360, 210)], fill=(40, 70, 120))
    face(d, 480, 200, 50)
    label(d, "call", (280, 30), 42)


@scene("send")
def _(d, im):
    sky(d, (190, 220, 255), (150, 180, 140))
    d.rectangle((220, 140, 420, 320), fill=(50, 90, 170), outline=(20, 30, 70), width=3)
    d.polygon([(220, 140), (320, 220), (420, 140)], fill=(40, 70, 140))
    d.rectangle((400, 80, 420, 160), fill=(200, 50, 50))
    label(d, "send", (40, 30), 42)


@scene("lead")
def _(d, im):
    sky(d, (40, 40, 55), (25, 25, 35))
    face(d, 320, 140, 50, color=(255, 220, 180))
    d.line((320, 190, 320, 280), fill=(240, 240, 245), width=6)
    d.line((320, 220, 420, 160), fill=(240, 240, 245), width=5)
    for x in (120, 200, 440, 520):
        face(d, x, 280, 28, color=(255, 220, 180))
    label(d, "lead", (40, 20), 36, (240, 240, 245))


@scene("stars")
def _(d, im):
    sky(d, (15, 20, 45), (8, 10, 25))
    for x, y, r in ((80, 60, 10), (160, 120, 8), (240, 50, 12), (400, 80, 9), (500, 40, 14), (560, 140, 8), (120, 200, 7), (480, 220, 11)):
        star(d, x, y, r, (255, 230, 140))
    d.polygon([(0, 300), (200, 220), (400, 280), (640, 200), (640, 400), (0, 400)], fill=(20, 40, 30))
    label(d, "stars", (40, 20), 36, (255, 240, 200))


@scene("moon")
def _(d, im):
    sky(d, (20, 30, 70), (10, 20, 40))
    oval(d, (220, 50, 420, 250), (230, 230, 210))
    oval(d, (280, 50, 460, 230), (20, 30, 70), outline=None, width=0)
    oval(d, (80, 280, 560, 380), (40, 70, 110))
    label(d, "moon", (40, 20), 36, (240, 240, 230))


def star(draw, cx, cy, r, fill):
    pts = []
    for i in range(10):
        ang = math.radians(-90 + i * 36)
        rad = r if i % 2 == 0 else r * 0.4
        pts.append((cx + rad * math.cos(ang), cy + rad * math.sin(ang)))
    draw.polygon(pts, fill=fill)


def draw_lesson(lesson):
    im = Image.new("RGB", (W, H), (240, 230, 210))
    d = ImageDraw.Draw(im)
    fn = SCENES.get(lesson["scene"])
    if not fn:
        raise SystemExit("missing scene " + lesson["scene"])
    fn(d, im)
    d.rectangle((0, 0, W - 1, H - 1), outline=(60, 50, 40), width=4)
    return im


def icon(size):
    im = Image.new("RGB", (size, size), (28, 92, 98))
    d = ImageDraw.Draw(im)
    m = size * 0.12
    d.rounded_rectangle((m, m, size - m, size - m), size * 0.12, fill=(255, 244, 220))
    d.polygon([(size * 0.28, size * 0.62), (size * 0.50, size * 0.30), (size * 0.72, size * 0.62)], fill=(40, 120, 110))
    d.ellipse((size * 0.40, size * 0.22, size * 0.60, size * 0.42), fill=(240, 180, 50))
    return im


def main():
    os.makedirs(ART, exist_ok=True)
    missing = [L["scene"] for L in LESSONS if L["scene"] not in SCENES]
    if missing:
        raise SystemExit("missing scenes: " + ", ".join(missing))
    for lesson in LESSONS:
        path = os.path.join(ART, "art-%s.png" % lesson["id"])
        draw_lesson(lesson).save(path, "PNG")
    assets = os.path.join(ROOT, "assets")
    os.makedirs(assets, exist_ok=True)
    icon(76).save(os.path.join(assets, "Icon.png"), "PNG")
    icon(152).save(os.path.join(assets, "Icon@2x.png"), "PNG")
    print("art", len(LESSONS))


if __name__ == "__main__":
    main()
