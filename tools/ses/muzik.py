"""Özgün müzik (GDD 09): tek bir re minör ezgi, her bölgede başka ağızdan. python3 tools/ses/muzik.py [MUS_004 ...]
Katmanlar aynı tempo ve uzunluktadır: 001/002/005 (72 vuruş) ve 003/008/009 (112) üst üste çalınır.
Bütün işlemler daireseldir: yankı da sondan başa sarar, döngü dikişsizdir."""
import json, sys
import sentez as s
from sentez import np, SR, T, TAU, u, band, white, shape, hit, thud, drive, bell, env, slow
from uret import ROOT, OUT, DATA

hz = lambda m: 440 * 2 ** ((m - 69) / 12)
# 16 ölçü akor (kök, üçlü, beşli) ve ezgi: (vuruş, uzunluk, nota)
CHORDS = [(50, 53, 57), (46, 50, 53), (43, 46, 50), (45, 49, 52)] * 2 + [(41, 45, 48), (48, 52, 55), (43, 46, 50), (45, 49, 52)] + [(50, 53, 57), (43, 46, 50), (45, 49, 52), (50, 53, 57)]
MELODY = [(0, 3, 69), (3, 1, 65), (4, 2, 67), (6, 2, 65), (8, 3, 62), (11, 1, 64), (12, 4, 61),
          (16, 3, 69), (19, 1, 72), (20, 2, 70), (22, 2, 69), (24, 3, 67), (27, 1, 65), (28, 4, 64),
          (32, 2, 65), (34, 2, 69), (36, 3, 67), (39, 1, 64), (40, 2, 70), (42, 2, 67), (44, 4, 69),
          (48, 3, 74), (51, 1, 72), (52, 2, 70), (54, 2, 67), (56, 2, 64), (58, 2, 61), (60, 4, 62)]
SONG = {}


def song(kimlik, ad, dongu=True):
    def sar(f):
        SONG[kimlik] = (ad, dongu, f)
        return f
    return sar


class Track:
    def __init__(self, bpm, beats=64, lead=0.0):
        self.lead = lead  # Döngü olmayan parça başında boşluk bırakır.
        self.beat = 60 / bpm
        self.n = int(SR * self.beat * beats)
        self.dry = np.zeros((self.n, 2))
        self.send = np.zeros((self.n, 2))

    def add(self, beat, wave, gain, pan=0.0, wet=0.5):
        """Nota insan eliyle çalınır: an ve güç hafifçe oynar."""
        start = int((self.lead + beat * self.beat + u(-0.008, 0.012)) * SR)
        at = (start + np.arange(len(wave))) % self.n
        gain *= u(0.9, 1.08)
        a = (pan + 1) * np.pi / 4
        for ch, g in enumerate((np.cos(a), np.sin(a))):
            np.add.at(self.dry[:, ch], at, wave * gain * g)
            np.add.at(self.send[:, ch], at, wave * gain * g * wet)

    def master(self, room=2.4, bright=3200, level=-20.0):
        out = self.dry.copy()
        for ch in range(2):
            ir = s.echo_ir(min(room, self.n / SR * 0.9), bright, (0.017, 0.029, 0.043, 0.067, 0.091))
            ir /= np.sqrt((ir ** 2).sum())
            pad = np.zeros(self.n)
            pad[:min(len(ir), self.n)] = ir[:self.n]
            out[:, ch] += np.fft.irfft(np.fft.rfft(self.send[:, ch] * 0.8 + self.send[:, 1 - ch] * 0.35) * np.fft.rfft(pad), self.n)
            out[:, ch] = shape(out[:, ch], lambda f: 1 / np.sqrt(1 + (42 / f) ** 4))
        # Tepeleri doyurarak düzeyi eşitler.
        rms = lambda x: 10 * np.log10(np.mean(np.stack([s.weigh(x[:, c]) ** 2 for c in range(2)])) + 1e-12)
        out *= 10 ** ((level - rms(out)) / 20)
        return np.tanh(out / 0.8) * 0.8


