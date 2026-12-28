#!/usr/bin/env python3
"""Yolun mürekkep resimleri: python3 tools/arayuz/yol.py  ->  assets/arayuz/yol.webp + data/yol_resim.json
Perde gravürleri (480x240), rota haritasının yerleri (128), zarflar ve mühür. Hepsi beyaz mürekkeptir, rengini oyun verir
(zarf ve mühür kendi renginde). Ana arayüz atlasından ayrıdır ki o yeniden çizilince değişmesin. Yeni resim = RESIM'e bir satır."""
import json, math, pathlib, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
K = pathlib.Path(__file__).resolve().parents[2]; S = 4

class Kalem:
    """El çizimi: titreyen, ucu incelen çizgi; tarama; arkadakini silen dolgu."""
    def __init__(s, w, h, seed): s.w, s.h = w, h; s.a = Image.new("L", (w * S, h * S)); s.r = random.Random(seed)
    def _pts(s, p, n=0.5):
        out = []
        for a, b in zip(p, p[1:]):
            k = max(1, int(math.dist(a, b) / 5))
            for i in range(k): t = i / k; out.append((a[0] + (b[0] - a[0]) * t + s.r.gauss(0, n * .6), a[1] + (b[1] - a[1]) * t + s.r.gauss(0, n * .6)))
        return out + [p[-1]]
    def ciz(s, p, w=1.6, a=1.0, uc=True, n=.5):
        q = s._pts(p, n); d = ImageDraw.Draw(s.a); m = len(q)
        for i, (u, v) in enumerate(zip(q, q[1:])):
            t = i / max(1, m - 2); k = w * ((.45 + .55 * math.sin(math.pi * min(1, max(0, t))) ** .6) if uc else 1) * s.r.uniform(.85, 1.15)
            d.line([(u[0] * S, u[1] * S), (v[0] * S, v[1] * S)], fill=int(255 * a * s.r.uniform(.82, 1)), width=max(1, int(k * S)))
            d.ellipse([v[0] * S - k * S / 2, v[1] * S - k * S / 2, v[0] * S + k * S / 2, v[1] * S + k * S / 2], fill=int(255 * a))
    def sil(s, p, a=0): ImageDraw.Draw(s.a).polygon([(x * S, y * S) for x, y in p], fill=int(255 * a))
    def tara(s, p, aci=.8, ara=4.2, w=.8, a=.6, solma=None):
        """Çokgenin içini paralel çizgiyle gölgeler. solma: (x, y) -> 0..1."""
        m = Image.new("L", s.a.size); ImageDraw.Draw(m).polygon([(x * S, y * S) for x, y in p], fill=255); L = Image.new("L", s.a.size); d = ImageDraw.Draw(L)
        cx, cy = s.w / 2, s.h / 2; R = s.w + s.h; dx, dy = math.cos(aci), math.sin(aci); k = -R
        while k < R:
            x, y = cx - dy * k, cy + dx * k; x += s.r.gauss(0, .4)
            for t in np.arange(-R, R, 14):
                u = (x + dx * t, y + dy * t); g = solma(*u) if solma else 1
                if 0 <= u[0] <= s.w and 0 <= u[1] <= s.h and g > .05: d.line([(u[0] * S, u[1] * S), ((u[0] + dx * 14) * S, (u[1] + dy * 14) * S)], fill=int(255 * a * g), width=max(1, int(w * S * (.6 + .4 * g))))
            k += ara * s.r.uniform(.85, 1.15)
        s.a = Image.fromarray(np.maximum(np.asarray(s.a), (np.asarray(L).astype(np.float32) * np.asarray(m) / 255).astype(np.uint8)))
    def bicim(s, p, w=1.7, a=1.0, tara=None, sil=True, **k):
        if sil: s.sil(p)
        if tara: s.tara(p, **tara)
        s.ciz(list(p) + [p[0]], w, a, uc=False, **k)
    def son(s):
        g = np.asarray(s.a.resize((s.w, s.h), Image.LANCZOS)).astype(np.float32) / 255
        rng = np.random.default_rng(3); n = np.asarray(Image.fromarray((rng.random((s.h // 2, s.w // 2)) * 255).astype(np.uint8)).resize((s.w, s.h), Image.BICUBIC)) / 255.
        g = g * (.78 + .22 * n) # kuru mürekkep
        return np.dstack([np.full((s.h, s.w, 3), 255.), np.clip(g, 0, 1) * 255]).astype(np.uint8)

def yay(cx, cy, rx, ry, a, b, n=18): return [(cx + math.cos(t) * rx, cy + math.sin(t) * ry) for t in np.linspace(a, b, n)]
def sapka(k, x, y, r, h, sap, yan=0, benek=True, w=1.7, golge=.55):
    """Mantar: gövde aşağı genişler, şapkanın altı solungaç."""
    s0 = r * .2; k.bicim([(x - s0, y), (x - s0 * 1.0 + yan * .4, y + sap * .5), (x - s0 * 1.7 + yan, y + sap), (x + s0 * 1.7 + yan, y + sap), (x + s0 * 1.0 + yan * .4, y + sap * .5), (x + s0, y)], w, tara=dict(aci=1.5, ara=3.4, a=golge))
    ust = yay(x, y, r, h, math.pi, 2 * math.pi, 22); alt = yay(x, y, r, r * .24, 0, math.pi, 22)
    k.bicim(ust + alt, w); k.ciz(yay(x, y, r, r * .24, math.pi, 2 * math.pi), w * .6, .55)
    for t in np.linspace(.12, .88, 11): u = alt[int(t * 21)]; k.ciz([(x + (u[0] - x) * .3, y + r * .02), u], .8, .7)
    k.tara(ust, aci=.9, ara=4.4, a=golge, solma=lambda q, z: max(0, min(1, (q - x) / r + .15)))
    if benek:
        for t, z, e in ((-.45, .45, .13), (.05, .66, .16), (.42, .38, .1), (-.1, .28, .08)): k.bicim(yay(x + t * r, y - z * h, e * r, e * h * .8, 0, 2 * math.pi, 12), 1, .85)
def zarf(k, x, y, w, a=0, al=1.0):
    q = lambda u, v: (x + (u * math.cos(a) - v * math.sin(a)) * w, y + (u * math.sin(a) + v * math.cos(a)) * w)
    k.bicim([q(-.5, -.33), q(.5, -.33), q(.5, .33), q(-.5, .33)], 1.2, al); k.ciz([q(-.5, -.33), q(0, .06), q(.5, -.33)], 1.1, al); k.bicim([q(.05 + math.cos(t) * .07, .04 + math.sin(t) * .07) for t in np.linspace(0, 6, 8)], .9, al)
def fener_ciz(k, x, y, b, yan=1):
    k.ciz([(x, y), (x, y - b)], 2.4, uc=False); k.ciz([(x, y - b), (x + yan * b * .16, y - b * 1.07), (x + yan * b * .3, y - b)], 1.6); c = x + yan * b * .3
    k.bicim([(c - b * .07, y - b * .92), (c + b * .07, y - b * .92), (c + b * .1, y - b * .7), (c - b * .1, y - b * .7)], 1.3); k.sil([(c - b * .03, y - b * .88), (c + b * .03, y - b * .88), (c + b * .045, y - b * .74), (c - b * .045, y - b * .74)], 1); k.ciz([(c - b * .1, y - b * .92), (c, y - b * 1.0), (c + b * .1, y - b * .92)], 1.6)
    for t in np.linspace(0, 6.28, 11)[:-1]: k.ciz([(c + math.cos(t) * b * .2, y - b * .81 + math.sin(t) * b * .2), (c + math.cos(t) * b * .3, y - b * .81 + math.sin(t) * b * .3)], .9, .75)
def bulut(k, x, y, w, a=.5):
    for n in range(4): k.ciz([(x + n * w * .1, y + n * 4), (x + w * .5, y + n * 4 - 2), (x + w * (1 - n * .13), y + n * 4)], 1, a)
def ay(k, x, y, r):
    k.bicim(yay(x, y, r, r, 0, 6.283, 40), 1.4); k.tara(yay(x, y, r, r, 0, 6.283, 40), aci=.7, ara=3.4, a=.5, solma=lambda q, z: max(0, min(1, (q - x + z - y) / r * .8)))
    for u, v, e in ((-.35, -.2, .16), (.1, .3, .12), (-.1, -.5, .08)): k.ciz(yay(x + u * r, y + v * r, e * r, e * r, 0, 5, 10), .8, .6)
def ada(k, x0, x1, y, dip, seed=1):
    """Yüzen toprak: üstü çim, altı sarkan kök ve kaya."""
    r = random.Random(seed); n = 14; alt = [(x1 - (x1 - x0) * t, y + math.sin(math.pi * t) ** .8 * dip * r.uniform(.55, 1.05) + 6) for t in np.linspace(0, 1, n)]
    ust = [(x0 + (x1 - x0) * t, y + r.uniform(-1.5, 1.5)) for t in np.linspace(0, 1, n)]; k.bicim(ust + alt, 1.6, tara=dict(aci=1.25, ara=4.6, a=.62, solma=lambda q, z: max(.15, min(1, (z - y) / dip * 1.3))))
    for u in alt[2:-2:2]: k.ciz([u, (u[0] + r.uniform(-5, 5), u[1] + r.uniform(8, 20))], 1, .7)
    for _ in range(int((x1 - x0) / 7)): u = r.uniform(x0 + 3, x1 - 3); k.ciz([(u, y), (u + r.uniform(-2, 3), y - r.uniform(3, 7))], .9, .85)
def tas(k, x, y, b, egik=0):
    q = lambda u, v: (x + u * b + egik * v, y - v * b); k.bicim([q(-.32, 0), q(-.32, .7), q(-.18, .95), q(.18, .95), q(.32, .7), q(.32, 0)], 1.4, tara=dict(aci=.7, ara=3.6, a=.5, solma=lambda a_, b_: max(0, min(1, (a_ - x) / b * 2 + .3)))); k.ciz([q(0, .8), q(0, .42)], 1.1); k.ciz([q(-.13, .67), q(.13, .67)], 1.1)
def agac(k, x, y, b, yon=1, seed=2):
    r = random.Random(seed)
    def dal(p, a, l, w, n):
        q = (p[0] + math.cos(a) * l, p[1] + math.sin(a) * l); m = ((p[0] + q[0]) / 2 + r.gauss(0, l * .08), (p[1] + q[1]) / 2 + r.gauss(0, l * .08)); k.ciz([p, m, q], w, uc=False)
        if n: [dal(q, a + e + r.gauss(0, .15), l * r.uniform(.58, .78), w * .62, n - 1) for e in (-.55, .5)]
    dal((x, y), -1.57 + yon * .12, b * .38, b * .055, 4); [k.ciz([(x, y - b * .06), (x + e * b * .13, y + 2)], 2) for e in (-1, 1)]

def perde_1():
    k = Kalem(480, 240, 5); ay(k, 330, 58, 34); bulut(k, 250, 62, 90); bulut(k, 345, 86, 96, .45); ada(k, 14, 112, 168, 40, 3); ada(k, 372, 466, 150, 36, 4); ada(k, 130, 352, 178, 54, 6)
    # Şapel: çatısı yarık, çanı duruyor
    k.bicim([(196, 176), (196, 118), (222, 92), (248, 118), (248, 176)], 1.8, tara=dict(aci=1.5, ara=4, a=.5, solma=lambda x, y: max(.1, min(1, (x - 206) / 40)))); k.bicim([(190, 121), (222, 86), (254, 121), (248, 121), (222, 95), (196, 121)], 1.6); k.bicim([(212, 92), (212, 62), (222, 44), (232, 62), (232, 92)], 1.6); k.bicim([(217, 80), (217, 68), (227, 68), (227, 80)], 1.1); k.ciz([(219, 77), (222, 70), (225, 77)], 1.6); k.ciz([(222, 44), (222, 32)], 1.5); k.ciz([(217, 37), (227, 37)], 1.3)
    k.bicim([(213, 176), (213, 148), (222, 138), (231, 148), (231, 176)], 1.5, tara=dict(aci=1.5, ara=2.4, a=.85)); k.ciz([(236, 98), (232, 110), (239, 118), (234, 130)], 1.4)
    for x, b, e in ((148, 24, .1), (170, 30, -.06), (268, 32, .05), (290, 24, -.14), (314, 28, .1), (32, 26, .16), (58, 20, -.1), (396, 26, -.1), (420, 20, .15)): tas(k, x, 176 if 120 < x < 350 else (168 if x < 120 else 150), b, e)
    agac(k, 88, 168, 82, 1, 4); agac(k, 446, 150, 74, -1, 9); fener_ciz(k, 334, 178, 62, -1)
    # Kopan karolar ve açık mezar: bekçinin son çukuru biraz geniş
    k.bicim([(258, 181), (300, 181), (293, 190), (264, 190)], 1.4, tara=dict(aci=0, ara=2, a=.95)); k.ciz([(304, 178), (316, 150)], 1.8); k.bicim([(312, 152), (321, 154), (322, 142), (314, 140)], 1.2)
    for x, y, r in ((122, 190, 6), (116, 206, 4), (362, 176, 6), (358, 194, 4), (368, 206, 3)): k.bicim([(x - r, y), (x, y - r * .7), (x + r, y), (x, y + r)], 1.1, tara=dict(aci=1, ara=2.4, a=.6))
    for x, y in ((150, 46), (166, 38), (140, 60)): k.ciz([(x - 6, y - 3), (x, y), (x + 6, y - 4)], 1.2)
    return k.son()
def perde_2():
    k = Kalem(480, 240, 8); ay(k, 122, 50, 26); bulut(k, 60, 60, 80); bulut(k, 300, 34, 110, .4); ada(k, 40, 440, 186, 46, 12); ada(k, 2, 34, 150, 20, 5); ada(k, 448, 478, 160, 22, 7)
    sapka(k, 334, 80, 74, 52, 106, 8); sapka(k, 150, 108, 46, 34, 78, -6)
    # Son Posta: mantarların deldiği çatılar
    for x, w, h, d in ((214, 50, 44, 26), (268, 40, 34, 22)):
        k.bicim([(x - w / 2, 188), (x - w / 2, 188 - h), (x + w / 2, 188 - h), (x + w / 2, 188)], 1.6, tara=dict(aci=1.55, ara=4, a=.42, solma=lambda q, z: max(.1, min(1, (q - x) / w + .5)))); k.bicim([(x - w * .62, 188 - h), (x - w * .12, 188 - h - d), (x + w * .3, 188 - h - d * .8), (x + w * .62, 188 - h)], 1.8, tara=dict(aci=.5, ara=3.6, a=.6)); k.bicim([(x - 7, 188 - h * .75), (x + 7, 188 - h * .75), (x + 7, 188 - h * .4), (x - 7, 188 - h * .4)], 1.2); k.sil([(x - 5, 188 - h * .71), (x + 5, 188 - h * .71), (x + 5, 188 - h * .44), (x - 5, 188 - h * .44)], .85); k.ciz([(x, 188 - h * .75), (x, 188 - h * .4)], 1, 0.0)
    sapka(k, 222, 108, 24, 18, 22, 0, w=1.4); sapka(k, 262, 126, 13, 10, 12, 0, False, 1.2)
    # Posta kutusu: ağzından mantar fışkırır, zarflar dökülür
    k.ciz([(98, 186), (98, 158)], 2.6, uc=False); k.bicim([(82, 158), (82, 140), (90, 132), (106, 132), (114, 140), (114, 158)], 1.6, tara=dict(aci=1.5, ara=3.6, a=.45)); k.bicim([(88, 146), (108, 146), (108, 151), (88, 151)], 1.1, tara=dict(aci=0, ara=1.6, a=1)); sapka(k, 92, 134, 11, 9, 12, 0, False, 1.1); sapka(k, 106, 128, 8, 7, 16, 0, False, 1.1)
    for x, y, w, a in ((70, 178, 15, .3), (120, 180, 14, -.2), (190, 60, 16, .4), (232, 44, 13, -.5), (262, 70, 15, .2), (176, 86, 11, -.3), (408, 96, 14, .5), (426, 60, 11, -.4)): zarf(k, x, y, w, a, .95)
    for x, y, r, h, s_ in ((56, 176, 9, 7, 10), (178, 178, 8, 6, 8), (298, 176, 11, 9, 11), (392, 172, 15, 12, 14), (414, 178, 8, 6, 8)): sapka(k, x, y, r, h, s_, 0, False, 1.2)
    # Uçan sporlar
    r = random.Random(4)
    for _ in range(46): x, y = r.uniform(20, 460), r.uniform(16, 172); k.ciz([(x, y), (x + .8, y + .6)], r.uniform(1, 2), .6)
    fener_ciz(k, 372, 188, 58, -1); return k.son()

def yer(f, seed):
    def g(): k = Kalem(128, 128, seed); f(k); return k.son()
    return g
def zemin(k, y, a=12, b=116): k.ciz([(a, y), (40, y + 2), (80, y - 1), (b, y + 1)], 1.3); [k.ciz([(x, y + 6), (x + 11, y + 7)], .9, .8) for x in (26, 58, 88)]
def y_konak(k):
    k.bicim([(30, 96), (30, 62), (92, 62), (92, 96)], 1.8, tara=dict(aci=1.5, ara=4.4, a=.45, solma=lambda x, y: max(0, min(1, (x - 40) / 50)))); k.bicim([(22, 64), (38, 38), (86, 38), (100, 64)], 2, tara=dict(aci=.4, ara=4, a=.55)); [k.ciz(yay(x, 64, 5, 5, 0, math.pi, 7), 1.3) for x in range(28, 98, 10)]
    k.bicim([(54, 96), (54, 74), (61, 69), (68, 74), (68, 96)], 1.5, tara=dict(aci=1.5, ara=2.6, a=.8)); [(k.bicim([(x, 72), (x + 11, 72), (x + 11, 83), (x, 83)], 1.2), k.sil([(x + 2, 74), (x + 9, 74), (x + 9, 81), (x + 2, 81)], .9)) for x in (37, 74)]
    k.bicim([(76, 38), (76, 26), (84, 26), (84, 38)], 1.4); [k.ciz([(80, 24 - n * 5), (84 - n * 3, 20 - n * 5), (80 + n * 2, 16 - n * 5)], 1.1, .8) for n in range(3)]; sapka(k, 44, 36, 9, 8, 6, 0, False, 1.2); zemin(k, 97); fener_ciz(k, 108, 97, 34, -1)
def y_patika(k):
    k.ciz([(20, 110), (52, 92), (44, 76), (76, 62), (70, 48)], 1.8); k.ciz([(44, 114), (74, 94), (64, 78), (90, 64), (82, 48)], 1.8); sapka(k, 30, 62, 20, 15, 22, 0); sapka(k, 102, 52, 16, 12, 36, 0); fener_ciz(k, 92, 100, 40, -1); sapka(k, 14, 92, 9, 7, 9, 0, False, 1.2)
    for x, y in ((52, 104), (58, 88), (62, 72), (76, 56)): k.ciz([(x, y), (x + 9, y - 2)], 1.2, .8)
def y_orman(k): sapka(k, 88, 52, 32, 24, 50, 3); sapka(k, 34, 64, 24, 19, 38, -2); sapka(k, 62, 84, 13, 10, 18, 0, False, 1.4); sapka(k, 12, 90, 9, 7, 12, 0, False, 1.2); zarf(k, 60, 28, 15, .3); zarf(k, 40, 34, 10, -.4); zemin(k, 103)
def y_kovuk(k):
    k.bicim([(18, 104), (26, 74), (24, 48), (14, 40), (112, 40), (104, 48), (100, 74), (112, 104)], 1.9, tara=dict(aci=1.5, ara=4, a=.5)); k.bicim(yay(64, 42, 58, 30, math.pi, 2 * math.pi) + yay(64, 42, 58, 10, 0, math.pi), 1.9, tara=dict(aci=.8, ara=4.4, a=.45, solma=lambda x, y: max(0, min(1, (x - 40) / 70))))
    k.bicim([(44, 104), (42, 82), (52, 66), (70, 64), (82, 80), (82, 104)], 1.8, tara=dict(aci=1.5, ara=1.7, a=1.0)); k.sil(yay(62, 92, 3, 3, 0, 6.3, 10), 0); k.bicim(yay(54, 86, 2.4, 2.4, 0, 6.3, 8), .8, 0.0); zemin(k, 105, 8, 120)
    for x in (52, 72): k.ciz([(x, 66), (x + 1, 76)], 1.2)
def y_halka(k):
    k.bicim(yay(64, 82, 50, 22, 0, 6.283, 40), 1.6); k.ciz(yay(64, 82, 40, 16, 0, 6.283, 40), 1, .6)
    for t in np.linspace(.3, 6.0, 13): x, y = 64 + math.cos(t) * 45, 82 + math.sin(t) * 19; sapka(k, x, y - 4, 4.6, 3.6, 4, 0, False, 1.1)
    k.bicim([(64, 74), (40, 66), (36, 38), (52, 36), (64, 44)], 1.7, tara=dict(aci=0, ara=4, a=.6)); k.bicim([(64, 74), (88, 66), (92, 38), (76, 36), (64, 44)], 1.7, tara=dict(aci=0, ara=4, a=.6)); k.ciz([(64, 44), (64, 76)], 2.2); k.ciz([(56, 28), (64, 18), (72, 28)], 1.4); [k.ciz([(64 + e * 14, 26), (64 + e * 20, 18)], 1.1, .8) for e in (-1, 1)]

def fener():
    k = Kalem(72, 108, 2); k.ciz(yay(36, 18, 10, 12, 3.3, 6.1), 2.4, uc=False); k.bicim([(18, 34), (36, 18), (54, 34)], 2, tara=dict(aci=.5, ara=3.4, a=.7)); k.bicim([(20, 34), (52, 34), (56, 88), (16, 88)], 2); k.bicim([(12, 88), (60, 88), (56, 98), (16, 98)], 2, tara=dict(aci=0, ara=3, a=.7)); k.ciz([(36, 34), (36, 48)], 1.2); k.ciz([(28, 35), (26, 87)], 1.3); k.ciz([(44, 35), (46, 87)], 1.3)
    k.sil([(36, 46), (42, 60), (43, 70), (36, 78), (29, 70), (30, 60)], 1.0); k.sil([(36, 60), (39, 68), (36, 74), (33, 68)], .55); return k.son()

# ---------- Renkli küçükler: zarf ve mühür
def kagit(w, h, cok, seed, ton=(222, 200, 152)):
    r = np.random.default_rng(seed); W, H = w * S, h * S; m = Image.new("L", (W, H)); ImageDraw.Draw(m).polygon([(x * S, y * S) for x, y in cok], fill=255)
    n = np.asarray(Image.fromarray((r.random((h // 6 + 1, w // 6 + 1)) * 255).astype(np.uint8)).resize((W, H), Image.BICUBIC)) / 255.; ic = np.asarray(m.filter(ImageFilter.GaussianBlur(4 * S))) / 255.
    return np.dstack([np.ones((H, W, 3)) * np.array(ton) * (.62 + .22 * n + .28 * np.clip(ic * 1.4 - .5, 0, 1))[..., None], np.asarray(m)]).clip(0, 255).astype(np.uint8)
def ust(im, f):
    p = Image.fromarray(im, "RGBA"); q = Image.new("RGBA", p.size); f(ImageDraw.Draw(q)); p.alpha_composite(q); return p
def mum(d, x, y, r, sc=S):
    rr = random.Random(5); pts = [(x + math.cos(t) * r * rr.uniform(.92, 1.12), y + math.sin(t) * r * rr.uniform(.92, 1.12)) for t in np.linspace(0, 6.283, 22)[:-1]]
    d.polygon([((u + .8) * sc, (v + 1.6) * sc) for u, v in pts], fill=(20, 6, 6, 120)); d.polygon([(u * sc, v * sc) for u, v in pts], fill=(142, 28, 26, 255)); d.ellipse([(x - r * .7) * sc, (y - r * .7) * sc, (x + r * .7) * sc, (y + r * .7) * sc], outline=(84, 10, 12, 255), width=int(sc * r * .1) or 1)
    d.arc([(x - r * .92) * sc, (y - r * .92) * sc, (x + r * .92) * sc, (y + r * .92) * sc], 190, 285, fill=(226, 104, 82, 255), width=int(sc * r * .13) or 1); d.line([((x - r * .38) * sc, (y - r * .1) * sc), (x * sc, (y + r * .26) * sc), ((x + r * .38) * sc, (y - r * .1) * sc)], fill=(84, 10, 12, 255), width=int(sc * r * .14) or 1); d.rectangle([(x - r * .4) * sc, (y - r * .28) * sc, (x + r * .4) * sc, (y + r * .32) * sc], outline=(84, 10, 12, 255), width=int(sc * r * .12) or 1)
def bitir(p, w, h):
    g = Image.new("RGBA", p.size); a = p.split()[3].filter(ImageFilter.GaussianBlur(1.6 * S)); g.putalpha(a.point(lambda v: int(v * .55))); g = Image.alpha_composite(Image.new("RGBA", p.size), g.transform(p.size, Image.AFFINE, (1, 0, -1 * S, 0, 1, -2 * S))); g.alpha_composite(p); return np.asarray(g.resize((w, h), Image.LANCZOS))
def zarf_kapali():
    w, h = 92, 70; im = kagit(w, h, [(6, 9), (85, 7), (87, 61), (7, 63)], 3)
    def f(d):
        L = lambda p, c, e: d.line([(x * S, y * S) for x, y in p], fill=c, width=int(e * S), joint="curve")
        d.polygon([(x * S, y * S) for x, y in ((6, 9), (85, 7), (46, 40))], fill=(255, 238, 196, 90)); L([(7, 63), (37, 34)], (110, 78, 46, 150), 1); L([(87, 61), (54, 34)], (110, 78, 46, 150), 1); L([(6, 9), (46, 41), (85, 7)], (92, 60, 34, 235), 1.7); L([(6, 10), (46, 43), (85, 9)], (255, 240, 205, 120), .8); d.rectangle([68 * S, 44 * S, 80 * S, 57 * S], fill=(70, 98, 104, 210), outline=(240, 226, 190, 230), width=S); L([(70, 54), (74, 48), (78, 54)], (230, 220, 190, 220), 1.1); [L([(14, 50 + n * 4), (14 + 20 - n * 5, 50 + n * 4)], (70, 44, 30, 170), 1) for n in range(3)]; mum(d, 46, 38, 9.5)
    return bitir(ust(im, f), w, h)
def zarf_acik():
    w, h = 92, 84; im = kagit(w, h, [(6, 34), (46, 6), (86, 33), (87, 77), (7, 79)], 4, (196, 168, 118))
    def f(d):
        L = lambda p, c, e: d.line([(x * S, y * S) for x, y in p], fill=c, width=int(e * S), joint="curve"); d.polygon([(x * S, y * S) for x, y in ((16, 14), (74, 11), (77, 60), (17, 62))], fill=(246, 230, 188, 255)); [L([(23, 20 + n * 6), (68 - (n * 13) % 21, 19 + n * 6)], (66, 40, 28, 190), 1.1) for n in range(5)]
        d.polygon([(x * S, y * S) for x, y in ((6, 34), (46, 60), (86, 33), (87, 77), (7, 79))], fill=(214, 188, 138, 255)); L([(6, 34), (46, 60), (86, 33)], (92, 60, 34, 235), 1.6); L([(7, 79), (38, 55)], (110, 78, 46, 170), 1); L([(87, 77), (54, 55)], (110, 78, 46, 170), 1); mum(d, 38, 60, 6); mum(d, 56, 63, 5)
    return bitir(ust(im, f), w, h)
def zarf_bos():
    k = Kalem(92, 70, 6); c = [(7, 9), (85, 8), (86, 61), (8, 62), (7, 9)]
    for a, b in zip(c, c[1:]):
        n = int(math.dist(a, b) / 9)
        for i in range(n): k.ciz([(a[0] + (b[0] - a[0]) * (i + e) / n, a[1] + (b[1] - a[1]) * (i + e) / n) for e in (.1, .6)], 1.8, uc=False)
    for a, b in (((7, 9), (46, 40)), ((46, 40), (85, 8))):
        for i in range(5): k.ciz([(a[0] + (b[0] - a[0]) * (i + e) / 5, a[1] + (b[1] - a[1]) * (i + e) / 5) for e in (.15, .6)], 1.3, .8, uc=False)
    return k.son()
def muhur(): p = Image.new("RGBA", (80 * S, 80 * S)); mum(ImageDraw.Draw(p, "RGBA"), 40, 39, 30); return bitir(p, 80, 80)
def isilti(): y, x = np.mgrid[0:64, 0:64]; r = np.hypot(x - 31.5, y - 31.5) / 32; return np.dstack([np.full((64, 64, 3), 255.), np.clip(1 - r, 0, 1) ** 1.4 * 255]).astype(np.uint8)

RESIM = {"perde_1": perde_1, "perde_2": perde_2, "yer_konak": yer(y_konak, 1), "yer_patika": yer(y_patika, 2), "yer_orman": yer(y_orman, 3), "yer_kovuk": yer(y_kovuk, 4), "yer_halka": yer(y_halka, 5),
    "fener": fener, "zarf_kapali": zarf_kapali, "zarf_acik": zarf_acik, "zarf_bos": zarf_bos, "muhur": muhur, "isilti": isilti}

if __name__ == "__main__":
    W = 1024; P = 3; im = {n: f() for n, f in RESIM.items()}; x = y = P; tall = 0; yer_ = {}
    for n in sorted(im, key=lambda q: (-im[q].shape[0], q)):
        h, w = im[n].shape[:2]
        if x + w + P > W: x, y, tall = P, y + tall + 2 * P, 0
        yer_[n] = [x, y, w, h]; x += w + 2 * P; tall = max(tall, h)
    H = -(-(y + tall + P) // 64) * 64; s = np.zeros((H, W, 4), np.uint8); s[..., :3] = 255
    for n, (x, y, w, h) in yer_.items(): s[y:y + h, x:x + w] = im[n]
    Image.fromarray(s, "RGBA").save(K / "assets/arayuz/yol.webp", lossless=True, method=6, exact=True)
    (K / "data/yol_resim.json").write_text(json.dumps(dict(sorted(yer_.items()))).replace("], ", "],\n ") + "\n", encoding="utf-8"); print(f"yol.webp {W}x{H}, {len(im)} resim, {(K / 'assets/arayuz/yol.webp').stat().st_size // 1024} KB")
