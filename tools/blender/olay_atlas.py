"""Olay atlası (T-F06): ışık mermisi, göz ateşi, iz, yaprak, koli içi, kuş... 8x8 göz, tek doku.
Çalıştır: python3 tools/blender/olay_atlas.py  ->  assets/textures/olay_renk.png
Göz sırası `game/scripts/fx/sprites.gd` C sabitleriyle aynıdır. Beyaza yakın gözler oyunda boyanır, renkliler kendi boyasıyla çizilir."""
import math, pathlib, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = pathlib.Path(__file__).resolve().parents[2]
CELL, S = 128, 384 # Üç kat büyük boyanır, küçültülür.
rnd = random.Random(7); npr = np.random.default_rng(7)

def noise(size, octaves=4, base=4):
    out = np.zeros((size, size)); amp = 1.0; total = 0
    for o in range(octaves):
        g = npr.random((base * 2 ** o + 1,) * 2)
        out += amp * np.asarray(Image.fromarray((g * 255).astype("uint8")).resize((size, size), Image.BICUBIC)) / 255.0
        total += amp; amp *= .55
    return out / total
YY, XX = np.mgrid[0:S, 0:S] / (S - 1.0) * 2 - 1 # -1..1, y aşağı
R, A = np.hypot(XX, YY), np.arctan2(YY, XX)
def sm(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)

def warp(img, power=9, base=5):
    """Fırça titremesi: kenar cetvelle çizilmiş gibi durmaz."""
    a = np.asarray(img).astype(float); dx = (noise(S, 3, base) - .5) * power * 2; dy = (noise(S, 3, base) - .5) * power * 2
    y, x = np.mgrid[0:S, 0:S]; return a[np.clip(y + dy, 0, S - 1).astype(int), np.clip(x + dx, 0, S - 1).astype(int)]

def light(value):
    """Işık: beyaz boya, saydamlığı parlaklığı; içinde fırça telleri."""
    v = np.clip(value, 0, 1); tel = .86 + .28 * (noise(S, 3, 10) - .5) * 2
    out = np.ones((S, S, 4)) * 255; out[..., 3] = np.clip(v * tel, 0, 1) * 255; return out

def flame(tip=.95, wide=.42, bend=0.0, seed=0, hollow=0.0):
    """Yukarı doğru dilli alev."""
    n = noise(S, 4, 4); y = -YY # yukarı +
    x = XX - bend * (y + .6) ** 2 * .5 + (n - .5) * .34 * sm(-.7, .9, y)
    t = (y + .82) / (tip + .82); w = wide * np.sin(np.clip(t, 0, 1) ** .62 * math.pi) ** .8 * (1.12 - .55 * np.clip(t, 0, 1))
    body = sm(1.0, .25, np.abs(x) / np.maximum(w, .001)) * (t > 0) * (t < 1)
    core = sm(.62, .1, np.abs(x) / np.maximum(w, .001)) * sm(.75, .1, t)
    return np.clip(body * .62 + core * .55 - hollow * sm(.3, .0, np.hypot(x / .8, (y + .3))), 0, 1)

def turned(v): return np.rot90(v, -1) # yukarı -> sağ

