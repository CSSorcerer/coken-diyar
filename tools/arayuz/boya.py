"""Arayüz parçalarını kodla boyayan yardımcılar (numpy + PIL). Yükseklik haritası + renk -> ışıklı, elle boyanmış parça.
Her şey tohumludur: aynı betik aynı resmi verir. Bulanıklık kenardan sarar, bu yüzden döşenen parça dikişsizdir."""
import numpy as np
from PIL import Image

LIGHT = np.array([-0.45, -0.65, 0.62]); LIGHT /= np.linalg.norm(LIGHT) # Sol üstten: dünyadaki fenerin yönü.

def rgb(h):
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)]) / 255.0

def grid(w, h):
    return np.meshgrid(np.arange(w) + 0.5, np.arange(h) + 0.5)

def blur(a, r):
    if r <= 0: return a
    if a.ndim == 3: return np.stack([blur(a[..., k], r) for k in range(a.shape[2])], -1)
    fy, fx = np.fft.fftfreq(a.shape[0])[:, None], np.fft.rfftfreq(a.shape[1])[None]
    return np.fft.irfft2(np.fft.rfft2(a) * np.exp(-2 * (np.pi * r) ** 2 * (fx ** 2 + fy ** 2)), a.shape)

def step(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)

def noise(w, h, scale, seed, octaves=4, stretch=(1, 1), rough=0.55):
    """Dikişsiz leke; 0-1 arası, ortası 0.5. scale: en büyük leke (px)."""
    rng = np.random.default_rng(seed)
    out, amp = np.zeros((h, w)), 1.0
    fy, fx = np.fft.fftfreq(h)[:, None], np.fft.rfftfreq(w)[None]
    for _ in range(octaves):
        spec = np.fft.rfft2(rng.standard_normal((h, w))) * np.exp(-2 * (np.pi * scale * 0.35) ** 2 * ((fx * stretch[0]) ** 2 + (fy * stretch[1]) ** 2))
        n = np.fft.irfft2(spec, (h, w)); out += amp * n / (n.std() + 1e-9)
        amp *= rough; scale *= 0.5
    return np.clip(0.5 + out / out.std() * 0.2, 0, 1)

def cells(w, h, count, seed, wrap=True):
    """Voronoi: (kenara uzaklık, hücre numarası). Çatlak ve kırık için."""
    rng = np.random.default_rng(seed); x, y = grid(w, h)
    best, second, who = np.full((h, w), 1e9), np.full((h, w), 1e9), np.zeros((h, w), int)
    for k, (px, py) in enumerate(rng.random((count, 2)) * (w, h)):
        dx, dy = np.abs(x - px), np.abs(y - py)
        if wrap: dx, dy = np.minimum(dx, w - dx), np.minimum(dy, h - dy)
        d = np.hypot(dx, dy); near = d < best
        second = np.where(near, best, np.minimum(second, d)); who[near] = k; best = np.minimum(best, d)
    return second - best, who

def ramp(t, *stops):
    """Üç-dört tonlu boya: stops = onaltılık renkler, koyudan açığa."""
    cols = np.array([rgb(s) for s in stops]); xs = np.linspace(0, 1, len(cols))
    return np.stack([np.interp(t, xs, cols[:, k]) for k in range(3)], -1)

# ---------- Biçimler: içi eksi, dışı artı uzaklık (px)
def rect(x, y, x0, y0, x1, y1, r=0):
    qx, qy = np.abs(x - (x0 + x1) / 2) - (x1 - x0) / 2 + r, np.abs(y - (y0 + y1) / 2) - (y1 - y0) / 2 + r
    return np.hypot(np.maximum(qx, 0), np.maximum(qy, 0)) + np.minimum(np.maximum(qx, qy), 0) - r

def disc(x, y, cx, cy, r):
    return np.hypot(x - cx, y - cy) - r

def seg(x, y, a, b, r=0.0):
    ax, ay, bx, by = *a, *b
    t = np.clip(((x - ax) * (bx - ax) + (y - ay) * (by - ay)) / ((bx - ax) ** 2 + (by - ay) ** 2 + 1e-9), 0, 1)
    return np.hypot(x - ax - t * (bx - ax), y - ay - t * (by - ay)) - r

def path(x, y, pts, r=0.0):
    out = np.full(x.shape, 1e9)
    for a, b in zip(pts, pts[1:]): out = np.minimum(out, seg(x, y, a, b))
    return out - r

def cover(d, soft=0.8):
    return np.clip(0.5 - d / (2 * soft), 0, 1)

def bump(d, width, height=1.0, round_=True):
    """Kenarı pahlı yükselti: d<0 iç."""
    t = np.clip(-d / width, 0, 1)
    return height * (np.sqrt(1 - (1 - t) ** 2) if round_ else t)

# ---------- Işık
def shade(height, color, alpha, gloss=0.0, relief=1.0, wear=0.35, seed=1, ambient=0.5):
    """Yükseklikten ışık: yön ışığı + çukur karanlığı + kırık kenar parıltısı. Fırça izli dursun."""
    h, w = height.shape
    gy, gx = np.gradient(np.pad(height, 1, "edge"))
    gx, gy = gx[1:-1, 1:-1] * relief, gy[1:-1, 1:-1] * relief
    n = np.stack([-gx, -gy, np.ones_like(gx)], -1); n /= np.linalg.norm(n, axis=-1, keepdims=True)
    dif = np.clip(n @ LIGHT, 0, 1)
    pad = lambda r: blur(np.pad(height, 24, "edge"), r)[24:-24, 24:-24]
    curve = height - pad(2.0); hollow = np.clip((pad(5.0) - height) * 0.22, 0, 0.75)
    brush = noise(w, h, 9, seed + 90, 3, (0.5, 1.6))
    lit = ambient + (1 - ambient) * dif / LIGHT[2] * (0.9 + 0.2 * brush)
    out = color * lit[..., None] * (1 - hollow[..., None] * np.array([1.0, 0.95, 0.8]))
    edge = np.clip(curve * 0.9, 0, 1) * step(0.35, 0.65, brush) * wear
    out = out + edge[..., None] * (color * 0.9 + 0.12)
    if gloss:
        half = LIGHT + np.array([0, 0, 1.0]); half /= np.linalg.norm(half)
        out = out + gloss * (np.clip(n @ half, 0, 1) ** 26)[..., None] * np.array([1.0, 0.93, 0.82])
    return np.dstack([np.clip(out, 0, 1), np.clip(alpha, 0, 1)])

