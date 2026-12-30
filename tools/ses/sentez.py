"""Ses sentezinin araçları (GDD 09): çarpma kipleri, taneler, kumaş, ateş, rüzgâr, gırtlak, yankı.
Her şey hesapla üretilir; hazır kayıt yoktur. Yalnız numpy gerekir, OGG'yi ffmpeg yazar."""
import pathlib, subprocess
import numpy as np

SR = 32000
TAU = 2 * np.pi
_rng = [np.random.default_rng(1)]
R = lambda: _rng[0]


def seed(n):
    _rng[0] = np.random.default_rng(n)


def u(a, b):
    return float(R().uniform(a, b))


def T(sec):
    return np.arange(max(int(sec * SR), 8)) / SR


def white(sec):
    return R().normal(size=len(T(sec)))


# --- Süzgeçler ---
def shape(x, gain):
    """Frekans kazancı uygular; sonuç daireseldir, döngülerde dikiş olmaz."""
    f = np.fft.rfftfreq(len(x), 1 / SR)
    return np.fft.irfft(np.fft.rfft(x) * gain(np.maximum(f, 1.0)), len(x))


def bp(f, lo, hi, s=2.0):
    return 1 / np.sqrt((1 + (lo / f) ** (2 * s)) * (1 + (f / hi) ** (2 * s)))


def band(x, lo, hi, s=2.0):
    pad = np.concatenate([x, np.zeros(1024)])
    return shape(pad, lambda f: bp(f, lo, hi, s))[:len(x)]


def tv(x, gain, win=1024, loop=False):
    """Zamanla değişen süzgeç: gain(t[:,1], f[1,:])."""
    hop = win // 4
    w = np.hanning(win + 1)[:-1]
    n = len(x)
    pad = np.concatenate([x[-win:], x, x[:win]]) if loop else np.concatenate([np.zeros(win), x, np.zeros(win)])
    starts = np.arange(0, len(pad) - win, hop)
    frames = np.fft.rfft(pad[starts[:, None] + np.arange(win)] * w, axis=1)
    t = ((starts + win / 2 - win) / SR)[:, None]
    f = np.maximum(np.fft.rfftfreq(win, 1 / SR), 1.0)[None, :]
    frames = np.fft.irfft(frames * gain(t, f), win, axis=1) * w
    out = np.zeros(len(pad))
    for k, a in enumerate(starts):
        out[a:a + win] += frames[k]
    return out[win:win + n] / 1.5


def slow(sec, rate, lo=0.0, hi=1.0, loop=False):
    """Yavaş, düzensiz salınım (lo..hi). `loop`: başı sonuna uyar."""
    n = len(T(sec))
    k = max(int(sec * rate) + (0 if loop else 3), 3)
    p = R().uniform(0, 1, k)
    p = np.append(p, p[0]) if loop else np.append(p, p[-1])
    s = np.linspace(0, k, n, endpoint=False) if loop else np.linspace(0, sec * rate, n)
    i = np.minimum(s.astype(int), k - 1)
    m = (1 - np.cos((s - i) * np.pi)) / 2
    return lo + (hi - lo) * (p[i] * (1 - m) + p[i + 1] * m)


def env(sec, *pts, bend=1.0):
    """Zarf: (an 0..1, değer) noktaları arası; `bend` > 1 sönüşü dikleştirir."""
    t = T(sec) / sec
    return np.interp(t, [p[0] for p in pts], [p[1] for p in pts]) ** bend


def decay(sec, tau, attack=0.001):
    t = T(sec)
    return np.exp(-t / tau) * np.minimum(t / attack, 1)


def mix(sec, *parts):
    """(an sn, dalga, kazanç) parçalarını üst üste koyar."""
    out = np.zeros(len(T(sec)))
    for at, wave, gain in parts:
        a = max(int(at * SR), 0)
        n = min(len(wave), len(out) - a)
        if n > 0:
            out[a:a + n] += wave[:n] * gain
    return out


def drive(x, k):
    return np.tanh(x * k) / np.tanh(k)


def peak(x, to=1.0):
    return x * to / max(np.abs(x).max(), 1e-9)


