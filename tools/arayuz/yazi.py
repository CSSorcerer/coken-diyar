"""Oyunun adı: taşa oyulmuş, sağa doğru çöken harfler. İki dilde ayrı resim (assets/arayuz/baslik_en.webp, baslik_tr.webp).
python3 tools/arayuz/yazi.py"""
import pathlib
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from boya import *

ROOT = pathlib.Path(__file__).resolve().parents[2]; FONT = str(ROOT / "assets/arayuz/GrenzeGotisch.ttf")

def letters(lines, w, h):
    im = Image.new("L", (w * 2, h * 2)); d = ImageDraw.Draw(im)
    for text, size, x, y, plain in lines:
        f = ImageFont.truetype(FONT, size * 2); f.set_variation_by_axes([720]); d.text((x * 2, y * 2), text, font=f, fill=255, features=["ss01"] if plain else None) # plain: okunaklı büyük harf
    return np.asarray(im.resize((w, h), Image.LANCZOS)).astype(float) / 255

def title(lines, w, h, seed):
    mask = letters(lines, w, h); x, y = grid(w, h); rng = np.random.default_rng(seed)
    count = w * h // 520; edge, who = cells(w, h, count, seed + 1, False)
    cx = np.bincount(who.ravel(), x.ravel(), count) / np.bincount(who.ravel(), minlength=count).clip(1); cy = np.bincount(who.ravel(), y.ravel(), count) / np.bincount(who.ravel(), minlength=count).clip(1)
    # Parça ne kadar sağda ve altta ise o kadar düşmüş.
    fall = np.clip((cx / w - 0.60) / 0.40, 0, 1) ** 1.6 * (0.35 + 0.65 * np.clip(cy / h, 0, 1)) * rng.random(count) ** 0.8
    fall[rng.random(count) > 0.35 + 0.6 * (cx / w)] *= 0.12
    out_m, out_e, tone = np.zeros((h, w)), np.zeros((h, w)), np.zeros((h, w))
    for k in np.argsort(-fall):
        px, py = who == k, None
        if (mask * px).max() < 0.2: continue
        a = (rng.random() - 0.5) * 1.6 * fall[k]; dy, dx = fall[k] * 74 + 0.0, (rng.random() - 0.4) * 34 * fall[k]
        if fall[k] < 0.03: a = dx = dy = 0
        x0, x1, y0, y1 = int(max(cx[k] + dx - 40, 0)), int(min(cx[k] + dx + 40, w)), int(max(cy[k] + dy - 40, 0)), int(min(cy[k] + dy + 40, h))
        if x1 <= x0 or y1 <= y0: continue
        gx, gy = x[y0:y1, x0:x1] - cx[k] - dx, y[y0:y1, x0:x1] - cy[k] - dy
        sx, sy = (np.cos(a) * gx + np.sin(a) * gy + cx[k]).astype(int).clip(0, w - 1), (-np.sin(a) * gx + np.cos(a) * gy + cy[k]).astype(int).clip(0, h - 1)
        m = mask[sy, sx] * px[sy, sx]; view = (slice(y0, y1), slice(x0, x1)); new = m > out_m[view]
        out_m[view] = np.where(new, m, out_m[view]); out_e[view] = np.where(new, edge[sy, sx], out_e[view]); tone[view] = np.where(new, rng.random(), tone[view])
    crack = np.where(x / w > 0.30, step(0.0, 1.6 + 2.0 * x / w, out_e), 1 - 0.55 * (1 - step(0, 1.2, out_e)) * step(0.45, 0.6, noise(w, h, 90, seed + 7)))
    body = blur(np.pad(out_m, 20), 1.0)[20:-20, 20:-20]; deep = blur(np.pad(out_m, 20), 4.5)[20:-20, 20:-20]
    n, fine = noise(w, h, 60, seed + 3, 5), noise(w, h, 6, seed + 4, 3)
    hgt = body * 4 + deep * 9 + fine * 1.6 + n * 2 - (1 - crack) * 4
    col = ramp(np.clip(n * 0.6 + fine * 0.25 + tone * 0.2, 0, 1), "3a3350", "7d7488", "c4b49c", "f2ddb0")
    warm = np.clip(1.1 - x / w * 0.75, 0.3, 1)[..., None]
    col = col * (warm * np.array([1.12, 0.94, 0.70]) + (1 - warm) * np.array([0.62, 0.68, 1.0]))
    img = shade(hgt, col * (0.35 + 0.65 * crack)[..., None], out_m, 0.35, 1.0, wear=0.8, seed=seed, ambient=0.38)
    moss = step(0.62, 0.75, noise(w, h, 30, seed + 9)) * step(0.35, 0.9, y / h); img[..., :3] = img[..., :3] * (1 - 0.6 * moss[..., None]) + rgb("2f6b52") * 0.6 * moss[..., None] * (0.5 + fine[..., None])
    dust = rng.random((h, w)) > 0.9985; dust = blur(dust.astype(float), 0.8) * 5 * step(0.5, 1, x / w) * step(0.3, 1, y / h)
    under = np.dstack([np.ones((h, w, 3)) * rgb("8d8494"), np.clip(dust, 0, 0.8)])
    halo = np.dstack([np.ones((h, w, 3)) * rgb("050409"), np.clip(blur(np.pad(out_m, 40), 9)[40:-40, 40:-40] * 1.5, 0, 0.85)])
    return over(halo, over(under, shadow(img, 3, 1, 4, 0.9)))

if __name__ == "__main__":
    for lang, lines in (("en", [("Crumbling", 178, 24, -22, False), ("Realm", 178, 214, 122, False)]), ("tr", [("Çöken", 186, 40, -30, False), ("Diyar", 186, 236, 116, True)])):
        to_image(title(lines, 760, 356, 11)).save(ROOT / f"assets/arayuz/baslik_{lang}.webp", quality=82, method=6)
        print("BASLIK", lang, (ROOT / f"assets/arayuz/baslik_{lang}.webp").stat().st_size // 1024, "KB")
