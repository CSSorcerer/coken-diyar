#!/usr/bin/env python3
"""Köyün elle yazılanları: python3 tools/arayuz/koy_yazi.py -> assets/arayuz/koy_yazi.webp (512x256)
Tebeşir rakamlar, takvim çentikleri, kara tahta, loncanın kâğıtları, ıslak pul, kapı levhası. Yerleri game/scripts/town/life_koy.gd `CELL`dedir."""
import math
import pathlib
import random
from PIL import Image, ImageDraw, ImageFilter

K = pathlib.Path(__file__).resolve().parent.parent.parent
B = 4  # Büyük çizilir, sonra küçülür.
rnd = random.Random(7)


def yol(im, noktalar, kalin, renk, kuru=.5):
    """Tebeşir çizgisi: yan yana kısa, titrek darbeler; pürüzlü tahtada kopuk kopuk."""
    d = ImageDraw.Draw(im)
    for (x0, y0), (x1, y1) in zip(noktalar, noktalar[1:]):
        n = max(int(math.hypot(x1 - x0, y1 - y0) / 1.5), 2)
        for i in range(n):
            t = i / n
            x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
            for _ in range(7):
                a, r = rnd.random() * 6.28, rnd.random() ** .7 * kalin
                if rnd.random() < kuru:
                    continue
                q = rnd.uniform(.6, 1.7)
                d.ellipse([x + math.cos(a) * r - q, y + math.sin(a) * r - q, x + math.cos(a) * r + q, y + math.sin(a) * r + q], fill=renk + (rnd.randint(120, 245),))


def yay(cx, cy, rx, ry, a0, a1, n=18):
    return [(cx + rx * math.cos(math.radians(a0 + (a1 - a0) * k / n)), cy + ry * math.sin(math.radians(a0 + (a1 - a0) * k / n))) for k in range(n + 1)]


RAKAM = {
    0: [yay(.5, .5, .32, .42, -80, 285)], 1: [[(.3, .26), (.54, .08), (.52, .93)]],
    2: [yay(.48, .3, .3, .22, 190, 380) + [(.2, .9), (.84, .88)]], 3: [yay(.45, .28, .3, .2, 200, 440), yay(.45, .69, .34, .23, -80, 150)],
    4: [[(.62, .07), (.16, .62), (.86, .6)], [(.62, .3), (.6, .95)]], 5: [[(.8, .09), (.3, .1), (.26, .44)] + yay(.46, .66, .33, .26, -110, 140)],
    6: [[(.68, .07), (.32, .42)] + yay(.49, .69, .28, .24, 190, 545)], 7: [[(.16, .12), (.84, .09), (.42, .94)]],
    8: [yay(.5, .28, .25, .2, 90, 450), yay(.5, .7, .31, .23, -90, 270)], 9: [yay(.49, .32, .28, .24, 0, 360) + [(.72, .6), (.55, .95)]]}
TEBESIR = (232, 228, 214)
S = Image.new("RGBA", (512 * B, 256 * B), (0, 0, 0, 0))


def koy(im, x, y):
    S.alpha_composite(im, (x * B, y * B))


for n, cizgi in RAKAM.items():
    im = Image.new("RGBA", (48 * B, 64 * B), (0, 0, 0, 0))
    for c in cizgi:
        yol(im, [(x * 40 * B + 4 * B, y * 58 * B + 3 * B) for x, y in c], 2.6 * B, TEBESIR, .35)
    koy(im, n * 48, 0)

# Takvim: dört çentik ve üstünden geçen beşinci; yanında yarım kalan tek çentik.
im = Image.new("RGBA", (64 * B, 48 * B), (0, 0, 0, 0))
for k in range(4):
    yol(im, [((10 + k * 13 + rnd.uniform(-1, 1)) * B, 5 * B), ((8 + k * 13 + rnd.uniform(-1, 1)) * B, 43 * B)], 2.0 * B, TEBESIR, .3)
yol(im, [(3 * B, 36 * B), (60 * B, 10 * B)], 2.0 * B, TEBESIR, .3)
koy(im, 0, 64)
im = Image.new("RGBA", (16 * B, 48 * B), (0, 0, 0, 0))
yol(im, [(9 * B, 5 * B), (7 * B, 43 * B)], 2.0 * B, TEBESIR, .3)
koy(im, 64, 64)