def speed(x, r):
    return np.interp(np.arange(0, len(x) - 1, r), np.arange(len(x)), x)


# --- Çarpma: kipler + değme anı + yer ---
# taban Hz, kip oranları aralığı, kip sayısı, sönüm (sn), sönümün tizde kısalması, sertlik (değme sesi Hz)
MATS = {
    "tas": (640, 9.0, 18, 0.020, 0.55, 5200),
    "tugla": (420, 8.0, 16, 0.016, 0.6, 3400),
    "tahta": (210, 11.0, 12, 0.045, 0.75, 2300),
    "kemik": (760, 6.0, 9, 0.034, 0.5, 4600),
    "demir": (380, 13.0, 16, 0.42, 0.45, 8200),
    "sikke": (3300, 3.6, 9, 0.16, 0.35, 11000),
    "cam": (2300, 5.0, 14, 0.10, 0.5, 11000),
    "comlek": (900, 7.0, 13, 0.030, 0.55, 6000),
    "toprak": (110, 5.0, 8, 0.022, 0.9, 900),
    "deri": (160, 6.0, 8, 0.015, 0.8, 1500),
}


def modes(sec, freqs, amps, taus, contact=0.0):
    t = T(sec)[None, :]
    freqs, amps, taus = (np.asarray(v, float)[:, None] for v in (freqs, amps, taus))
    ok = freqs[:, 0] < SR * 0.47
    amps = amps / (1 + (freqs * contact) ** 2)
    phase = R().uniform(0, 0.6, freqs.shape)
    out = (amps * np.exp(-t / taus) * np.sin(TAU * freqs * t + phase))[ok].sum(0)
    return out * np.minimum(T(sec) / 0.0006, 1)


def hit(mat, size=1.0, hard=1.0, sec=None, ring=1.0):
    """Bir cismin sesi. size: büyüdükçe kalın ve uzun; hard: değme sesi; ring: çınlama."""
    base, span, count, tau, slope, click = MATS[mat]
    base = base / size
    ratios = np.sort(np.exp(R().uniform(0, np.log(span), count)))
    ratios[0] = 1.0
    freqs = base * ratios * R().uniform(0.97, 1.03, count)
    amps = R().uniform(0.35, 1.0, count) / ratios ** (0.55 / max(hard, 0.3))
    taus = tau * size ** 0.6 * ring * ratios ** -slope * R().uniform(0.7, 1.3, count)
    sec = sec or min(float(taus.max()) * 6 + 0.02, 3.0)
    body = modes(sec, freqs, amps / np.sqrt(count), taus, 0.00006 / hard)
    c = band(white(0.012 + 0.006 * size), click * 0.35, click, 1.5) * decay(0.012 + 0.006 * size, 0.0022 * size ** 0.5, 0.0002)
    return mix(sec, (0, body, 1.0), (0, c, 0.55 * hard))


def thud(f0, f1, tau, sec=None, k=2.2, dirt=0.25):
    """Yere çöken ağırlık. Tek dalga davul gibi "bum" eder; bu yüzden perdesi düşen üç uyumsuz kip
    ve toprağın boğuk gürültüsü birlikte sıkışır. Doyma, telefonda da duyulan üst sesleri verir."""
    sec = sec or tau * 6
    t = T(sec)
    x = np.zeros(len(t))
    for r, g, d in ((1.0, 0.8, 1.0), (u(1.42, 1.62), 0.55, 0.7), (u(2.1, 2.5), 0.4, 0.45)):
        f = (f1 + (f0 - f1) * np.exp(-t / (tau * 0.35))) * r * (1 + 0.10 * slow(sec, 1 / max(tau, 0.02), -1, 1))
        x += g * np.sin(TAU * np.cumsum(f) / SR + u(0, 0.7)) * np.exp(-t / (tau * d))
    mud = band(white(sec), f1 * 0.7, f0 * 3.2, 1.3) * decay(sec, tau * 0.8, 0.002) * 3.0
    x = drive((x + mud) * np.minimum(t / 0.0015, 1), k * 0.7)
    return x + dirt * band(white(sec), 200, 1400, 1.2) * decay(sec, tau * 0.5, 0.002)


