"""Çerçeveler, düğmeler, çubuklar, mühürler, damgalar: kurye loncasının eşyaları gibi (deri, demir köşe, koli ipi, mum mühür).
Her işlev (resim, kenar payı) döner; pay 9 parçalı çizim içindir (sol, üst, sağ, alt). Yeni parça = PARTS'a bir satır."""
import numpy as np
from boya import *

def tiled(mat, w, h, m, tile, seed):
    """Orta bölümü dikişsiz döşenen yüzey: dokunun başı kenar payına oturur."""
    c, hgt = mat(tile[0], tile[1], seed)
    iy, ix = (np.arange(h) - m[1]) % tile[1], (np.arange(w) - m[0]) % tile[0]
    return c[iy][:, ix], hgt[iy][:, ix]

def rivet(img, x, y, cx, cy, r=3.4):
    d = disc(x, y, cx, cy, r); hgt = np.sqrt(np.clip(1 - (np.hypot(x - cx, y - cy) / r) ** 2, 0, 1)) * r
    return over(shadow(np.dstack([img[..., :3], img[..., 3]]), 0.1, 0, 0, 0), shadow(shade(hgt, np.ones(x.shape + (3,)) * rgb("6d6a70"), cover(d), 0.7), 1.2, 1, 1))

def metal_plate(x, y, d, seed, gloss=0.4, thick=3.2, tones=None):
    h, w = x.shape; c, hg = iron(w, h, seed, *([tones] if tones else []))
    return shadow(shade(bump(d, 3.0, thick) + hg * 0.7, c, cover(d), gloss, wear=0.8, seed=seed), 2.2, 1, 2, 0.8)

def corner(x, y, w, h, size, seed, thick=11):
    """Dört köşeye demir: iki kolu incelen, ucu yaprak gibi biten kuşak."""
    d = np.full(x.shape, 1e9)
    for fx, fy in ((0, 0), (1, 0), (0, 1), (1, 1)):
        px, py = (w - x if fx else x), (h - y if fy else y)
        arm = np.minimum(rect(px, py, 1, 1, size, thick, 2), rect(px, py, 1, 1, thick, size, 2))
        leaf = np.minimum(np.abs(px - size) * 0.8 + np.abs(py - thick * 0.5) - thick * 0.62, np.abs(py - size) * 0.8 + np.abs(px - thick * 0.5) - thick * 0.62)
        fill = np.maximum(px + py - thick * 2.1, -np.minimum(px, py) + 1)
        d = np.minimum(d, np.minimum(np.minimum(arm, leaf), fill))
    img = metal_plate(x, y, d, seed)
    for fx, fy in ((0, 0), (1, 0), (0, 1), (1, 1)):
        for a, b in ((thick * 0.62, thick * 0.62), (size * 0.72, thick * 0.55), (thick * 0.55, size * 0.72)):
            img = rivet(img, x, y, w - a if fx else a, h - b if fy else b, 2.6)
    return img

def stitch(img, x, y, w, h, inset, gap=9.0, color="b08a55"):
    """Kenar dikişi: çukur çizgi ve kısa iplikler."""
    d = rect(x, y, inset, inset, w - inset, h - inset, 5)
    along = np.where(np.abs(y - h / 2) / h > np.abs(x - w / 2) / w, x, y)
    img = img.copy(); img[..., :3] *= 1 - 0.45 * cover(np.abs(d) - 1.6, 1.2)[..., None]
    dash = cover(np.abs(d) - 1.0, 0.6) * step(0.25, 0.4, np.abs(((along / gap) % 1) - 0.5) * 2)
    return over(img, np.dstack([np.ones(x.shape + (3,)) * rgb(color) * (0.75 + 0.35 * step(0, 1, noise(int(w), int(h), 6, 4)))[..., None], dash]))

def panel():
    m, t = (48,) * 4, (224, 224); w = h = 320; x, y = grid(w, h)
    c, hg = tiled(lambda a, b, s: leather(a, b, s, even=0.55), w, h, m, t, 3)
    d = rect(x, y, 3, 3, w - 3, h - 3, 6)
    img = shade(hg + bump(d, 9, 6), c * (0.62 + 0.18 * step(0, -60, d))[..., None], cover(d), 0.05, wear=0.5)
    return over(shadow(stitch(img, x, y, w, h, 15), 2, 0, 0), corner(x, y, w, h, 40, 11)), m