def pul(im, yer, r, renk, egim):
    """Yuvarlak damga: iki halka, ortada fener, kenarda dalga."""
    c = Image.new("RGBA", (int(r * 2.4), int(r * 2.4)), (0, 0, 0, 0))
    d = ImageDraw.Draw(c)
    m = r * 1.2
    for q, w in ((1.0, .10), (.74, .05)):
        d.ellipse([m - r * q, m - r * q, m + r * q, m + r * q], outline=renk + (225,), width=max(int(r * w), 1))
    d.polygon([(m - r * .2, m - r * .25), (m + r * .2, m - r * .25), (m + r * .28, m + r * .35), (m - r * .28, m + r * .35)], fill=renk + (215,))
    d.arc([m - r * .2, m - r * .55, m + r * .2, m - r * .1], 180, 360, fill=renk + (225,), width=max(int(r * .07), 1))
    for k in range(700):  # Mürekkep her yere değmemiş.
        a, q = rnd.random() * 6.28, rnd.random() * r * 1.1
        d.point((m + math.cos(a) * q, m + math.sin(a) * q), fill=(0, 0, 0, 0))
    im.alpha_composite(c.rotate(egim, Image.BICUBIC), (int(yer[0] - m), int(yer[1] - m)))


def kagit(sayi, renk):
    """Loncanın kâğıdı: kaçıncı denemeyse o kadar damga; kapı çizgisi, yazı satırları, çivi."""
    w, h = 64 * B, 88 * B
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    kenar = [(3 * B + rnd.uniform(-1, 1) * B, y) for y in range(3 * B, h - 6 * B, 6 * B)]
    sag = [(w - 4 * B + rnd.uniform(-1, 1) * B, y) for y in range(3 * B, h - 6 * B, 6 * B)]
    d.polygon(kenar + [(x, h - (5 if (x // (5 * B)) % 2 else 2) * B) for x in range(4 * B, w - 3 * B, 5 * B)] + sag[::-1], fill=renk + (255,))
    for y in range(h):  # Işık yukarıdan, alt köşe isli.
        a = int(70 * (y / h) ** 2)
        d2 = [(0, y), (w, y)]
        ov = Image.new("RGBA", (w, 1), (40, 22, 14, a))
        im.paste(Image.composite(Image.alpha_composite(im.crop((0, y, w, y + 1)), ov), im.crop((0, y, w, y + 1)), im.crop((0, y, w, y + 1)).split()[3]), (0, y))
    d = ImageDraw.Draw(im)
    d.rectangle([9 * B, 12 * B, 54 * B, 17 * B], fill=(138, 32, 24, 235))
    for k in range(5):
        y = (25 + k * 7) * B
        d.line([(9 * B, y), ((52 - (k * 7) % 19) * B, y + rnd.uniform(-1, 1) * B)], fill=(52, 40, 46, 190), width=int(1.4 * B))
    for k in range(sayi):
        pul(im, ((18 + k * 15) * B, (67 - (k % 2) * 7) * B), 10 * B, (150, 34, 26), -14 + k * 22)
    d.ellipse([29 * B, 4 * B, 35 * B, 10 * B], fill=(60, 58, 66, 255))
    d.ellipse([30 * B, 4.6 * B, 32.4 * B, 7 * B], fill=(170, 170, 180, 255))
    return im


for n, renk in enumerate([(226, 208, 168), (208, 200, 190), (228, 184, 140)]):
    koy(kagit(n + 1, renk), 88 + n * 68, 64)

# Kara tahta: çerçevesi ahşap, ortasında silinip yazılmış tebeşir bulutu.
w, h = 128 * B, 92 * B
im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
d = ImageDraw.Draw(im)
d.rounded_rectangle([0, 0, w - 1, h - 1], 4 * B, fill=(58, 36, 22, 255))
for k in range(60):
    x = rnd.randint(0, w)
    y = rnd.choice([rnd.randint(0, 8 * B), rnd.randint(h - 9 * B, h)])
    d.line([(x, y), (x + rnd.randint(10, 60), y + rnd.randint(-2, 2))], fill=(104, 68, 40, 150), width=2)
d.rectangle([7 * B, 7 * B, w - 7 * B, h - 7 * B], fill=(26, 30, 34, 255))
sis = Image.new("RGBA", (w, h), (0, 0, 0, 0))
s = ImageDraw.Draw(sis)
for k in range(34):
    x, y = rnd.gauss(w * .55, w * .17), rnd.gauss(h * .52, h * .16)
    s.ellipse([x - 60, y - 22, x + 60, y + 22], fill=(200, 200, 196, 12))
sis = sis.filter(ImageFilter.GaussianBlur(10))
im.alpha_composite(sis)
d.line([(6 * B, 6 * B), (w - 6 * B, 6 * B)], fill=(140, 96, 56, 255), width=B)
koy(im, 300, 64)

# Islak pul: elle çizilmiş küçük ev, penceresi sarı; altında koyu nem.
im = Image.new("RGBA", (48 * B, 48 * B), (0, 0, 0, 0))
nem = Image.new("RGBA", im.size, (0, 0, 0, 0))
ImageDraw.Draw(nem).ellipse([2 * B, 6 * B, 46 * B, 46 * B], fill=(8, 16, 26, 170))
im.alpha_composite(nem.filter(ImageFilter.GaussianBlur(3 * B)))
d = ImageDraw.Draw(im)
d.rectangle([10 * B, 9 * B, 38 * B, 40 * B], fill=(222, 214, 196, 255))
for k in range(7):
    for x, y in ((10, 11 + k * 4.4), (38, 11 + k * 4.4), (12 + k * 4, 9), (12 + k * 4, 40)):
        d.ellipse([(x - 1.3) * B, (y - 1.3) * B, (x + 1.3) * B, (y + 1.3) * B], fill=(8, 16, 26, 255))
d.rectangle([13 * B, 12 * B, 35 * B, 37 * B], fill=(86, 130, 158, 255))
d.polygon([(16 * B, 24 * B), (24 * B, 15 * B), (32 * B, 24 * B)], fill=(150, 52, 40, 255))
d.rectangle([18 * B, 24 * B, 30 * B, 34 * B], fill=(196, 170, 128, 255))
d.rectangle([22 * B, 26 * B, 26 * B, 30 * B], fill=(255, 214, 84, 255))
koy(im, 432, 64)

# Kapı levhası: pirinç, dört çivili; ad oyunda yazılır.
w, h = 176 * B, 52 * B
im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
d = ImageDraw.Draw(im)
d.rounded_rectangle([0, 0, w - 1, h - 1], 6 * B, fill=(52, 32, 14, 255))
for y in range(3 * B, h - 3 * B):
    t = y / h
    q = .55 + .45 * math.sin(3.1 * (1 - t)) + rnd.uniform(-.03, .03)
    d.line([(3 * B, y), (w - 3 * B, y)], fill=(int(176 * q), int(122 * q), int(52 * q), 255))
d.rounded_rectangle([7 * B, 7 * B, w - 7 * B, h - 7 * B], 3 * B, outline=(74, 44, 18, 255), width=B)
for x in (9, 167):
    for y in (9, 43):
        d.ellipse([(x - 2.6) * B, (y - 2.6) * B, (x + 2.6) * B, (y + 2.6) * B], fill=(244, 208, 128, 255))
koy(im, 0, 160)

# Cemal'in eldiveni (GDD 16 satır 25): üstten, dört parmağı dolu, biri boş ve yana yatık.
im = Image.new("RGBA", (56 * B, 72 * B), (0, 0, 0, 0))
d = ImageDraw.Draw(im)


def parmak(x0, y0, x1, y1, r, renk):
    d.line([(x0 * B, y0 * B), (x1 * B, y1 * B)], fill=renk, width=int(r * 2 * B))
    for x, y in ((x0, y0), (x1, y1)):
        d.ellipse([(x - r) * B, (y - r) * B, (x + r) * B, (y + r) * B], fill=renk)


for kay, deri in ((1.6, (22, 13, 9, 255)), (0, (124, 80, 44, 255))):
    q = 1.4 if kay else 0
    parmak(17, 36, 13, 14, 4.6 + q, deri)
    parmak(26, 34, 25, 8, 4.8 + q, deri)
    parmak(35, 36, 37, 13, 4.6 + q, deri)
    parmak(12, 46, 4 + q, 36, 4.4 + q, deri)
    parmak(42, 40, 51 - q, 33, 2.3 + q, deri if kay else (96, 60, 34, 255))  # Boş olanı.
    d.rounded_rectangle([(11 - q) * B, (32 - q) * B, (43 + q) * B, (56 + q) * B], 7 * B, fill=deri)
    d.rounded_rectangle([(9 - q) * B, (56 - q) * B, (45 + q) * B, (69 + q) * B], 3 * B, fill=deri if kay else (150, 34, 26, 255))
for k in range(9):  # Işık alan dikişler.
    d.line([((13 + k * 3.4) * B, 58 * B), ((14.6 + k * 3.4) * B, 58 * B)], fill=(236, 206, 150, 220), width=B)
for x, y0, y1 in ((12.4, 16, 30), (24, 11, 30), (35.4, 16, 31)):
    d.line([(x * B, y0 * B), ((x + 1) * B, y1 * B)], fill=(178, 126, 78, 210), width=int(1.6 * B))
koy(im, 180, 156)

S.resize((512, 256), Image.LANCZOS).save(K / "assets/arayuz/koy_yazi.webp", quality=88, method=6)
print("koy_yazi.webp", (K / "assets/arayuz/koy_yazi.webp").stat().st_size)