def grains(sec, count, when, mat, size=(0.25, 0.8), power=1.6, ring=1.0, hard=1.0):
    """Tane yağmuru. when: 0..1 dizisi üreten işlev; küçük tane çok, iri tane az."""
    bank = [hit(mat, u(*size), hard * u(0.6, 1.2), ring=ring) for _ in range(min(count, 14))]
    out = np.zeros(len(T(sec)) + SR // 2)
    for at in np.clip(when(count), 0, 0.999):
        g = R().random() ** power + 0.04
        w = speed(bank[R().integers(len(bank))], u(0.8, 1.3)) * g
        a = int(at * len(T(sec)))
        n = min(len(w), len(out) - a)
        out[a:a + n] += w[:n]
    return out


burstlike = lambda c=0.25: (lambda n: R().exponential(c, n))
even = lambda n: R().uniform(0, 1, n)


def bounce(sec, mat, size, first=0.16, keep=0.68, power=0.62, hard=1.0):
    """Seken cisim: aralıklar ve güç giderek azalır."""
    parts, at, gap, g = [], 0.0, first * u(0.85, 1.15), 1.0
    while at < sec - 0.02 and g > 0.02:
        parts.append((at, hit(mat, size * u(0.9, 1.1), hard * (0.5 + 0.5 * g)), g))
        at += gap
        gap *= keep * u(0.9, 1.08)
        g *= power * u(0.85, 1.1)
    return mix(sec, *parts)


def cracks(sec, count, lo, hi, when=None, alpha=1.3):
    """Çatırtı: güçleri kuvvet yasasına uyan ani kopmalar."""
    out = np.zeros(len(T(sec)))
    for at in np.clip((when or even)(count), 0, 0.98):
        g = min(R().pareto(alpha) * 0.12 + 0.03, 1.0)
        n = u(0.002, 0.010)
        w = band(white(n), lo, hi, 1.5) * decay(n, n / 3, 0.0002)
        a = int(at * len(out))
        k = min(len(w), len(out) - a)
        out[a:a + k] += w[:k] * g
    return out


def scrape(sec, lo, hi, grit=60.0, wave=None):
    """Sürtünme: pürüzlere takılan gürültü."""
    rough = np.abs(band(white(sec), 4, grit, 1.0))
    rough = rough / rough.max()
    x = band(white(sec), lo, hi, 1.6) * (0.15 + rough)
    return x * (wave if wave is not None else env(sec, (0, 0), (0.25, 1), (0.7, 0.7), (1, 0)))


def cloth(sec, bright=1.0, flaps=3.0):
    """Kumaş: iki boğumlu hışırtı ve dalgalanma."""
    e = env(sec, (0, 0), (0.18, 1), (0.45, 0.45), (0.65, 0.75), (1, 0), bend=1.4)
    x = band(white(sec), 500, 2600 * bright, 1.2) * slow(sec, 28, 0.1, 1.0)
    low = band(white(sec), 90, 420, 1.5) * np.abs(np.sin(TAU * flaps * T(sec) / sec * 0.5)) ** 3
    return (x + 1.3 * low) * e


def whoosh(sec, f0, f1, width=0.5, when=0.45):
    """Hızla geçen cisim: tepe frekansı yükselip iner, hava yırtılır."""
    def g(t, f):
        p = np.clip(t / sec, 0, 1)
        c = f0 + (f1 - f0) * np.exp(-((p - when) / 0.22) ** 2)
        return np.exp(-(np.log(f / c) / width) ** 2) + 0.12 * np.exp(-(np.log(f / (c * 2.6)) / 0.4) ** 2)
    return tv(white(sec), g, 512) * env(sec, (0, 0), (when, 1), (1, 0), bend=1.8)


def creak(sec, f0, f1, mat="demir", rate=(38, 70)):
    """Gıcırtı: tak-bırak sürtünme; darbeler cismi çınlatır, hızı düzensizdir."""
    t = T(sec)
    r = rate[0] + (rate[1] - rate[0]) * slow(sec, 7)
    ph = np.cumsum(r) / SR
    pulse = np.zeros(len(t))
    idx = np.nonzero(np.diff(np.floor(ph)))[0]
    pulse[idx] = R().uniform(0.4, 1.0, len(idx))
    pitch = f0 + (f1 - f0) * slow(sec, 4)
    res = {"demir": [(1, 0.05), (2.71, 0.07), (4.3, 0.06), (6.8, 0.05)], "tahta": [(1, 0.10), (1.9, 0.14), (3.3, 0.18), (5.2, 0.2)]}[mat]
    x = pulse + 0.02 * white(sec)[:len(t)]
    out = tv(x, lambda tt, f: sum(np.exp(-(np.log(f / (np.interp(tt, t, pitch) * k)) / w) ** 2) / k ** 0.4 for k, w in res), 1024)
    out = out * (0.35 + 0.65 * slow(sec, 34)) + 0.10 * np.abs(out).max() * band(white(sec), f0 * 2, f0 * 9, 1) * slow(sec, 40) * 0.6
    return peak(out) * env(sec, (0, 0), (u(0.1, 0.25), 1), (u(0.45, 0.65), u(0.3, 0.7)), (u(0.75, 0.88), 0.85), (1, 0))


def fire(sec, crack=26, roar=1.0, loop=False):
    """Alev: alçak uğultu, hışırtı ve çıtırtılar."""
    low = shape(white(sec), lambda f: bp(f, 60, 380, 1.4)) * slow(sec, 9, 0.35, 1.0, loop)
    hiss = shape(white(sec), lambda f: bp(f, 1800, 7000, 1.0)) * slow(sec, 13, 0.2, 1.0, loop) * 0.10
    pops = cracks(sec, int(crack * sec), 900, 7000, alpha=1.1) * 1.6
    return low * 0.9 * roar + hiss + pops


# --- Gırtlak ---
VOWEL = {"o": (430, 820, 2300), "a": (720, 1180, 2550), "u": (320, 680, 2200), "e": (480, 1700, 2500), "ı": (380, 1300, 2300), "m": (240, 1000, 2100)}


def throat(sec, f0, mouth, breath=0.3, rough=0.4, sub=0.0, tract=1.0, jitter=0.03, harsh=1.6, loud=None):
    """Canavar sesi: titrek ses telleri, hırıltı ve ağızla değişen boğumlar.
    f0: [(an, Hz)], mouth: [(an, ünlü)], tract: büyük gövde > 1."""
    t = T(sec)
    p = t / sec
    f = np.interp(p, [a for a, _ in f0], [b * u(0.93, 1.07) for _, b in f0]) * (1 + 0.06 * slow(sec, 5, -1, 1))
    f = f * (1 + jitter * (slow(sec, 34, -1, 1) + slow(sec, 9, -1, 1)))
    ph = np.cumsum(f) / SR
    fr = ph % 1
    pulse = np.where(fr < 0.62, np.sin(np.pi * fr / 0.62) ** 2 * (1 - 0.25 * fr), 0.0)
    pulse = np.diff(pulse, prepend=0) * SR / np.maximum(f, 20) / 6
    if sub:  # Her ikinci darbe zayıf: kalın, bozuk ses.
        pulse = pulse * (1 - sub * (np.floor(ph) % 2))
    growl = 1 - rough * np.clip(band(white(sec), 14, 70, 1.0) / 0.12, -1, 1) ** 2
    air = band(white(sec), 300, 7000, 0.8) * (0.35 + 0.65 * np.clip(np.sin(TAU * ph), 0, 1))
    src = drive((pulse * (1 - breath * 0.6) + air * breath) * growl, harsh)
    # Aynı canavar iki kez aynı bağırmaz: ağız, boy ve zamanlama her seferinde biraz başkadır.
    keys = np.array([VOWEL[v] for _, v in mouth]) / (tract * u(0.94, 1.07)) * R().uniform(0.88, 1.14, (len(mouth), 3))
    at = np.clip([a + (u(-0.07, 0.07) if 0 < a < 1 else 0) for a, _ in mouth], 0, 1)

    def g(tt, ff):
        q = np.clip(tt / sec, 0, 1)
        out = 0.05 * (300 / (ff + 300))
        for k, (gain, wide) in enumerate([(1.0, 0.17), (0.62, 0.13), (0.30, 0.12)]):
            c = np.interp(q, at, keys[:, k])
            out = out + gain * np.exp(-(np.log(ff / c) / wide) ** 2)
        return out + 0.10 * np.exp(-(np.log(ff / (3600 / tract)) / 0.25) ** 2)
    out = peak(tv(src, g, 1024))
    chest = band(src, 50, 190 / tract ** 0.5, 1.5)
    out = drive(out + 0.22 * peak(chest), 1.6)
    out = shape(out, lambda f: (0.25 + (f / 210) ** 2) / (1 + (f / 210) ** 2))  # Göğüs boğmasın; telefonda ağız duyulsun.
    e = loud if loud is not None else env(sec, (0, 0), (0.08, 1), (0.6, 0.85), (1, 0))
    return peak(out * e)


def bell(f, sec, soft=1.0, strike=1.0):
    """Çan: vızıltı, asıl ses, küçük üçlü, beşli, tepe sesleri; çift titreşim vuru yapar."""
    fr, am, ta = [], [], []
    for r, a, d in [(0.5, .55, 1.0), (1, .8, .62), (1.183, .75, .5), (1.506, .4, .36), (2, 1.0, .3), (2.51, .4, .2), (2.66, .35, .18), (3.01, .5, .15), (4.17, .4, .1), (5.43, .3, .07), (6.8, .2, .05), (8.2, .12, .035)]:
        for d2 in (-1, 1):
            fr.append(f * r * (1 + d2 * u(0.0004, 0.0016)))
            am.append(a * 0.5)
            ta.append(sec * d * 0.42)
    x = modes(sec, fr, am, ta, 0.00009 * soft)
    c = band(white(0.02), 1500, 9000, 1) * decay(0.02, 0.004, 0.0002)
    return mix(sec, (0, x, 1), (0, c, 0.25 * strike))


# --- Mekân ---
def echo_ir(sec, bright=3500, early=(0.011, 0.019, 0.027, 0.041, 0.058), mixin=1.0):
    t = T(sec)
    tail = tv(white(sec), lambda tt, f: np.exp(-np.maximum(tt, 0) * (3.2 / sec) * (1 + (f / bright) ** 1.2)) * bp(f, 120, 9000, 1), 512)
    tail = peak(tail) * np.minimum(t / 0.03, 1) * 0.3 * mixin
    for e in early:
        k = int(e * u(0.9, 1.1) * SR)
        tail[k] += u(0.35, 0.7) * (1 if u(0, 1) > .4 else -1)
    return tail


def conv(x, ir, wet=0.5, dry=1.0):
    n = len(x) + len(ir)
    ir = ir / np.sqrt((ir ** 2).sum())  # `wet` yankının asla göre gücüdür.
    y = np.fft.irfft(np.fft.rfft(x, n) * np.fft.rfft(ir, n), n)
    return np.pad(x, (0, n - len(x))) * dry + y * wet


def far(x, dull=1400, sec=1.8, wet=0.8):
    """Uzaktan gelen ses: hava tizi yutar, yankı aslını örter."""
    x = np.concatenate([x, np.zeros(1000)])
    return band(conv(x, echo_ir(sec, 1500, (0.09, 0.17, 0.31, 0.44)), wet * 0.55, 1.0), 110, dull, 1.0)


# --- Bitiriş ---
def weigh(x):
    """Kulağın duyuşuna yakın ağırlık (K eğrisi yaklaşığı)."""
    n = len(x) + 512
    f = np.maximum(np.fft.rfftfreq(n, 1 / SR), 1)
    g = 1 / np.sqrt(1 + (70 / f) ** 4) * (1 + 0.585 / (1 + (1500 / f) ** 4))
    return np.fft.irfft(np.fft.rfft(x, n) * g, n)[:len(x)]


def loudness(x, win=0.1):
    """En gürültülü `win` saniyenin gücü (dB)."""
    y = weigh(x) ** 2
    k = min(int(win * SR), len(y))
    c = np.concatenate([[0], np.cumsum(y)])
    return 10 * np.log10(max((c[k:] - c[:-k]).max() / int(win * SR), 1e-12))


def limit(x, top=0.74):
    """Yumuşak sınır: tepe anlarını kısar, kırpmaz."""
    a = np.abs(x)
    k = 48
    m = np.max(np.lib.stride_tricks.sliding_window_view(np.pad(a, k, mode="edge"), 2 * k + 1), axis=1)
    g = np.minimum(1, top / np.maximum(m, 1e-9))
    g = np.convolve(np.pad(g, k, mode="edge"), np.ones(2 * k + 1) / (2 * k + 1), "valid")
    return np.clip(x * g, -top, top)


def phone(x):
    """Küçük telefon hoparlöründen çıkanı: 450 Hz altı hızla söner."""
    return shape(np.concatenate([x, np.zeros(1024)]), lambda f: 1 / np.sqrt(1 + (450 / f) ** 6))[:len(x)]


def lift(x, loss=7.0):
    """Yalnız bas olan sese küçük hoparlörün katını ekler: basın doyarak doğan üst sesleri (kulak eksik temeli onlardan duyar).
    `loss`: telefonda en çok bu kadar dB yitsin. Büyük hoparlörde rengi değişmez, zarfı asıl sesinkidir."""
    x = peak(x)
    low = peak(band(x, 40, 340, 1.5))
    over = peak(band(drive(low + .35 * low ** 2, 5.0), 420, 1900, 1.3))
    for g in np.geomspace(.03, 3.0, 40):
        y = x + g * over
        if loudness(y) - loudness(phone(y)) <= loss:
            break
    return y


def finish(x, level=-16.0, hp=38, tail=0.02, trim=-55):
    """Doğru akımı atar, sessiz kuyruğu keser, düzeyi eşitler; tepeyi en çok 3,5 dB yumuşatır."""
    x = shape(np.concatenate([x, np.zeros(2048)]), lambda f: 1 / np.sqrt(1 + (hp / f) ** 6))
    x = peak(x)
    loud = np.nonzero(np.abs(x) > 10 ** (trim / 20))[0]
    x = np.concatenate([np.zeros(160), x])[loud[0]:loud[-1] + 161]  # 5 ms boşluk: sıkıştırma ilk darbeyi bulandırmasın
    n = min(int(tail * SR), len(x) // 3)
    x[-n:] *= np.cos(np.linspace(0, np.pi / 2, n)) ** 2
    x[:16] *= np.linspace(0, 1, 16)
    x = x * min(10 ** ((level - loudness(x)) / 20), 0.74 * 1.5 / np.abs(x).max())
    return limit(x)


def lead(x, under=-34):
    """Tepenin `under` dB altındaki başlangıcı keser; 5 ms boşluk ve yumuşak giriş kalır."""
    a = max(int(np.argmax(np.abs(x) > np.abs(x).max() * 10 ** (under / 20))) - 160, 0)
    x = x[a:].copy()
    x[:96] *= np.linspace(0, 1, 96)
    return x


def save(path, x, rate=SR, quality=0):
    """float dizi (mono ya da N x 2) -> OGG Vorbis."""
    path = pathlib.Path(path)
    x = np.asarray(x, np.float32)
    ch = 1 if x.ndim == 1 else 2
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(rate), "-ac", str(ch), "-i", "-", "-c:a", "libvorbis", "-q:a", str(quality),
                    "-map_metadata", "-1", "-fflags", "+bitexact", "-flags:a", "+bitexact", str(path)], input=x.tobytes(), check=True)


def load(path):
    out = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "stream=channels,sample_rate", "-of", "csv=p=0", str(path)], capture_output=True, text=True, check=True).stdout.split(",")
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", str(path), "-f", "f32le", "-"], capture_output=True, check=True).stdout
    x = np.frombuffer(raw, np.float32).astype(float)
    return (x.reshape(-1, 2) if int(out[1]) == 2 else x), int(out[0])