def paint(draw, shade=.35, edge=(18, 16, 26), grain=.16, rim=True, power=6):
    """Renkli küçük resim: çizilir, koyu kontur, üstten ışık ve fırça lekesi alır."""
    im = Image.new("RGBA", (S, S), (0, 0, 0, 0)); draw(ImageDraw.Draw(im)); a = warp(im, power)
    mask = a[..., 3] / 255.0; n = noise(S, 4, 7)
    fat = np.asarray(Image.fromarray((mask * 255).astype("uint8")).filter(ImageFilter.MaxFilter(11))).astype(float) / 255
    soft = np.asarray(Image.fromarray((mask * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(16))).astype(float) / 255
    lit = 1 + grain * 2 * (n - .5) * 2 - shade * sm(-.7, .9, YY)
    if rim: # üst kenara vuran ışık
        up = np.roll(soft, 14, 0); lit += .55 * np.clip(soft - up, 0, 1) * mask
        lit -= .45 * np.clip(1 - soft, 0, 1) * mask
    out = np.zeros((S, S, 4)); 
    for c in range(3): out[..., c] = np.clip(a[..., c] * lit, 0, 255) * mask + edge[c] * (1 - mask)
    out[..., 3] = fat * 255; return out

def pt(x, y): return ((x + 1) * S / 2, (y + 1) * S / 2)
def poly(d, ps, c): d.polygon([pt(*p) for p in ps], fill=c)
def line(d, ps, w, c): d.line([pt(*p) for p in ps], fill=c, width=int(w * S / 2), joint="curve"); [d.ellipse([pt(x, y)[0] - w * S / 4, pt(x, y)[1] - w * S / 4, pt(x, y)[0] + w * S / 4, pt(x, y)[1] + w * S / 4], fill=c) for x, y in ps]
def oval(d, x, y, rx, ry, c): d.ellipse([*pt(x - rx, y - ry), *pt(x + rx, y + ry)], fill=c)
def blob(cx, cy, rx, ry, n=11, rough=.18): return [(cx + rx * math.cos(k * math.tau / n) * rnd.uniform(1 - rough, 1 + rough), cy + ry * math.sin(k * math.tau / n) * rnd.uniform(1 - rough, 1 + rough)) for k in range(n)]
def mask_of(draw, blur=2, power=8):
    im = Image.new("L", (S, S), 0); draw(ImageDraw.Draw(im)); return warp(im.filter(ImageFilter.GaussianBlur(blur)), power) / 255.0
def ink(value, tone=(255, 255, 255)):
    out = np.zeros((S, S, 4)); out[..., :3] = tone; out[..., 3] = np.clip(value, 0, 1) * 255; return out
def strokes(rays, r0, r1, wide, jag=.3):
    """Merkezden çıkan, ucu sivrilen fırça vuruşları."""
    v = np.zeros((S, S))
    for k in range(rays):
        a = k * math.tau / rays + rnd.uniform(-.2, .2); far = r1 * rnd.uniform(1 - jag, 1); w = wide * rnd.uniform(.6, 1.2)
        along, side = XX * math.cos(a) + YY * math.sin(a), -XX * math.sin(a) + YY * math.cos(a); t = (along - r0) / (far - r0)
        v = np.maximum(v, sm(1, .2, np.abs(side) / (w * np.sin(np.clip(t, .001, .999) ** .5 * math.pi) + .002)) * (t > 0) * (t < 1))
    return v
def ring(r, w, gaps=0.0, brush=.05):
    n = noise(S, 4, 5); d = np.abs(R - r - (n - .5) * brush * 2); return sm(w, w * .25, d) * (1 - gaps * sm(.45, .62, noise(S, 3, 6)))

cells = []
def put(value): cells.append(value)

# 0-7 mermi, iz, kıvılcım, vuruş yıldızı, ağız burgusu, göz ateşi
for s in (0, 1): # Fener ışığından mermi: önde camın baklavası, arkada yalayan alev.
    f = turned(flame(.96, .40, (.25, -.3)[s])[::-1]); dia = sm(.2, .12, np.abs(XX - .48) * .75 + np.abs(YY) * 1.0)
    cage = sm(.05, .015, np.abs(np.abs(XX - .48) * .75 + np.abs(YY) - .24)); put(light(f[:, ::1] * .8 + dia + cage * .5))
n = noise(S, 4, 5); put(light(sm(1, .1, np.abs(YY + (n - .5) * .3) / (.32 * np.clip((XX + 1) / 2, 0, 1) ** 1.3 + .01)) * sm(1.0, .75, XX) * (.35 + .65 * (noise(S, 3, 9) > .47))))
put(light(np.maximum(strokes(4, .0, .95, .07, .25), sm(.22, 0, R))))
put(light(np.maximum(strokes(13, .12, .98, .085, .55), sm(.42, .05, R + (noise(S) - .5) * .3))))
sw = np.abs(((A + 3.2 * R + (noise(S) - .5) * .8) / math.tau * 2) % 1 - .5) * 2; put(light(sm(.55, .95, sw) * sm(1, .6, R) * sm(.12, .35, R)))
for s in (0, 1): # Göz ateşi: alevin içinde dik gözbebeği.
    f = turned(flame(.97, .5, (.3, -.35)[s])[::-1]); eye = sm(.34, .26, np.hypot((XX - .38) / 1.0, YY / .8)); slit = sm(.075, .03, np.abs(YY)) * 0 + sm(.06, .025, np.abs(XX - .42) + .16 * np.abs(YY)) * (np.abs(YY) < .22)
    put(light(np.clip(f * .75 + eye, 0, 1) * (1 - .92 * slit)))
# 8-15 parıltı, alev dilleri, kaçan ışık, sis, sütun, ışınlar
put(light(sm(1, 0, R + (noise(S, 3, 4) - .5) * .16) ** 1.7))
put(light(flame(.95, .36, .3))); put(light(flame(.8, .46, -.35)))
gx = XX - .3 * np.sin(YY * 3.4 + .6); put(light(sm(1, .1, np.abs(gx) / (.2 * np.sin(np.clip((YY + 1) / 2, .001, 1) ** .7 * math.pi) + .01)) * (.6 + .4 * noise(S, 3, 8)) + sm(.17, .05, np.hypot(gx, YY + .45)) * .7))
for s in (0, 1): m = noise(S, 5, 3); put(ink(sm(.98, .2, R) * sm(.3, .72, m * .75 + .42 * (1 - R)) * .95, (235, 238, 245)))
b = np.abs(XX + (noise(S, 3, 3) - .5) * .12); put(light((sm(.16, .0, b) * .9 + sm(.55, .05, b) * .34 + sm(.05, .0, np.abs(np.abs(XX + .1 * np.sin(YY * 4)) - .3)) * .35) * sm(-1, .1, YY) * sm(1, .8, YY)))
put(light(strokes(17, .22, .98, .05, .6) * sm(1, .3, R) + sm(.4, 0, R) * .5))
# 16-23 yerdeki izler
def sole(d): d.polygon([pt(*p) for p in [(-.16, -.86), (.12, -.9), (.3, -.62), (.3, -.2), (.2, .12), (-.12, .12), (-.27, -.2), (-.3, -.62)]], fill=255); d.polygon([pt(*p) for p in [(-.17, .26), (.17, .26), (.22, .6), (.1, .86), (-.12, .86), (-.22, .6)]], fill=255); [d.line([pt(-.3, y), pt(.32, y + .05)], fill=90, width=9) for y in (-.7, -.5, -.3, -.1, .42, .62)]
put(ink(mask_of(sole, 5) * (.55 + .6 * noise(S, 3, 8))))
def hoof(d): [d.polygon([pt(*p) for p in [(s * .08, -.7), (s * .55, -.45), (s * .62, .15), (s * .34, .55), (s * .08, .4)]], fill=255) for s in (-1, 1)]; [line(d, [(s * .5, -.5), (s * .75, -.8), (s * .8, -.95)], .035, 150) for s in (-1, 1)]; line(d, [(0, .5), (.1, .8), (-.06, .97)], .035, 150)
put(ink(mask_of(hoof, 4) * (.6 + .5 * noise(S, 3, 8))))
def claw(d):
    for k, x in enumerate((-.45, 0, .42)): d.polygon([pt(x - .02, -.9 + .12 * abs(k - 1)), pt(x + .1, -.1), pt(x + .05 - .1 * k, .85 - .15 * abs(k - 1)), pt(x - .05, 0)], fill=255)
put(ink(mask_of(claw, 3)))
put(light(ring(.88, .05, .5) + ring(.6, .045, .3) * .7 + ring(.32, .04, .2) * .5))
put(ink(ring(.74, .24, .55, .1) * (.5 + .6 * noise(S, 4, 9)), (235, 236, 240)))
sig = ring(.9, .035, .25, .02) + ring(.7, .025, .3, .02) # Fener yemini: camın baklavası ve sekiz yol işareti
def signs(d):
    for k in range(8):
        a = k * math.tau / 8; c = (.8 * math.cos(a), .8 * math.sin(a)); q = rnd.random(); u = (math.cos(a) * .07, math.sin(a) * .07); v = (-u[1], u[0])
        line(d, [(c[0] - u[0], c[1] - u[1]), (c[0] + u[0], c[1] + u[1])], .022, 255); line(d, [c, (c[0] + v[0] * (1 if q > .5 else -1) + u[0] * .6, c[1] + v[1] * (1 if q > .5 else -1) + u[1] * .6)], .022, 255)
    for r in (.56, .3): d.polygon([pt(0, -r * 1.05), pt(r * .72, 0), pt(0, r * 1.05), pt(-r * .72, 0)], outline=255, width=9)
    line(d, [(0, -.6), (0, .6)], .015, 170); line(d, [(-.4, 0), (.4, 0)], .015, 170)
put(light(np.clip(sig + mask_of(signs, 1, 4), 0, 1) + sm(.8, 0, R) * .12))
fr = np.zeros((S, S))
for k in range(7): # Buz çiçeği: Gözcü'nün soğuğu
    a = k * math.tau / 7 + .3
    for q, l, o in [(0, .92, 0), (.7, .34, .34), (-.7, .34, .34), (.7, .22, .58), (-.7, .22, .58)]:
        x0, y0 = o * math.cos(a), o * math.sin(a); al, si = (XX - x0) * math.cos(a + q) + (YY - y0) * math.sin(a + q), -(XX - x0) * math.sin(a + q) + (YY - y0) * math.cos(a + q); fr = np.maximum(fr, sm(.035, .008, np.abs(si)) * (al > 0) * sm(l, l * .4, al))
put(light(fr * .85 + sm(.9, .1, R + (noise(S) - .5) * .5) * .3))
def cracks(d):
    for k in range(9):
        a = k * math.tau / 9 + rnd.uniform(-.2, .2); p = (0, 0); ps = [p]
        for q in range(5): a += rnd.uniform(-.45, .45); p = (p[0] + .18 * math.cos(a), p[1] + .18 * math.sin(a)); ps.append(p)
        for q in range(5): line(d, ps[q:q + 2], .05 - .008 * q, 255)
put(light(mask_of(cracks, 1, 5) + sm(.5, 0, R) * .3))
# 24-31 kopan küçükler
put(paint(lambda d: (poly(d, blob(0, .05, .62, .5, 7, .25), (120, 126, 150)), poly(d, [(-.3, -.3), (.25, -.36), (.1, 0), (-.35, .05)], (158, 164, 184)))))
put(paint(lambda d: (line(d, [(-.6, .35), (.45, -.35)], .2, (206, 196, 168)), oval(d, .5, -.48, .19, .16, (222, 212, 186)), oval(d, .62, -.3, .17, .15, (222, 212, 186)), poly(d, [(-.85, .4), (-.5, .2), (-.5, .55), (-.75, .7)], (160, 146, 120)))))
put(paint(lambda d: (poly(d, [(-.7, -.35), (-.1, -.6), (.6, -.4), (.75, .1), (.45, .15), (.55, .62), (.2, .35), (0, .8), (-.2, .35), (-.55, .6), (-.5, .1)], (60, 74, 78)), line(d, [(-.4, -.3), (-.1, .3)], .05, (36, 46, 52)), line(d, [(.2, -.4), (.25, .2)], .05, (36, 46, 52)))))
put(paint(lambda d: ([oval(d, rnd.uniform(-.45, .45), rnd.uniform(-.3, .35), .24, .2, c) for c in [(38, 84, 62), (52, 112, 80), (44, 96, 70), (74, 140, 98), (60, 122, 86), (90, 158, 110)] for _ in (0, 1)])))
put(paint(lambda d: (poly(d, [(0, -.85), (.2, -.55), (.42, -.5), (.35, -.2), (.6, 0), (.3, .15), (.38, .42), (.08, .45), (0, .7), (-.08, .45), (-.38, .42), (-.3, .15), (-.6, 0), (-.35, -.2), (-.42, -.5), (-.2, -.55)], (150, 92, 44)), line(d, [(0, -.7), (0, .95)], .05, (92, 54, 30)))))
put(paint(lambda d: (poly(d, [(-.9, .1), (-.4, -.22), (.2, -.25), (.85, 0), (.3, .22), (-.35, .26)], (138, 120, 58)), line(d, [(-.95, .12), (.8, 0)], .04, (88, 74, 36)))))
put(paint(lambda d: (line(d, [(-.8, .3), (0, .06), (.8, -.3)], .09, (206, 176, 98)), line(d, [(-.55, -.25), (.1, .15), (.6, .35)], .07, (178, 146, 76)), line(d, [(-.2, -.5), (.1, .5)], .06, (222, 194, 120)))))
put(paint(lambda d: (poly(d, [(-.85, .5), (-.5, .05), (0, -.3), (.6, -.55), (.85, -.5), (.6, -.1), (.1, .25), (-.45, .5)], (44, 46, 66)), line(d, [(-.95, .62), (.7, -.45)], .045, (120, 122, 146)))))
# 32-39 kolinin içi: her biri birinin yarım kalan işi
PAPER, INKC = (214, 198, 160), (74, 60, 56)
put(paint(lambda d: (poly(d, [(-.8, -.5), (.8, -.55), (.82, .5), (-.78, .55)], PAPER), line(d, [(-.8, -.5), (0, .12), (.8, -.55)], .05, (150, 132, 100)), oval(d, 0, .12, .19, .18, (168, 38, 36)), oval(d, 0, .1, .09, .08, (210, 74, 60)))))
put(paint(lambda d: (poly(d, [(-.6, -.85), (.55, -.8), (.6, .3), (.35, .45), (.4, .7), (.05, .6), (-.2, .85), (-.62, .7)], PAPER), [line(d, [(-.42, y), (rnd.uniform(.05, .42), y + .02)], .035, INKC) for y in (-.6, -.42, -.24, -.06, .12, .3)])))
put(paint(lambda d: (poly(d, [(-.62, -.8), (.62, -.76), (.6, .8), (-.6, .76)], (196, 180, 146)), poly(d, [(-.48, -.64), (.48, -.6), (.46, .5), (-.46, .48)], (84, 66, 58)), oval(d, -.16, -.16, .14, .17, (188, 158, 126)), oval(d, .2, -.02, .11, .13, (196, 166, 134)), poly(d, [(-.4, .48), (-.3, .08), (0, .05), (.06, .48)], (44, 36, 46)), poly(d, [(.04, .48), (.1, .16), (.32, .15), (.38, .48)], (110, 48, 44)))))
put(paint(lambda d: (poly(d, [(-.55, -.1), (.3, -.12), (.42, -.55), (.62, -.62), (.8, -.4), (.62, -.25), (.55, .2), (.48, .6), (.34, .6), (.3, .22), (-.3, .24), (-.34, .6), (-.48, .6), (-.55, .2)], (164, 106, 58)), poly(d, [(.3, -.12), (.42, -.55), (.3, -.5), (.18, -.12)], (190, 60, 50)), line(d, [(-.55, -.05), (-.8, .2)], .07, (120, 74, 44)), line(d, [(-.6, .68), (-.15, .74), (.62, .68)], .07, (108, 72, 46)))))
put(paint(lambda d: (poly(d, [(-.35, -.8), (.15, -.8), (.15, .15), (.62, .35), (.66, .66), (.35, .74), (-.3, .5), (-.36, .1)], (150, 60, 56)), [line(d, [(-.36, y), (.15, y)], .09, (216, 196, 160)) for y in (-.6, -.3, 0)], line(d, [(-.36, -.78), (.15, -.78)], .14, (222, 204, 170)))))
put(paint(lambda d: (d.ellipse([*pt(-.85, -.3), *pt(-.25, .3)], outline=(196, 150, 70), width=26), line(d, [(-.25, 0), (.8, 0)], .13, (196, 150, 70)), line(d, [(.5, 0), (.5, .3)], .12, (170, 126, 56)), line(d, [(.75, 0), (.75, .24)], .12, (170, 126, 56)))))
put(paint(lambda d: (poly(d, blob(0, .1, .78, .46, 14, .06), (186, 124, 62)), [line(d, [(x, -.22), (x + .14, .12)], .07, (232, 184, 116)) for x in (-.4, -.1, .2)], poly(d, [(-.82, .2), (0, .32), (.82, .18), (.6, .62), (-.6, .62)], (196, 190, 170)))))
put(paint(lambda d: (poly(d, [(-.9, -.22), (.7, -.3), (.9, -.05), (.72, .1), (.86, .26), (-.6, .32), (-.92, .12)], (156, 112, 64)), line(d, [(-.8, .04), (.7, -.04)], .025, (98, 66, 38)), d.ellipse([*pt(-.3, -.2), *pt(.14, .2)], outline=(150, 44, 38), width=10))))
# 40-47 para, ip, cam, taç yaprağı, damla, yol işareti
put(paint(lambda d: (oval(d, 0, 0, .8, .8, (196, 138, 44)), oval(d, 0, 0, .62, .62, (240, 196, 90)), poly(d, [(0, -.42), (.3, 0), (0, .42), (-.3, 0)], (170, 114, 36)), oval(d, -.3, -.32, .12, .1, (255, 238, 178))), shade=.2))
put(paint(lambda d: (oval(d, 0, 0, .2, .8, (214, 158, 58)), oval(d, -.05, -.1, .07, .55, (255, 226, 140))), shade=.2))
put(paint(lambda d: line(d, [(-.8, .2), (-.45, -.3), (-.1, .25), (.2, -.2), (.4, .25), (.8, -.1)], .1, (188, 152, 98))))
put(paint(lambda d: (poly(d, [(-.5, .55), (-.2, -.7), (.55, -.2), (.3, .5)], (150, 196, 214)), poly(d, [(-.2, -.7), (0, -.1), (-.3, .3)], (222, 242, 248)))))
put(light(sm(1, .1, np.hypot(XX / .8, (YY + .12 * np.cos(XX * 3)) / .34)) * .9))
put(light(sm(1, .55, np.where(YY > .15, np.hypot(XX / .52, (YY - .25) / .52), np.abs(XX) / (.5 * np.clip((YY + .95) / 1.1, .001, 1) ** 1.2 + .001))) * .8 + sm(.2, .05, np.hypot(XX + .16, YY - .15))))
def rune(ps):
    def f(d): [line(d, p, .11, 255) for p in ps]
    m = mask_of(f, 1, 5); halo = np.asarray(Image.fromarray((m * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(26))) / 255.0; put(light(m + halo * .5))
rune([[(0, -.75), (0, .75)], [(0, -.3), (.42, -.62)], [(0, .15), (-.42, -.18)]]); rune([[(-.35, -.7), (.35, 0), (-.35, .7)], [(-.1, 0), (-.5, 0)]])
# 48-55 karga, yarasa, fare
CR, CG = (24, 25, 38), (58, 62, 88)
def crow(w): return lambda d: (poly(d, [(-.55, .12), (-.15, -.08), (.4, -.12), (.62, -.02), (.4, .14), (-.1, .2), (-.6, .3)], CR), poly(d, [(.55, -.1), (.86, .0), (.58, .06)], (92, 86, 80)), poly(d, [(-.15, -.05), (.22, -.06), (-.05, w * .55), (-.5, w * .92), (-.42, w * .5)], CR), line(d, [(0, -.02), (-.28, w * .6)], .03, CG), poly(d, [(0, 0), (.25, -.02), (.32, w * .5), (.1, w * .8), (.06, w * .4)], CG))
for w in (-1, -.1, .85): put(paint(crow(w), power=4))
put(paint(lambda d: (poly(d, [(-.7, .5), (-.45, .0), (0, -.32), (.2, -.62), (.5, -.62), (.6, -.4), (.42, -.1), (.2, .34), (-.2, .46)], CR), poly(d, [(.55, -.6), (.88, -.46), (.56, -.4)], (92, 86, 80)), oval(d, .42, -.5, .05, .05, (170, 190, 210)), line(d, [(-.3, .1), (.05, .2)], .04, CG), line(d, [(.02, .4), (.02, .72)], .05, (70, 60, 56)), line(d, [(.18, .34), (.2, .72)], .05, (70, 60, 56)))))
def bat(u): return lambda d: (poly(d, [(0, -.1), (.35, -.35 * u - .1), (.92, -.5 * u), (.72, .1 - .1 * u), (.5, .06), (.32, .26), (.12, .12), (0, .32), (-.12, .12), (-.32, .26), (-.5, .06), (-.72, .1 - .1 * u), (-.92, -.5 * u), (-.35, -.35 * u - .1)], (40, 32, 48)), oval(d, 0, -.02, .15, .24, (62, 48, 62)), poly(d, [(-.13, -.16), (-.16, -.42), (0, -.24), (.16, -.42), (.13, -.16)], (62, 48, 62)))
put(paint(bat(1), power=4)); put(paint(bat(-.9), power=4))
def rat(s): return lambda d: (poly(d, [(-.4, .2), (-.38, -.12), (0, -.3), (.4, -.18), (.8, .1), (.5, .22), (0, .28)], (74, 62, 66)), oval(d, .36, -.22, .12, .12, (112, 88, 88)), oval(d, .56, -.02, .035, .035, (220, 210, 190)), line(d, [(-.4, .12), (-.7, .02 * s), (-.95, .16 * s)], .045, (140, 100, 96)), line(d, [(-.2, .2), (-.2 - .16 * s, .42)], .06, (60, 48, 52)), line(d, [(.3, .2), (.3 + .16 * s, .42)], .06, (60, 48, 52)))
put(paint(rat(1), power=4)); put(paint(rat(-1), power=4))
# 56-63 uzaktaki yolcular, geçit burgusu, arma, ruh, toprak, ince halka
def walker(kind):
    def f(d):
        poly(d, [(-.3, .9), (-.22, 0), (-.1, -.35), (.12, -.35), (.25, 0), (.3, .9)], 255); oval(d, .02, -.52, .15, .18, 255)
        if kind == 0: line(d, [(.15, -.2), (.5, -.35), (.5, -.75)], .05, 255); oval(d, .5, -.6, .07, .1, 255)
        if kind == 1: poly(d, [(-.75, -.32), (.3, -.52), (.36, -.28), (-.7, -.08)], 255)
        if kind == 2: line(d, [(.35, -.8), (.2, .6)], .05, 255); poly(d, [(.26, -.95), (.5, -.92), (.44, -.62), (.28, -.64)], 255)
    return mask_of(f, 4, 6)
for k in (0, 1, 2): put(ink(walker(k) * sm(1.0, .2, YY)))
q = (A * 2 + 5.5 * R + (noise(S) - .5) * 1.4); put(light((.35 + .65 * sm(.2, .9, np.sin(q) * .5 + .5)) * sm(1, .7, R) * sm(.0, .45, R) + ring(.86, .06, .3) * .6))
def crest(d):
    d.polygon([pt(0, -.5), pt(.24, 0), pt(0, .5), pt(-.24, 0)], fill=255)
    for s in (-1, 1): [line(d, [(s * .3, .2 - .12 * k), (s * (.62 + .1 * k), -.02 - .2 * k), (s * (.88 - .04 * k), -.3 - .2 * k)], .07, 235) for k in range(3)]
m = mask_of(crest, 2, 6); put(light(m + np.asarray(Image.fromarray((m * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(24))) / 255.0 * .5))
gx = XX - .12 * np.sin(YY * 4); body = sm(1, .4, np.where(YY < -.25, np.hypot(gx / .42, (YY + .25) / .55), np.abs(gx) / (.42 * np.clip(1 - (YY + .25) / 1.2, .001, 1)))) * .75
face = sum(sm(1, .5, np.hypot((gx - x) / rx, (YY - y) / ry)) for x, y, rx, ry in [(-.15, -.35, .08, .13), (.15, -.35, .08, .13), (0, -.05, .07, .15)]); put(light(body * (1 - .85 * np.clip(face, 0, 1))))
put(paint(lambda d: (poly(d, blob(0, .05, .6, .46, 9, .25), (70, 56, 54)), poly(d, blob(-.1, -.12, .3, .18, 7, .25), (102, 84, 74)), line(d, [(.2, .1), (.6, .5)], .03, (120, 100, 76)))))
put(light(ring(.86, .09, .35, .05)))

assert len(cells) == 64, len(cells)
atlas = Image.new("RGBA", (CELL * 8, CELL * 8), (0, 0, 0, 0))
for k, c in enumerate(cells):
    c = np.clip(c, 0, 255); edge = sm(1.0, .955, np.maximum(np.abs(XX), np.abs(YY))); c[..., 3] *= edge # Komşu göze taşmasın.
    pre = c.copy(); pre[..., :3] *= pre[..., 3:] / 255 # Küçültürken kenar rengi bozulmasın.
    im = Image.fromarray(pre.astype("uint8"), "RGBA").resize((CELL, CELL), Image.LANCZOS); a = np.asarray(im).astype(float)
    a[..., :3] = np.where(a[..., 3:] > 0, np.clip(a[..., :3] * 255 / np.maximum(a[..., 3:], 1), 0, 255), c[..., :3].mean((0, 1)))
    atlas.paste(Image.fromarray(a.astype("uint8"), "RGBA"), (k % 8 * CELL, k // 8 * CELL))
atlas.save(ROOT / "assets/textures/olay_renk.png", optimize=True)
print("olay_renk.png", (ROOT / "assets/textures/olay_renk.png").stat().st_size)