def paper_sheet(seed=7, dark=1.0, burnt=0.75, w=320, h=320, mg=32):
    m, t = (mg,) * 4, (w - 2 * mg, h - 2 * mg); x, y = grid(w, h)
    c, hg = tiled(lambda a, b, s: paper(a, b, s, even=0.6), w, h, m, t, seed)
    # Yırtık kenar: oyuk tek yöne döşensin diye kenar gürültüsü de aynı aralıkla tekrarlar.
    n = noise(t[0], t[1], 13, seed + 5, 3); iy, ix = (np.arange(h) - mg) % t[1], (np.arange(w) - mg) % t[0]
    d = rect(x, y, 6, 6, w - 6, h - 6, 4) + (n[iy][:, ix] - 0.5) * 9
    edge = step(-20, 0, d)[..., None] * burnt
    c = c * (1 - edge) + c * rgb("6b4524") * edge
    return shadow(shade(hg * 0.7 + bump(d, 4, 1.6), c * dark, cover(d), 0, 0.7, wear=0.25), 3, 1, 3, 0.8), m

def boards():
    m, t = (44,) * 4, (160, 160); w = h = 248; x, y = grid(w, h)
    def planks(tw, th, s):
        c, hg = wood(th, tw, s); c, hg = c.transpose(1, 0, 2), hg.T
        gy = np.arange(th) % 40; gap = np.minimum(gy, 39 - gy)
        tone = np.array([0.95, 0.75, 0.88, 0.7])[(np.arange(th) // 40) % 4]
        return c * tone[:, None, None], hg + (np.clip(gap / 3.0, 0, 1) * 4)[:, None]
    c, hg = tiled(planks, w, h, m, t, 9)
    d = rect(x, y, 3, 3, w - 3, h - 3, 4)
    img = shade(hg + bump(d, 6, 3), c * 0.62, cover(d), 0.03, wear=0.5)
    band = np.maximum(d, -(d + 15)); img = over(img, metal_plate(x, y, band + 1, 21, 0.3))
    for k in np.arange(m[0] % 40 + 8, w - 10, 40):
        for a, b in ((k, 10), (k, h - 10), (10, k), (w - 10, k)): img = rivet(img, x, y, a, b, 2.4)
    return over(img, corner(x, y, w, h, 40, 23, 16)), m

BTN = {"normal": (0.80, 1.0, "9a7a4a"), "ust": (1.12, 1.25, "ffd36b"), "bas": (0.55, 0.9, "ffb04a"), "soluk": (0.45, 0.35, "5a5048")}
def button(state):
    """Deri kayış, iki ucunda demir toka. Üstüne gelince fener ışığı vurur, basınca çöker."""
    m, t = (22, 16, 22, 16), (56, 28); w, h = 100, 60; x, y = grid(w, h); bright, sat, thread = BTN[state]
    c, hg = tiled(lambda a, b, s: leather(a, b, s, ("241712", "4a2f22", "6b4630", "8d6241")), w, h, m, t, 31)
    d = rect(x, y, 3, 3, w - 3, h - 4, 7); press = state == "bas"
    img = shade(hg * 0.8 + bump(d, 7, -3.5 if press else 5), c, cover(d), 0.0 if press else 0.12, wear=0.6)
    if state == "ust":
        img[..., :3] += (step(0, h, y) * 0.16)[..., None] * rgb("ffb04a")
    img = stitch(img, x, y, w, h, 9.5, 8.0, thread)
    ends = np.minimum(rect(x, y, 1.5, 1.5, 9, h - 2.5, 3), rect(x, y, w - 9, 1.5, w - 1.5, h - 2.5, 3))
    notch = np.minimum(np.abs(x - 10) + np.abs(y - h / 2) - 7, np.abs(x - w + 10) + np.abs(y - h / 2) - 7)
    img = over(img, metal_plate(x, y, np.minimum(ends, notch), 37, 0.45))
    for cx in (5.2, w - 5.2):
        for cy in (7.5, h - 8.5): img = rivet(img, x, y, cx, cy, 2.0)
    img = grade(shadow(img, 2.5, 0, 2), bright, sat)
    img[..., 3] *= 0.85 if state == "soluk" else 1
    return img, m

def focus():
    """Kol odağı: köşelerden tutan fener ışıklı pirinç çengeller."""
    m = (20,) * 4; w = h = 64; x, y = grid(w, h)
    d = np.abs(rect(x, y, 5, 5, w - 5, h - 5, 5)) - 1.7
    near = np.minimum(np.minimum(x, w - x), 99) + np.minimum(y, h - y)
    c = np.ones((h, w, 3)) * rgb("e6ae4e"); full = shade(bump(d, 2, 2.4), c, cover(d), 0.7)
    full[..., 3] *= np.where(near < 34, 1, 0.45)
    glow = np.exp(-np.clip(np.abs(rect(x, y, 5, 5, w - 5, h - 5, 5)), 0, 9) / 2.6) * 0.75
    return over(np.dstack([np.ones((h, w, 3)) * rgb("ffb84a"), glow]), full), m

def row(state):
    """Defter satırı: soluk kâğıt şerit, altı mürekkep çizgi."""
    m, t = (18, 12, 18, 12), (92, 32); w, h = 128, 56; x, y = grid(w, h)
    c, hg = tiled(paper, w, h, m, t, 47); n = noise(t[0], t[1], 11, 49, 3)
    iy, ix = (np.arange(h) - m[1]) % t[1], (np.arange(w) - m[0]) % t[0]
    d = rect(x, y, 3, 3, w - 3, h - 4, 3) + (n[iy][:, ix] - 0.5) * 4
    c = c * (1 - 0.45 * step(-9, 0, d)[..., None])
    img = shade(hg * 0.5 + bump(d, 3, 1.5), c, cover(d), 0, 0.7, wear=0.2)
    b, s, tint = {"normal": (1.22, 0.92, (1, 1, 1)), "ust": (1.42, 1.1, (1, 0.97, 0.86)), "bas": (0.92, 1, (1, 0.9, 0.75)), "soluk": (0.92, 0.40, (0.97, 0.97, 1.02))}[state]
    return shadow(grade(img, b, s, tint), 2, 0, 2, 0.7), m

def slot(kind):
    """Eşya yuvası: deriye oyulmuş, kenarı dikişli çukur; hücre: çanta bölmesi (tek parça)."""
    m = (14,) * 4 if kind == "yuva" else (8,) * 4; w = h = 64; x, y = grid(w, h)
    c, hg = leather(w, h, 53, ("0c0a0d", "1b1416", "2b1f1d", "40302a"))
    if kind == "hucre":
        d = rect(x, y, 1.5, 1.5, w - 1.5, h - 1.5, 4)
        img = shade(hg * 0.8 - bump(d, 7, 5), c * 0.9, cover(d), 0, wear=0.2)
        lip = np.abs(d) - 0.9
        return over(img, np.dstack([np.ones((h, w, 3)) * rgb("5e4530"), cover(lip) * 0.6])), m
    d = rect(x, y, 2, 2, w - 2, h - 2, 5); inner = rect(x, y, 9, 9, w - 9, h - 9, 4)
    img = shade(hg - bump(inner, 8, 6), c, cover(d), 0, wear=0.25)
    return shadow(over(img, metal_plate(x, y, np.maximum(d, -inner), 57, 0.4, 2.6)), 2, 0, 1), m

RARITY = {"siradan": ("a59c8c", 0), "buyulu": ("5f86e8", 1), "nadir": ("e8c23c", 2), "set": ("4bbd62", 3), "benzersiz": ("d9862a", 4)}
def rarity(kind):
    """Nadirlik çerçevesi: yalnız renk değil biçim de ayırır (düz ip, perçin, çift perçin, düğüm, pençe)."""
    tint, rank = RARITY[kind]; m = (16,) * 4; w = h = 56; x, y = grid(w, h); base = rgb(tint)
    d = np.abs(rect(x, y, 3.5, 3.5, w - 3.5, h - 3.5, 4)) - (1.1 + 0.25 * rank)
    inside = rect(x, y, 3.5, 3.5, w - 3.5, h - 3.5, 4)
    wash = np.dstack([np.ones((h, w, 3)) * base * 0.8, cover(inside) * (0.10 + 0.32 * np.exp(np.clip(inside, -40, 0) / 6.0)) * (0.5 if rank == 0 else 1)])
    for fx in (0, 1):
        for fy in (0, 1):
            px, py = (w - x if fx else x), (h - y if fy else y)
            if rank == 1: e = np.abs(px - 6) + np.abs(py - 6) - 5
            elif rank == 2: e = np.minimum(np.abs(px - 6) + np.abs(py - 6) - 6, np.minimum(disc(px, py, 14, 4, 2.4), disc(px, py, 4, 14, 2.4)))
            elif rank == 3: e = np.minimum(np.abs(disc(px, py, 8, 8, 4.4)) - 1.5, disc(px, py, 4.5, 4.5, 3))
            elif rank == 4: e = np.minimum(np.minimum(seg(px, py, (4, 4), (19, 4), 0) - np.clip(4.2 - px * 0.2, 0.3, 9), seg(px, py, (4, 4), (4, 19), 0) - np.clip(4.2 - py * 0.2, 0.3, 9)), seg(px, py, (4, 4), (13, 13), 0) - np.clip(4.0 - px * 0.28, 0.2, 9))
            else: continue
            d = np.minimum(d, e)
    c = np.ones((h, w, 3)) * base * (0.75 + 0.4 * noise(w, h, 10, 61 + rank))[..., None]
    return over(wash, shadow(shade(bump(d, 2.2, 2.4), c, cover(d), 0.55, wear=0.5), 1.4, 0, 1)), m

def tip():
    m, t = (20,) * 4, (56, 56); w = h = 96; x, y = grid(w, h)
    c, hg = tiled(leather, w, h, m, t, 67); d = rect(x, y, 3, 3, w - 3, h - 3, 5)
    img = shade(hg * 0.7 + bump(d, 5, 3), c * rgb("8f8aa0") * 0.62, cover(d), 0.0, wear=0.3)
    rim = np.abs(d + 3) - 1.3
    img = over(img, shade(bump(rim, 1.5, 1.6), np.ones((h, w, 3)) * rgb("8a7350"), cover(rim), 0.4))
    img[..., 3] *= 0.98
    return shadow(img, 4, 0, 2), m

def seal(state="normal", w=96, tones=("2a0709", "5c1012", "8e1f1c", "b8402e")):
    """Mum mühür: taşan kenar, ortası basılmış. Simge üstüne oyuk çizilir."""
    x, y = grid(w, w); a = np.arctan2(y - w / 2, x - w / 2); r = w / 96
    wob = 2.6 * np.sin(3 * a + 1) + 1.9 * np.sin(5 * a + 2.2) + 1.2 * np.sin(8 * a)
    d = disc(x, y, w / 2, w / 2, 40 * r) - wob * r; press = disc(x, y, w / 2, w / 2, 29 * r)
    n = noise(w, w, 22, 71, 4)
    hgt = bump(d, 12 * r, 9 * r) - bump(press, 5 * r, 5.5 * r) + n * 2
    img = shade(hgt, ramp(n * 0.7 + 0.2, *tones), cover(d), 0.5, wear=0.35, ambient=0.42)
    ring = np.abs(disc(x, y, w / 2, w / 2, 25.5 * r)) - 0.8
    img[..., :3] *= 1 - 0.35 * cover(ring)[..., None]
    img = shadow(img, 3 * r, 1, 3)
    return grade(img, *{"normal": (1, 1), "ust": (1.28, 1.05), "bas": (0.7, 1), "soluk": (0.5, 0.25)}[state]), None

def ring(state="normal", w=168):
    """Dokunmatik büyük düğme: dövme demir halka, içi koyu deri."""
    x, y = grid(w, w); c, hg = leather(w, w, 73, ("120d10", "271a1a", "3d2a24", "573d2e"))
    d, inner = disc(x, y, w / 2, w / 2, w / 2 - 4), disc(x, y, w / 2, w / 2, w / 2 - 18)
    img = shade(hg * 0.8 - bump(inner, 16, 7 if state == "normal" else 14), c, cover(inner - 2), 0, wear=0.2)
    if state != "normal": img[..., :3] += (np.exp(np.clip(inner, -80, 0) / 14)[..., None] * rgb("ff9a3a") * 0.75)
    img = over(img, metal_plate(x, y, np.maximum(d, -inner), 75, 0.5, 4.5))
    for k in range(6): img = rivet(img, x, y, w / 2 + (w / 2 - 11) * np.cos(k * np.pi / 3 + 0.5), w / 2 + (w / 2 - 11) * np.sin(k * np.pi / 3 + 0.5), 3.2)
    return shadow(img, 4, 0, 3), None

def tab(state):
    """Köşe düğmesi: demir kenarlı küçük deri kare; üstüne simge gelir."""
    w = 72; x, y = grid(w, w); c, hg = leather(w, w, 79, ("1a1213", "33221d", "4b3226", "6a4a34"))
    d, inner = rect(x, y, 3, 3, w - 3, w - 3, 11), rect(x, y, 9, 9, w - 9, w - 9, 7)
    img = shade(hg * 0.8 - bump(inner, 7, 4), c, cover(d), 0, wear=0.3)
    if state == "ust": img[..., :3] += (np.exp(-np.hypot(x - w / 2, y - w / 2) / 20) * 0.5)[..., None] * rgb("ffb04a")
    img = over(img, metal_plate(x, y, np.maximum(d, -inner), 81, 0.45, 2.8))
    for cx in (7, w - 7):
        for cy in (7, w - 7): img = rivet(img, x, y, cx, cy, 2.4)
    return grade(shadow(img, 3, 0, 2), {"normal": 0.95, "ust": 1.2, "bas": 0.68, "soluk": 0.5}[state], 0.4 if state == "soluk" else 1), None

def bar(kind):
    """Can çubuğu: demir yatak ve içine akan kızıl. Boss ucunda dikenler taşır."""
    if kind == "dolgu":
        w, h = 128, 24; x, y = grid(w, h); n = noise(w, h, 26, 91, 4, (0.5, 1))
        return np.dstack([ramp(n, "4a0b10", "8d1a1c", "c23a2c") * (1.15 - 0.6 * np.abs(y / h - 0.35))[..., None], np.ones((h, w))]), (0, 0, 0, 0)
    m = (44, 13, 44, 13) if kind == "boss" else (16, 8, 16, 8); w, h = (152, 40) if kind == "boss" else (80, 32); x, y = grid(w, h)
    cy = h / 2; hh = 9 if kind == "boss" else 9
    out, inn = rect(x, y, m[0] - 12, cy - hh - 4, w - m[0] + 12, cy + hh + 4, 5), rect(x, y, m[0] - 6, cy - hh, w - m[0] + 6, cy + hh, 3)
    if kind == "boss":
        for s in (0, 1):
            px = w - x if s else x
            for k, (dy, L) in enumerate(((0, 1), (-7, 14), (7, 14))): out = np.minimum(out, seg(px, y, (36, cy + dy * 0.7), (4 + L, cy + dy * 1.8), 0) - np.clip((px - 2 - L) * 0.16, 0.2, 5))
            out = np.minimum(out, disc(px, y, 32, cy, 12))
    bed = np.dstack([np.ones((h, w, 3)) * rgb("0b090e"), cover(inn) * 0.92])
    return over(bed, metal_plate(x, y, np.maximum(out, -inn), 93, 0.5, 3)), m

def belt():
    """Alt kuşak: iksir ilmekleri ve yetenek yuvalarını taşıyan kurye kemeri."""
    m, t = (30, 20, 30, 20), (120, 40); w, h = 180, 80; x, y = grid(w, h)
    c, hg = tiled(leather, w, h, m, t, 97); d = rect(x, y, 3, 5, w - 3, h - 5, 6)
    img = shade(hg + bump(d, 9, 6), c * 0.85, cover(d), 0.06, wear=0.5)
    img = stitch(stitch(img, x, y, w, h, 12, 8), x, y, w, h, 12, 8)
    return shadow(img, 4, 0, 3), m

def road(lit):
    """Tecrübe yolu: taş döşeli yol; yürünen kısmı fener ışığıyla ısınır."""
    w, h = 192, 26; x, y = grid(w, h); e, who = cells(w, h, 62, 101)
    rng = np.random.default_rng(5); tone = rng.random(70)[who]
    d = np.abs(y - h / 2) - 10 + (noise(w, 1, 14, 103, 2) - 0.5) * 3
    col = ramp(tone * 0.7 + 0.15, *(("4a2a14", "7d4d22", "a8733a", "d6a45c") if lit else ("1b1a26", "2b2b3b", "40404f", "565564")))
    col = col * (0.3 + 0.7 * step(0.3, 1.8, e))[..., None]
    return shade(np.clip(e, 0, 3) * 1.1 + bump(d, 3, 2), col, cover(d), 0.1, wear=0.4), None

def tag(kind):
    """Koli etiketi (ad, sayı) ve tuş damgası."""
    m = (16, 10, 12, 10) if kind == "etiket" else (9,) * 4; w, h = (72, 36) if kind == "etiket" else (30, 30); x, y = grid(w, h)
    c, hg = paper(w, h, 107); d = rect(x, y, 2, 2, w - 2, h - 3, 4)
    if kind == "etiket":
        d = np.maximum(d, np.maximum(10 - x - y, 10 - x - (h - 1 - y)) * 0.7); d = np.maximum(d, -disc(x, y, 9, h / 2, 2.6))
    c = c * (1 - 0.5 * step(-6, 0, d)[..., None]); img = shade(hg * 0.4 + bump(d, 2.5, 1.4), c * (0.95 if kind == "etiket" else 0.85), cover(d), 0, 0.7)
    return shadow(img, 1.8, 0, 2, 0.8), m

def ribbon():
    """Bölge adı ve uyarı zemini: kuru fırçayla çekilmiş koyu mürekkep."""
    m = (90, 0, 90, 0); w, h = 256, 96; x, y = grid(w, h)
    n = noise(w, h, 60, 109, 5, (0.08, 1.6)); f = np.minimum(x, w - x)
    a = step(0, 80, f + (n - 0.5) * 90) * step(46, 30, np.abs(y - h / 2) + (n - 0.5) * 34)
    return np.dstack([np.ones((h, w, 3)) * rgb("0a0810"), a * 0.86]), m

def stamp(kind):
    """Teslim damgası: aşınmış mürekkep; rengi oyunda verilir (beyaz çizilir)."""
    w, h = (112, 112) if kind == "yuvarlak" else (150, 58); x, y = grid(w, h)
    if kind == "yuvarlak":
        r = np.hypot(x - w / 2, y - h / 2)
        d = np.minimum(np.abs(r - 50) - 2, np.abs(r - 36) - 1.1)
        for k in range(4): d = np.minimum(d, np.maximum(np.abs(y - h / 2 - 9 + k * 6 - 2 * np.sin(x / 6)) - 0.9, r - 33) if k in (0, 3) else d)
        a = np.arctan2(y - h / 2, x - w / 2)
        for k in range(12): d = np.minimum(d, np.hypot(x - w / 2 - 43 * np.cos(k * np.pi / 6), y - h / 2 - 43 * np.sin(k * np.pi / 6)) - (2.4 if k % 3 else 4))
        m = None
    else:
        o = rect(x, y, 4, 4, w - 4, h - 4, 6); d = np.minimum(np.abs(o + 2) - 2.2, np.abs(o + 8) - 0.9); m = (18, 18, 18, 18)
    worn = step(0.25, 0.5, noise(w, h, 9, 113, 4))
    return np.dstack([np.ones((h, w, 3)), cover(d, 0.9) * (0.25 + 0.75 * worn)]), m

def ink(k):
    """Haritada elle çekilmiş mürekkep çizgisi (32 px kenar)."""
    w, h = 40, 12; x, y = grid(w, h); n = noise(64, 1, 24, 120 + k, 3)[0]
    line = 6 + (np.interp(x[0], np.arange(64), n) - 0.5) * 5
    thick = 1.3 + np.interp(x[0], np.arange(64), noise(64, 1, 14, 130 + k, 2)[0]) * 1.1
    return np.dstack([np.ones((h, w, 3)), cover(np.abs(y - line) - thick, 0.7) * step(0, 5, x) * step(0, 5, w - x)]), None

def node(kind):
    """Yetenek durağı: aktif = yuvarlak demir pul, pasif = tırtıklı posta pulu, kilitli hâlleri soluk."""
    w = 104; x, y = grid(w, w); cx = w / 2
    if kind == "aktif":
        d, inner = disc(x, y, cx, cx, 48), disc(x, y, cx, cx, 38)
        img = metal_plate(x, y, np.maximum(d, -inner), 141, 0.6, 5, ("3b2a16", "76542a", "a87f42", "d9b56b"))
        for k in range(8): img = rivet(img, x, y, cx + 43 * np.cos(k * np.pi / 4), cx + 43 * np.sin(k * np.pi / 4), 2.8)
        return shadow(img, 3, 0, 3), None
    d = rect(x, y, 6, 6, w - 6, w - 6, 1)
    for k in range(9):
        p = 6 + k * (w - 12) / 8
        for a, b in ((p, 6), (p, w - 6), (6, p), (w - 6, p)): d = np.maximum(d, -disc(x, y, a, b, 3.7))
    inner = rect(x, y, 15, 15, w - 15, w - 15, 2); c, hg = paper(w, w, 143)
    img = shade(hg * 0.4 + bump(d, 2.5, 1.5), c, cover(np.maximum(d, -inner)), 0, 0.72)
    line = np.abs(rect(x, y, 13.5, 13.5, w - 13.5, w - 13.5, 1)) - 0.8
    img[..., :3] = img[..., :3] * (1 - 0.6 * cover(line)[..., None])
    return shadow(img, 3, 0, 3), None

def steps():
    """Yetenek yolunun ayak izi."""
    w, h = 30, 30; x, y = grid(w, h); d = 1e9
    for cx, cy in ((9, 9), (21, 20)): d = np.minimum(d, np.minimum(np.hypot((x - cx) * 1.0, (y - cy) * 1.7) - 5.2, np.hypot(x - cx + 6.5, (y - cy) * 1.2) - 2.6))
    return np.dstack([np.ones((h, w, 3)), cover(d, 1.0) * (0.6 + 0.4 * step(0.3, 0.6, noise(w, h, 8, 151)))]), None

def arrow():
    """Yön oku: tahta tabeladan koparılmış ok, ucu fener renginde."""
    w, h = 64, 44; x, y = grid(w, h); c, hg = wood(h, w, 153); c, hg = c.transpose(1, 0, 2), hg.T
    d = np.minimum(rect(x, y, 4, 13, 38, 31, 2), np.maximum(np.abs(y - 22) * 0.95 + (x - 60) * 0.72, 34 - x) * 0.8)
    img = shade(hg + bump(d, 5, 4), c * 1.5, cover(d), 0.1, wear=0.8)
    img[..., :3] += (step(30, 62, x) * 0.5)[..., None] * rgb("ffb04a")
    return shadow(img, 2.5, 0, 2), None

def scroll(kind):
    if kind == "yol":
        w, h = 16, 48; x, y = grid(w, h); d, hg, c = twine(x, y, [(8, -20), (8, 68)], 2.6, 6)
        return shadow(shade(hg, c * 0.7, cover(d)), 2, 1, 0), (0, 12, 0, 12)
    w, h = 18, 40; x, y = grid(w, h); d = rect(x, y, 2, 2, w - 2, h - 2, 5)
    return metal_plate(x, y, d, 161, 0.5, 4), (4, 12, 4, 12)

def slider(kind):
    if kind == "yol":
        w, h = 48, 18; x, y = grid(w, h); d, hg, c = twine(x, y, [(-20, 9), (68, 9)], 3.2, 6)
        return shadow(shade(hg, c * 0.75, cover(d)), 2, 0, 1), (4, 0, 4, 0)
    return fit(seal("ust" if kind == "ust" else "normal")[0], 40, 40), None

def spine():
    """Defterin sırtı: iki sayfanın arasındaki karanlık kıvrım."""
    w, h = 72, 32; x, y = grid(w, h); a = np.exp(-(np.abs(x - w / 2) / 13) ** 1.4)
    return np.dstack([np.ones((h, w, 3)) * rgb("1d100a"), a * 0.85]), (0, 0, 0, 0)

def string(kind):
    """Koli ipi: yatay döşenen ip ve fiyonk."""
    if kind == "ip":
        w, h = 60, 14; x, y = grid(w, h); d, hg, c = twine(x, y, [(-30, 7), (90, 7)], 3.4, 6)
        return shadow(shade(hg, c, cover(d), 0.05), 2, 0, 2), (0, 0, 0, 0)
    w, h = 96, 64; x, y = grid(w, h); t = np.linspace(0, 2 * np.pi, 26); img = np.zeros((h, w, 4))
    for s in (-1, 1):
        for pts in ([(48 + s * (3 + 17 * (1 - np.cos(a))), 24 - 13 * np.sin(a) - 5 * (1 - np.cos(a))) for a in t], [(48, 25), (48 + s * 9, 40), (48 + s * 20, 58)]):
            d, hg, c = twine(x, y, pts, 3.0, 6); img = over(img, shadow(shade(hg, c, cover(d), 0.05), 1.5, 0, 2))
    d, hg, c = twine(x, y, [(43, 21), (53, 29)], 5.0, 5); return over(img, shadow(shade(hg, c, cover(d), 0.05), 1.5, 0, 2)), None

def place(kind):
    """Rota haritasındaki el çizimi yerler (beyaz; mürekkep rengi oyunda verilir)."""
    w = 96; x, y = grid(w, w); L = lambda *pts, r=1.5: path(x, y, pts, r); d = np.full((w, w), 1e9)
    def add(*ds):
        nonlocal d
        for q in ds: d = np.minimum(d, q)
    house = lambda a, b, s: add(L((a - s, b), (a - s, b - s), (a, b - 1.8 * s), (a + s, b - s), (a + s, b), (a - s, b)), L((a - s * 1.25, b - s * .8), (a, b - 1.95 * s), (a + s * 1.25, b - s * .8), r=2.2), L((a - s * .2, b), (a - s * .2, b - s * .5), (a + s * .25, b - s * .5), (a + s * .25, b)))
    grave = lambda a, b, s: add(L((a - s, b), (a - s, b - 1.6 * s), (a - s * .6, b - 2.1 * s), (a + s * .6, b - 2.1 * s), (a + s, b - 1.6 * s), (a + s, b)), L((a, b - 1.7 * s), (a, b - .7 * s)), L((a - s * .45, b - 1.35 * s), (a + s * .45, b - 1.35 * s)))
    ground = lambda b: add(L((10, b), (30, b + 2), (58, b - 1), (86, b + 1), r=1.2), *[L((a, b + 6), (a + 9, b + 7), r=.8) for a in (18, 42, 66)])
    if kind == "koy": house(30, 70, 14); house(62, 74, 17); add(L((47, 74), (47, 34)), L((41, 34), (53, 34)), disc(x, y, 47, 28, 4)); ground(76)
    elif kind == "yol": add(*[L((a, 72), (a, 40), (a + 4, 34), (a + 8, 40), (a + 8, 72)) for a in (18, 70)], L((26, 42), (48, 30), (70, 42), r=2), *[L((a, 72), (a, 46 - 6 * np.sin((a - 26) / 44 * np.pi)), r=1.1) for a in range(32, 70, 7)]); ground(74)
    elif kind == "mezar": grave(28, 72, 10); grave(54, 66, 8); add(L((76, 72), (74, 50), (68, 36)), L((74, 52), (84, 38)), L((72, 44), (62, 34)), L((78, 46), (88, 44), r=1)); ground(74)
    elif kind == "zindan": add(L((20, 74), (20, 44), (30, 28), (48, 20), (66, 28), (76, 44), (76, 74), r=2), L((32, 74), (32, 48), (48, 34), (64, 48), (64, 74)), *[L((34 + k * 2, 72 - k * 7), (62 - k * 2, 72 - k * 7), r=1.1) for k in range(4)]); ground(76)
    elif kind == "arena": add(np.abs(np.hypot((x - 48), (y - 56) * 1.9) - 34) - 1.6, *[L((48 + 34 * np.cos(a), 56 + 18 * np.sin(a)), (48 + 34 * np.cos(a), 38 + 18 * np.sin(a)), r=2) for a in np.linspace(3.4, 6.0, 5)], np.abs(disc(x, y, 48, 52, 9)) - 1.4, disc(x, y, 45, 51, 2), disc(x, y, 51, 51, 2))
    else: add(L((36, 38), (38, 28), (48, 24), (58, 29), (58, 38), (48, 47), (48, 56), r=2.6), disc(x, y, 48, 67, 3.4), np.abs(disc(x, y, 48, 46, 36)) - 1.0)
    rough = noise(w, w, 7, 171, 3); return np.dstack([np.ones((w, w, 3)), cover(d + (rough - 0.5) * 1.6, 0.8) * (0.7 + 0.3 * step(0.3, 0.6, rough))]), None

def halo():
    """Yumuşak fener ışığı: seçilen ya da hazır olan şeyin arkasına."""
    w = 96; x, y = grid(w, w); r = np.hypot(x - w / 2, y - w / 2) / (w / 2)
    return np.dstack([np.ones((w, w, 3)), np.clip(1 - r, 0, 1) ** 1.3]), None

def white():
    return np.ones((8, 8, 4)), None

PARTS = {"beyaz": white, "isik": halo, "panel": panel, "kagit": paper_sheet, "tahta": boards, "odak": focus, "ipucu": tip, "kemer": belt, "serit": ribbon, "ok": arrow, "adim": steps, "sirt": spine,
    "ip": lambda: string("ip"), "fiyonk": lambda: string("fiyonk"), "yol_koyu": lambda: road(False), "yol_isik": lambda: road(True), "etiket": lambda: tag("etiket"), "tus": lambda: tag("tus"),
    "damga": lambda: stamp("yuvarlak"), "damga_kare": lambda: stamp("kare"), "kaydir_yol": lambda: scroll("yol"), "kaydir_tut": lambda: scroll("tut"), "surgu_yol": lambda: slider("yol"), "surgu_tut": lambda: slider("tut"), "surgu_ust": lambda: slider("ust"),
    "cubuk": lambda: bar("ince"), "cubuk_boss": lambda: bar("boss"), "cubuk_dolgu": lambda: bar("dolgu"), "yuva": lambda: slot("yuva"), "hucre": lambda: slot("hucre"), "halka": ring, "halka_bas": lambda: ring("bas"), "durak_aktif": lambda: node("aktif"), "durak_pasif": lambda: node("pasif")}
for s in BTN:
    PARTS["dugme_" + s] = lambda s=s: button(s); PARTS["satir_" + s] = lambda s=s: row(s); PARTS["muhur_" + s] = lambda s=s: seal(s); PARTS["kose_" + s] = lambda s=s: tab(s)
for r in RARITY: PARTS["nad_" + r] = lambda r=r: rarity(r)
for k in ("koy", "yol", "mezar", "zindan", "arena", "bilinmez"): PARTS["yer_" + k] = lambda k=k: place(k)
for k in range(4): PARTS["murekkep_%d" % k] = lambda k=k: ink(k)

if __name__ == "__main__":
    # Önizleme: bütün parçalar tek resimde.
    import sys
    from PIL import Image
    sheet = Image.new("RGBA", (1500, 1100), (52, 48, 66, 255)); x = y = 8; tall = 0
    for name, make_ in PARTS.items():
        im = to_image(make_()[0])
        if x + im.width > 1490: x, y, tall = 8, y + tall + 8, 0
        sheet.alpha_composite(im, (x, y)); x += im.width + 8; tall = max(tall, im.height)
    sheet.save(sys.argv[1])