# --- Çalgılar ---
def rise(n, attack, release):
    e = np.ones(n)
    a, r = min(int(attack * SR), n // 2), min(int(release * SR), n // 2)
    e[:a] = np.sin(np.linspace(0, np.pi / 2, a)) ** 2
    e[-r:] *= np.cos(np.linspace(0, np.pi / 2, r)) ** 2
    return e


def strings(m, sec, attack=0.35, release=0.9, bright=1.0, players=5, vib=1.0):
    """Yaylı topluluğu: her çalan biraz akortsuz, titretmesi geç başlar; tahta gövde ve yay hışırtısı."""
    sec += release
    n = len(T(sec))
    t = T(sec)
    out = np.zeros(n)
    top = int(min(9000 / hz(m), 22))
    for k in range(players):
        f = hz(m + u(-0.07, 0.07))
        rate = u(4.6, 5.8)
        depth = 0.0042 * vib * np.clip((t - 0.25) / 0.6, 0, 1)
        ph = TAU * np.cumsum(f * (1 + depth * np.sin(TAU * rate * t + u(0, 6)) + 0.0015 * slow(sec, 3, -1, 1))) / SR + u(0, 6)
        press = 0.75 + 0.25 * slow(sec, 1.5)
        for h in range(1, top + 1):
            out += np.sin(h * ph) * press ** (h * 0.25) / h ** (1.45 / bright)
    rosin = band(white(sec)[:n], 1800, 6500, 1) * 0.05 * players ** 0.5
    body = lambda f: 0.5 + 0.9 * np.exp(-(np.log(f / 290) / .22) ** 2) + 0.8 * np.exp(-(np.log(f / 470) / .2) ** 2) + 0.7 * np.exp(-(np.log(f / 2500) / .4) ** 2) - 0.25 * np.exp(-(np.log(f / 1300) / .25) ** 2)
    return shape(out / players + rosin, body) * rise(n, attack, release)


def lute(m, sec=2.4, soft=0.5):
    """Mızraplı tel: gecikme halkası; her titreşimde tizini kaybeder."""
    f = hz(m)
    n = int(sec * SR)
    p = SR / f
    k = int(p - 0.5)
    frac = p - 0.5 - k
    pick = band(white((k + 4) / SR + 0.01), 80, 2200 + 5000 * (1 - soft), 1)[:k + 1]
    pos = int(k * 0.18) + 1
    pick = pick - np.roll(pick, pos)
    buf = np.zeros(n + k + 2)
    buf[:k + 1] = pick / np.abs(pick).max()
    loss = 0.996 ** (220 / f) if f > 220 else 0.9965
    # Blok blok: her blok bir öncekinin süzülmüş kopyasıdır.
    a = k + 1
    while a < len(buf):
        b = min(a + k - 1, len(buf))
        i = np.arange(a, b)
        x = lambda d: buf[i - d]
        buf[a:b] = loss * 0.5 * ((1 - frac) * (x(k) + x(k + 1 if k + 1 <= a else k)) + frac * (x(k + 1) + x(min(k + 2, a))))
        a = b
    y = buf[:n]
    y = shape(y, lambda q: 0.6 + 1.0 * np.exp(-(np.log(q / 210) / .3) ** 2) + 0.6 * np.exp(-(np.log(q / 420) / .3) ** 2))
    return y * rise(n, 0.0008, 0.15)


def flute(m, sec, breath=0.35):
    """Kamış: üfleme gürültüsü sesin kendisiyle solur."""
    sec += 0.12
    t = T(sec)
    n = len(t)
    f = hz(m) * (1 - 0.02 * np.exp(-t / 0.04)) * (1 + 0.005 * np.sin(TAU * 5.0 * t) * np.clip(t - 0.35, 0, 1) + 0.002 * slow(sec, 6, -1, 1))
    ph = TAU * np.cumsum(f) / SR
    x = np.sin(ph) + 0.42 * np.sin(2 * ph) + 0.22 * np.sin(3 * ph) + 0.07 * np.sin(4 * ph)
    air = shape(white(sec)[:n], lambda q: np.exp(-(np.log(q / hz(m)) / .12) ** 2) + .4 * np.exp(-(np.log(q / hz(m) / 2) / .1) ** 2) + .12 * s.bp(q, 1500, 6500, 1))
    return (x + breath * 3 * air) * rise(n, 0.07, 0.12) * (0.85 + 0.15 * slow(sec, 4))


def choir(m, sec, vowel="a", attack=0.25, release=0.7, singers=5):
    sec += release
    t = T(sec)
    out = np.zeros(len(t))
    form = s.VOWEL[vowel]
    for _ in range(singers):
        f = hz(m + u(-0.13, 0.13))
        ph = TAU * np.cumsum(f * (1 + 0.006 * np.sin(TAU * u(4.7, 5.9) * t + u(0, 6)) * np.clip(t, 0, 1) + 0.003 * slow(sec, 4, -1, 1))) / SR + u(0, 6)
        tilt = u(0.93, 1.07)
        for h in range(1, int(min(4500 / f, 24)) + 1):
            g = 0.10 / h + sum(a * np.exp(-(np.log(h * f / (c * tilt)) / .16) ** 2) for a, c in zip((1, .55, .25), form))
            out += g * np.sin(h * ph + h) / h ** 0.3
    return (out / singers + 0.03 * band(white(sec)[:len(t)], 900, 5000, 1)) * rise(len(t), attack, release)


def drum(size=1.0, hard=0.5):
    """Büyük deri davul: uyumsuz zar kipleri ve tokmak."""
    f = 62 / size
    skin = s.modes(1.4, [f * r for r in (1, 1.59, 2.14, 2.3, 2.65, 2.92, 3.5)], [1, .75, .5, .4, .35, .25, .2], [.34 * size, .22, .15, .13, .11, .09, .07], 0.0004)
    return drive(skin * 0.8 + 0.8 * thud(150 / size, f, .05, 1.4) + band(white(1.4), 300, 1200 + 3000 * hard, 1) * s.decay(1.4, .018, .001) * hard, 1.4)


def rattle(sec=.16):
    return band(white(sec), 2600, 9000, 1) * env(sec, (0, 0), (.12, 1), (1, 0), bend=2) * 0.5


def frame(low=True):
    f = 118 if low else 205
    return s.modes(.5, [f, f * 1.62, f * 2.2, f * 2.9], [1, .6, .4, .3], [.14, .09, .07, .05], .0002) + 0.5 * band(white(.5), 1500, 6000, 1) * s.decay(.5, .012 if low else .03, .0008)


def bed(tr, pad, bass, attack=0.8):
    """Akor zemini; sesler en yakın yere yürür, hep kök konumda durmaz."""
    last = None
    for bar, chord in enumerate(CHORDS):
        notes = [m + (12 if m < 50 else 0) for m in chord] if last is None else [min((m + o for o in (-12, 0, 12)), key=lambda q: min(abs(q - w) for w in last) + (5 if q < 48 else 0)) for m in chord]
        last = notes
        for k, note in enumerate(notes):
            tr.add(bar * 4, strings(note, 4 * tr.beat, attack, 1.6, .8, 4), pad, (k - 1) * .55, .6)
        tr.add(bar * 4, strings(chord[0] - 12 if chord[0] > 45 else chord[0], 4 * tr.beat, .4, .9, .75, 3, .3), bass, .1, .25)


# --- Parçalar ---
@song("MUS_001", "sakin: mezarlık ağıdı")
def _():
    tr = Track(72)
    bed(tr, .045, .10)
    for beat, length, note in MELODY:
        tr.add(beat, strings(note, length * tr.beat * .95, .22, .7, 1.05, 2, 1.3), .15, -.2, .7)
        if 32 <= beat < 48:  # Üçüncü cümlede bir kamış ağıda katılır.
            tr.add(beat, flute(note + 12, length * tr.beat * .9), .035, .35, .9)
    for bar, chord in enumerate(CHORDS):
        for k, step in enumerate((0, 2, 1, 2) if bar % 2 else (0, 1, 2, 1)):
            if not (bar % 4 == 3 and k > 1):
                tr.add(bar * 4 + k + .5, lute(chord[step] + 12), .085, .4, .5)
    for beat in (0, 32):
        tr.add(beat, bell(hz(50), 5, 2.6, .2), .05, 0, 1)
    return tr.master(2.6, 2800, -21)


@song("MUS_002", "savaş katmanı")
def _():
    tr = Track(72)
    for bar, chord in enumerate(CHORDS):
        for b, g in ((0, 1), (1.5, .6), (2, .85), (3.5, .7)) + (((2.75, .5), (3.75, .75)) if bar % 4 == 3 else ()):
            tr.add(bar * 4 + b, drum(1.0, .5), .42 * g, -.1, .35)
        for b in (1, 3):
            tr.add(bar * 4 + b, frame(False), .20, .3, .4)
        for b in np.arange(0, 4, .5):
            tr.add(bar * 4 + b, rattle(), .055 * (1.4 if b % 1 else .8), .45, .3)
            tr.add(bar * 4 + b, strings(chord[0] - 12 + (12 if b % 1 else 0) + (12 if chord[0] < 45 else 0), .13, .012, .14, 1.35, 3, 0), .19 * (1.15 if b % 2 == 0 else .85), -.25, .3)
        tr.add(bar * 4 + 2, strings(chord[1] + 12, 2 * tr.beat, .5, .3, 1.2, 3), .035, .3, .6)
    return tr.master(1.6, 3000, -21)


@song("MUS_005", "zindan: ezgi kemik ve camda, yarım hızda")
def _():
    tr = Track(72)
    for bar in range(0, 16, 2):
        root = CHORDS[bar][0]
        tr.add(bar * 4, choir(root if root > 45 else root + 12, 8 * tr.beat, "u", 2.2, 2.5, 4), .05, -.3, .9)
        tr.add(bar * 4, strings(root - 12 if root > 43 else root, 8 * tr.beat, 1.8, 2.0, .6, 3, .2), .12, .1, .4)
        tr.add(bar * 4 + 4, choir(CHORDS[bar][2] + (12 if CHORDS[bar][2] < 52 else 0), 4 * tr.beat, "o", 1.5, 2, 3), .03, .4, .9)
    for beat, length, note in MELODY[:14]:  # İlk iki cümle, iki kat yavaş.
        tr.add(beat * 2, bell(hz(note), 2.4, 3.2, .05), .10, -.25, 1.0)
        tr.add(beat * 2 + .5, bell(hz(note - 12), 1.8, 3.5, 0), .035, .5, 1.2)
        if beat in (8, 12, 24, 28):
            tr.add(beat * 2, strings(note, length * 2 * tr.beat, 1.0, 1.4, .8, 2, 1.4), .06, .3, .9)
    for bar in range(16):
        tr.add(bar * 4, drum(1.35, .1), .20, 0, .8)
        if bar % 2:
            tr.add(bar * 4 + 2.5, hit("kemik", 1.4, .5), .06, .55, 1.0)
            tr.add(bar * 4 + 2.75, hit("kemik", 1.1, .4), .04, .6, 1.0)
        if bar % 4 == 2:
            tr.add(bar * 4 + 1, strings(62 + (bar % 8 == 2), 3 * tr.beat, 1.2, 1.2, 1.5, 2, 0), .018, -.6, 1.0)
    return tr.master(4.2, 1900, -22)


@song("MUS_004", "köy: aynı ezgi, ocak başında majöre döner")
def _():
    tr = Track(88)
    # Re minörün aydınlık yüzü fa majör: ezgi bir küçük üçlü yukarı, akorlar yer değiştirir.
    warm = [(53, 57, 60), (50, 53, 57), (46, 50, 53), (48, 52, 55)] * 2 + [(46, 50, 53), (53, 57, 60), (55, 58, 62), (48, 52, 55)] + [(53, 57, 60), (46, 50, 53), (48, 52, 55), (53, 57, 60)]
    tune = [(0, 3, 72), (3, 1, 69), (4, 2, 70), (6, 2, 69), (8, 3, 65), (11, 1, 67), (12, 4, 64), (16, 3, 72), (19, 1, 76), (20, 2, 74), (22, 2, 72), (24, 3, 70), (27, 1, 69), (28, 4, 67),
            (32, 2, 70), (34, 2, 74), (36, 3, 72), (39, 1, 69), (40, 2, 74), (42, 2, 70), (44, 4, 72), (48, 3, 77), (51, 1, 76), (52, 2, 74), (54, 2, 70), (56, 2, 67), (58, 2, 64), (60, 4, 65)]
    for bar, chord in enumerate(warm):
        for k, step in enumerate((0, 2, 1, 2, 0, 2, 1, 2)):
            tr.add(bar * 4 + k * .5, lute(chord[step] + (0 if step == 0 and k == 0 else 12), 1.8, .6), .13 if k % 4 == 0 else .085, .3 - .1 * step, .35)
        tr.add(bar * 4, lute(chord[0] - 12, 2.6, .8), .17, 0, .25)
        for k, note in enumerate(chord):
            tr.add(bar * 4, strings(note + 0, 4 * tr.beat, 1.0, 1.4, .7, 3), .025, (k - 1) * .5, .6)
        tr.add(bar * 4, frame(True), .10, -.3, .3)
        for b in (1.5, 3):
            tr.add(bar * 4 + b, frame(False), .045, -.35, .3)
    for beat, length, note in tune:
        tr.add(beat, flute(note, length * tr.beat * .92, .3), .075 if beat < 32 or beat >= 48 else .05, -.2, .6)
        if beat >= 32:
            tr.add(beat, lute(note, 2.0, .3), .12, .15, .45)
    return tr.master(1.3, 3400, -21)


def boss_beat(tr, chord, bar):
    for b, g in ((0, 1), (.75, .6), (1.5, .8), (2, .95), (2.75, .6), (3.5, .75)):
        tr.add(bar * 4 + b, drum(1.05, .6), .26 * g, 0, .3)
    for b in np.arange(0, 4, .5):
        tr.add(bar * 4 + b, strings(chord[0] - 12 + (12 if b % 1 else 0) + (12 if chord[0] < 45 else 0), .10, .008, .11, 1.4, 3, 0), .17 * (1.2 if b % 2 == 0 else .85), -.25, .25)


@song("MUS_003", "boss: ezgi hızlı ve koroda")
def _():
    tr = Track(112)
    bed(tr, .05, .07, .3)
    for beat, length, note in MELODY:
        tr.add(beat, choir(note, length * tr.beat * .95, "a", .10, .4, 5), .21, -.1, .7)
        tr.add(beat, strings(note, length * tr.beat * .9, .06, .3, 1.25, 3), .10, .3, .4)
    for bar, chord in enumerate(CHORDS):
        boss_beat(tr, chord, bar)
    return tr.master(2.2, 3000, -20)


@song("MUS_008", "boss 2. evre katmanı: çelik ve bakır")
def _():
    tr = Track(112)
    for bar, chord in enumerate(CHORDS):
        for b in (1, 3, 3.75):
            tr.add(bar * 4 + b, frame(False), .22, .3, .4)
            tr.add(bar * 4 + b, hit("demir", 1.3, 1.1, .5, .3), .10, -.35, .6)
        for b in np.arange(0, 4, .25):
            tr.add(bar * 4 + b, rattle(.10), .05 * (1.5 if b % 1 == 0 else .8), .5, .2)
        if bar % 2 == 0:  # Boru gibi alçak yaylılar kökü haykırır.
            for m in (chord[0] - 12 if chord[0] > 45 else chord[0], chord[0] if chord[0] > 45 else chord[0] + 12):
                tr.add(bar * 4, drive(strings(m, 2.6 * tr.beat, .04, .5, 1.7, 4, .4), 1.5), .10, .15, .6)
    return tr.master(1.8, 3200, -22)


@song("MUS_009", "boss 3. evre katmanı: çanlar ve tiz koro")
def _():
    tr = Track(112)
    for beat, length, note in MELODY:
        tr.add(beat, choir(note + 12, length * tr.beat * .9, "e", .07, .5, 5), .07, .25, .9)
        if length >= 2:
            tr.add(beat, bell(hz(note - 12), 2.2, 1.8, .4), .09, -.4, .8)
    for bar, chord in enumerate(CHORDS):
        for b in np.arange(0, 4, .25):
            tr.add(bar * 4 + b, strings(chord[int(b * 4) % 3] + 12, .05, .006, .08, 1.5, 2, 0), .10 * (1.3 if b % 1 == 0 else .8), .45, .35)
        for b in (0, .25, .5, 2, 2.25, 2.5):
            tr.add(bar * 4 + b, drum(1.5, .3), .26, -.15, .4)
    return tr.master(2.6, 3000, -22)


@song("MUS_006", "zafer: ezgi majör biter", False)
def _():
    tr = Track(84, 20, .06)
    for beat, length, note in [(0, 1.5, 69), (1.5, .5, 65), (2, 1, 67), (3, 1, 69), (4, 1.5, 74), (5.5, .5, 72), (6, 2, 76), (8, 6, 74)]:
        tr.add(beat, choir(note, length * tr.beat, "a", .12, 1.2, 5), .09, -.15, .8)
        tr.add(beat, strings(note, length * tr.beat, .10, 1.2, 1.1, 4), .10, .2, .6)
        tr.add(beat, bell(hz(note), 1.8, 2.4, .2), .05, .4, .8)
    for beat, chord in ((0, (50, 57, 65)), (4, (46, 58, 65)), (6, (45, 57, 64)), (8, (38, 50, 57, 66, 69))):
        for k, note in enumerate(chord):
            tr.add(beat, strings(note, (6 if beat == 8 else 2) * tr.beat, .15, 1.6, .9, 4), .075, k * .3 - .5, .6)
        tr.add(beat, drum(1.2, .5), .4, 0, .6)
    return tr.master(2.8, 3000, -19)


@song("MUS_007", "yenilgi: ezginin ilk cümlesi söner", False)
def _():
    tr = Track(56, 13, .06)
    for beat, length, note in [(0, 1.5, 69), (1.5, .5, 65), (2, 1, 67), (3, 1, 65), (4, 4, 62)]:
        tr.add(beat, strings(note - 12, length * tr.beat, .25, 1.4, .9, 3, 1.4), .15, -.15, .8)
        tr.add(beat, strings(note, length * tr.beat, .25, 1.4, .9, 3, 1.4), .12, .2, .8)  # Küçük hoparlörde de ezgi duyulsun.
        if beat in (0, 4):
            tr.add(beat, bell(hz(note - 24), 4.5, 2.8, .2), .16, .2, 1)
    for note in (38, 45, 53):
        tr.add(0, choir(note + (12 if note < 45 else 0), 7 * tr.beat, "u", 1.0, 2.2, 4), .05, 0, .8)
    tr.add(4, drum(1.6, .1), .4, 0, .8)
    return tr.master(3.6, 2000, -20)


# --- Çevre yatakları: rüzgâr, taş boşluğu, köy ---
def ground(sec, seed_gain, parts):
    """Stereo yatak; her kanalın gürültüsü ayrı, salınımı ortaktır."""
    out = np.zeros((int(sec * SR), 2))
    for lo, hi, rate, low, gain in parts:
        swell = slow(sec, rate, low, 1, True)
        for ch in range(2):
            out[:, ch] += shape(white(sec), lambda f: s.bp(f, lo, hi, 1.2)) * (0.6 * swell + 0.4 * slow(sec, rate, low, 1, True)) * gain
    return out * seed_gain


def thin(x, rate=24000):
    """24 kHz'e dairesel indirme: dosya dörtte bir küçülür, döngü dikişsiz kalır."""
    n = round(len(x) * rate / SR)
    return np.stack([np.fft.irfft(np.fft.rfft(x[:, c])[:n // 2 + 1] * (n / len(x)), n) for c in range(2)], 1)


def level_to(x, db):
    r = 10 * np.log10(np.mean(np.stack([s.weigh(x[:, c]) ** 2 for c in range(2)])) + 1e-12)
    return np.tanh(x * 10 ** ((db - r) / 20) / .8) * .8


@song("MUS_010", "çevre: gece rüzgârı ve kuru ot")
def _():
    sec = 24
    x = ground(sec, 1, ((70, 320, .35, .25, 1.0), (300, 900, .5, .05, .35), (2500, 7500, .9, .0, .05)))
    for ch in range(2):  # Uçurumdan yükselen ince uğultu.
        path = 330 * (1 + .5 * slow(sec, .3, 0, 1, True))
        howl = s.tv(white(sec), lambda t, f: np.exp(-(np.log(f / np.interp(t % sec, T(sec), path)) / .07) ** 2), 2048, True)
        x[:, ch] += howl * slow(sec, .4, 0, 1, True) ** 2 * 1.6
        crickets = np.sin(TAU * (4150 + 90 * ch) * T(sec)) * np.clip(np.sin(TAU * 18 * T(sec)), 0, 1) ** 2 * (slow(sec, .8, 0, 1, True) > .62)
        x[:, ch] += shape(crickets, lambda f: s.bp(f, 3500, 5000, 2)) * .012
    return level_to(x, -26)


@song("MUS_011", "çevre: zindanın taş boşluğu")
def _():
    sec = 24
    x = ground(sec, 1, ((38, 130, .3, .4, 1.6), (180, 520, .4, .1, .30), (900, 2600, .5, .0, .04)))
    for ch in range(2):
        for f in (55, 82.6, 110.3):  # Dehlizin kendi sesleri: tam sayıda dalga, dikiş yok.
            k = round(f * sec) / sec
            x[:, ch] += np.sin(TAU * k * T(sec) + ch * 1.3) * slow(sec, .35, 0, 1, True) * .10
    return level_to(x, -27)


@song("MUS_012", "çevre: köy gecesi, ocak ve uzak mırıltı")
def _():
    sec = 24
    x = ground(sec, 1, ((80, 300, .4, .3, .5), (2800, 8000, .7, .1, .03)))
    for ch in range(2):
        x[:, ch] += s.fire(sec, 9, .35, True) * .55
        talk = np.zeros(len(T(sec)))
        for _k in range(13):  # Kapalı kapı ardında konuşma: sözü değil, ezgisi duyulur.
            d = u(.5, 1.1)
            f = u(105, 190)
            v = s.throat(d, [(0, f), (.4, f * 1.15), (1, f * .8)], [(k / 4, "aoueı"[int(u(0, 4.99))]) for k in range(5)], .2, .05, 0, 1, .02, 1.2) * (0.3 + .7 * slow(d, 7))
            at = (int(u(0, sec) * SR) + np.arange(len(v))) % len(talk)
            np.add.at(talk, at, v)
        x[:, ch] += shape(talk, lambda f: s.bp(f, 130, 520, 1.4)) * .30
    return level_to(x, -27)


# --- 4. perde: ezginin son notası hiç gelmez (GDD 16: haber varmazsa olmamış demektir). Bitişi son boss'undur. ---
OPEN = [x for x in MELODY if x[0] < 60]


@song("MUS_023", "Gelgit Konağı: ezgi kayık gibi sallanır, son notası eksik")
def _():
    tr = Track(72)
    for bar, chord in enumerate(CHORDS):
        for k, step in enumerate((0, 2, 1, 2, 1, 2)):  # Altılı kürek: her ölçüde iki çekiş.
            tr.add(bar * 4 + k * 2 / 3, lute(chord[step] + (0 if k == 0 else 12), 2.0, .65), .13 if k % 3 == 0 else .07, .3 - .12 * step, .4)
        tr.add(bar * 4, lute(chord[0] - 12 if chord[0] > 43 else chord[0], 2.6, .85), .16, 0, .25)
        for k, note in enumerate(chord):
            tr.add(bar * 4, strings(note, 4 * tr.beat, 1.4, 1.8, .65, 3), .026, (k - 1) * .5, .7)
        tr.add(bar * 4 + 2, band(white(1.6), 260, 1500, 1) * rise(int(1.6 * SR), .7, .8), .035, -.5 if bar % 2 else .5, .8)  # Kürek suya değil kuma değer.
    for beat, length, note in OPEN:
        tr.add(beat, flute(note, length * tr.beat * .93, .4), .07, -.2, .7)
        if 32 <= beat < 48:
            tr.add(beat, strings(note - 12, length * tr.beat * .9, .3, .8, 1.0, 2, 1.3), .08, .3, .6)
    for beat in (0, 30.67, 62):
        tr.add(beat, bell(hz(74), 3.2, 1.4, .3), .035, .55, 1.1)
    return tr.master(2.2, 3000, -21)


@song("MUS_019", "Batık Şehir: ezgi suyun altından; koro ve cam")
def _():
    tr = Track(72)
    for bar in range(0, 16, 2):
        a, b = CHORDS[bar], CHORDS[bar + 1]
        for c, at in ((a, 0), (b, 4)):
            tr.add(bar * 4 + at, choir(c[0] + 12, 4 * tr.beat, "u", 1.6, 2.2, 4), .045, -.4, 1.0)
            tr.add(bar * 4 + at, choir(c[2] + (12 if c[2] < 52 else 0), 4 * tr.beat, "o", 1.8, 2.2, 3), .03, .4, 1.0)
        tr.add(bar * 4, strings(a[0] - 12 if a[0] > 43 else a[0], 8 * tr.beat, 2.2, 2.4, .55, 3, .2), .10, 0, .5)
    for beat, length, note in OPEN:  # Camın içinden: her nota bir öncekinin yankısına değer.
        tr.add(beat, bell(hz(note + 12), 2.8, 3.6, .04), .055, -.3, 1.1)
        tr.add(beat + .75, bell(hz(note), 2.2, 3.8, .0), .03, .5, 1.3)
        if length >= 3:
            tr.add(beat, flute(note + 12, length * tr.beat, .7), .022, .2, 1.2)
    for bar in range(16):
        for k, step in enumerate((0, 1, 2)):  # Yükselen kabarcıklar.
            tr.add(bar * 4 + 2.5 + k * .25, bell(hz(CHORDS[bar][step] + 36), .5, 2.5, 0), .012, .6 - .3 * k, 1.0)
        if bar % 4 == 0:
            tr.add(bar * 4, drum(1.7, .05), .28, 0, 1.0)
    return tr.master(4.4, 2100, -22)


@song("MUS_020", "Kül Ocağı: ezgi kürek vuruşunda, kalın tellerde")
def _():
    tr = Track(72)
    bed(tr, .03, .12, 1.2)
    for bar, chord in enumerate(CHORDS):
        for b, g in ((0, 1), (2, .7)):
            tr.add(bar * 4 + b, drum(1.25, .15), .30 * g, -.1, .5)
        tr.add(bar * 4 + 1, s.scrape(.5, 500, 4200, 70), .05, .4, .5)  # Kürek küle girer...
        tr.add(bar * 4 + 1.75, hit("demir", 1.3, .6, .7, .35), .05, .45, .7)  # ...ızgaraya değer.
        if bar % 2:
            tr.add(bar * 4 + 3, hit("demir", 2.2, .4, 1.2, .6), .035, -.6, .9)
    for beat, length, note in OPEN:
        tr.add(beat, strings(note - 24, length * tr.beat * .95, .15, .6, 1.2, 4, .8), .17, -.15, .5)
        tr.add(beat, drive(strings(note - 12, length * tr.beat * .9, .3, .7, .9, 3, 1.0), 1.2), .06, .25, .6)
        if 16 <= beat < 32:
            tr.add(beat, choir(note, length * tr.beat, "o", .4, 1.0, 4), .035, .5, .9)
    return tr.master(2.4, 2300, -21.5)


@song("MUS_021", "Saat Kulesi: ezgi tıkırtıyla yürür, dördüncü vuruş hep eksik")
def _():
    tr = Track(72)
    for bar, chord in enumerate(CHORDS):
        for b in range(4):  # Tik, tak, tik... ve boşluk: saat vurmaya yeltenir, vuramaz.
            if b == 3:
                continue
            tr.add(bar * 4 + b, hit("kemik", .8 if b % 2 else 1.0, .8, .14, .3), .10, -.35 if b % 2 else .35, .5)
            tr.add(bar * 4 + b, hit("demir", .4, .6, .12, .25), .028, -.35 if b % 2 else .35, .5)
        for k, step in enumerate((0, 1, 2, 1, 2, 1)):
            tr.add(bar * 4 + k * .5, lute(chord[step] + 12, 1.2, .35), .06, .1 * (k - 2), .5)
        tr.add(bar * 4, strings(chord[0] - 12 if chord[0] > 45 else chord[0], 3 * tr.beat, .3, .8, .7, 3, .3), .10, 0, .4)
        tr.add(bar * 4, strings(chord[1] + 12, 3 * tr.beat, .8, 1.0, 1.2, 3), .022, .4, .8)
    for beat, length, note in OPEN:
        tr.add(beat, bell(hz(note), 2.0, 2.0, .25), .10, -.15, .9)
        tr.add(beat, strings(note, min(length, 2.6) * tr.beat * .9, .2, .6, 1.0, 2, 1.2), .06, .3, .7)
    return tr.master(3.2, 2700, -21.5)


@song("MUS_018", "çevre: tepedeki deniz, kuru iskele, gemi gövdesi")
def _():
    sec = 24
    x = ground(sec, 1, ((45, 160, .35, .35, 1.4), (200, 700, .3, .05, .32), (2200, 6500, .5, .0, .035)))
    for ch in range(2):
        for f in (61.0, 91.7):
            k = round(f * sec) / sec
            x[:, ch] += np.sin(TAU * k * T(sec) + ch * 1.1) * slow(sec, .3, 0, 1, True) * .09
        for _k in range(3):  # Yan yatmış gövde ağır ağır gıcırdar.
            v = s.creak(u(1.2, 2.0), u(90, 130), u(130, 190), "demir", (5, 11)) * .16
            at = (int(u(0, sec) * SR) + np.arange(len(v))) % len(x)
            np.add.at(x[:, ch], at, shape(v, lambda f: s.bp(f, 90, 900, 1.2)))
    return level_to(x, -27)


@song("MUS_022", "çevre: ocağın ve kulenin makinesi; kor uğultusu, uzak dişli")
def _():
    sec = 24
    x = ground(sec, 1, ((40, 140, .4, .45, 1.6), (160, 480, .6, .15, .4), (1200, 3800, .6, .0, .035)))
    for ch in range(2):
        x[:, ch] += s.fire(sec, 5, .5, True) * .30
        for n in range(24):  # Saniyede bir, iki kat aşağıdan.
            v = hit("demir", 2.4, .3, .6, .4) * (.055 if n % 2 else .08)
            at = (int((n + .02 * ch) * SR) + np.arange(len(v))) % len(x)
            np.add.at(x[:, ch], at, shape(v, lambda f: s.bp(f, 60, 700, 1.2)))
    return level_to(x, -27)


def uret(kimlikler):
    path = ROOT / "data/id_registry.json"
    reg = json.loads(path.read_text(encoding="utf-8"))
    for kimlik in kimlikler:
        ad, loop, make = SONG[kimlik]
        s.seed(7000 + int(kimlik[4:]))
        x = make()
        if not loop:
            n = int(.8 * SR)
            x[-n:] *= np.cos(np.linspace(0, np.pi / 2, n))[:, None] ** 2
        s.save(OUT / f"{kimlik}.ogg", thin(x), 24000)
        (DATA / f"{kimlik}.json").write_text(json.dumps({"id": kimlik, "ad": ad, "dosya": f"assets/audio/{kimlik}.ogg", "dongu": loop}, ensure_ascii=False, indent=1), encoding="utf-8")
        reg[kimlik] = {"ad": ad, "status": "active"}
        print(kimlik, ad, f"{len(x) / SR:.1f} sn, {(OUT / (kimlik + '.ogg')).stat().st_size // 1024} KB", flush=True)
    path.write_text(json.dumps(reg, ensure_ascii=False, indent=1), encoding="utf-8")


if __name__ == "__main__":
    uret(sys.argv[1:] or sorted(SONG))