def over(base, top):
    a, b = top[..., 3:], base[..., 3:]
    al = a + b * (1 - a)
    return np.dstack([(top[..., :3] * a + base[..., :3] * b * (1 - a)) / np.maximum(al, 1e-6), al])

def shadow(img, r=3.0, dx=1, dy=2, power=0.7):
    a = np.roll(img[..., 3], (dy, dx), (0, 1)); a = np.clip(blur(np.pad(a, 16), r)[16:-16, 16:-16] * power * 1.3, 0, 1)
    return over(np.dstack([np.zeros(img.shape[:2] + (3,)) + rgb("07060c"), a]), img)

def grade(img, bright=1.0, sat=1.0, tint=(1, 1, 1)):
    c = img[..., :3]; g = c.mean(-1, keepdims=True)
    return np.dstack([np.clip((g + (c - g) * sat) * bright * np.array(tint), 0, 1), img[..., 3]])

def to_image(a):
    return Image.fromarray((np.clip(a, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA")

def from_image(im):
    return np.asarray(im.convert("RGBA")).astype(float) / 255

def fit(a, w, h):
    im = to_image(a); p = im.convert("RGBa").resize((w, h), Image.LANCZOS).convert("RGBA")
    return from_image(p)

# ---------- Malzemeler: (renk, yükseklik) döner
def leather(w, h, seed=3, tones=("17100f", "35231d", "54382a", "745038"), even=0.0):
    grain, _ = cells(w, h, w * h // 34, seed)
    big = 0.5 + (noise(w, h, 70, seed + 1, 4) - 0.5) * (1 - even)
    col = ramp(np.clip(big * 0.8 + 0.1 + (np.clip(grain, 0, 3) - 1.5) * 0.05, 0, 1), *tones)
    scratch = step(0.72, 0.8, noise(w, h, 26, seed + 2, 2, (0.12, 2.2)))
    return col * (1 + 0.25 * scratch[..., None]), np.clip(grain, 0, 2.4) * 0.28 + big * 1.5

def iron(w, h, seed=5, tones=("14141c", "2c2d3a", "4a4c5a", "74757e")):
    big, fine = noise(w, h, 40, seed, 4), noise(w, h, 7, seed + 1, 3)
    col = ramp(np.clip(big * 0.7 + fine * 0.3, 0, 1), *tones)
    rust = step(0.60, 0.72, noise(w, h, 24, seed + 2, 4))[..., None] * 0.65
    return col * (1 - rust) + ramp(fine, "2a140c", "6b3516", "8d5426") * rust, fine * 0.9 + big

def paper(w, h, seed=7, tones=("7a5f40", "a98a5f", "c9ad7d", "dcc598"), even=0.0):
    """even: büyük lekeyi yumuşatır (döşenince tekrar göze batmasın)."""
    big, fine = noise(w, h, 90, seed, 5), noise(w, h, 4, seed + 1, 2, (0.35, 1.5))
    big = 0.5 + (big - 0.5) * (1 - even) + even * 0.1
    col = ramp(np.clip(big * 0.75 + fine * 0.2 + 0.05, 0, 1), *tones)
    fibre = step(0.74, 0.86, noise(w, h, 12, seed + 3, 2, (0.2, 2.5)))[..., None]
    return col * (1 - 0.12 * fibre), fine * 0.35 + big * 0.8

def wood(w, h, seed=9, tones=("160f0d", "33231a", "513826", "73522f")):
    g = noise(w, h, 40, seed, 5, (0.12, 1.5)); f = noise(w, h, 7, seed + 1, 3, (0.12, 1.6))
    return ramp(np.clip(g * 0.65 + f * 0.35, 0, 1), *tones), g * 1.6 + f * 1.2

def twine(x, y, pts, r=2.4, turn=5.0):
    """Koli ipi: iki bükümlü ip. (uzaklık, yükseklik, renk) döner."""
    d = path(x, y, pts); s = np.zeros_like(x); total, best = 0.0, np.full(x.shape, 1e9)
    for a, b in zip(pts, pts[1:]):
        L = np.hypot(b[0] - a[0], b[1] - a[1]); e = seg(x, y, a, b)
        t = np.clip(((x - a[0]) * (b[0] - a[0]) + (y - a[1]) * (b[1] - a[1])) / (L * L + 1e-9), 0, 1) * L
        side = ((x - a[0]) * (b[1] - a[1]) - (y - a[1]) * (b[0] - a[0])) / (L + 1e-9)
        s = np.where(e < best, total + t + side * 1.1, s); best = np.minimum(best, e); total += L
    ply = 0.5 + 0.5 * np.cos(s / turn * 2 * np.pi)
    hgt = np.sqrt(np.clip(1 - (d / r) ** 2, 0, 1)) * r * (0.75 + 0.45 * ply)
    return d - r, hgt, ramp(ply, "5a4024", "a47c49", "d3ad73")
