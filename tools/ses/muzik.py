"""Özgün müzik üretimi (GDD 09): aynı re minör ezgi üç yorumla. Kullanım: python3 tools/ses/muzik.py
Gerekir: numpy, soundfile. Sesler dizinin sonundan başına sarar, döngü dikişsizdir."""
import pathlib
import numpy as np, soundfile as sf

RATE = 32000
OUT = pathlib.Path(__file__).resolve().parents[2] / "assets/audio"
rng = np.random.default_rng(3)
hz = lambda midi: 440 * 2 ** ((midi - 69) / 12)
# 16 ölçü akor (kök, üçlü, beşli) ve ezgi: (vuruş, uzunluk, nota)
CHORDS = [(50, 53, 57), (46, 50, 53), (43, 46, 50), (45, 49, 52)] * 2 + [(41, 45, 48), (48, 52, 55), (43, 46, 50), (45, 49, 52)] + [(50, 53, 57), (43, 46, 50), (45, 49, 52), (50, 53, 57)]
MELODY = [(0, 3, 69), (3, 1, 65), (4, 2, 67), (6, 2, 65), (8, 3, 62), (11, 1, 64), (12, 4, 61),
          (16, 3, 69), (19, 1, 72), (20, 2, 70), (22, 2, 69), (24, 3, 67), (27, 1, 65), (28, 4, 64),
          (32, 2, 65), (34, 2, 69), (36, 3, 67), (39, 1, 64), (40, 2, 70), (42, 2, 67), (44, 4, 69),
          (48, 3, 74), (51, 1, 72), (52, 2, 70), (54, 2, 67), (56, 2, 64), (58, 2, 61), (60, 4, 62)]

class Track:
    def __init__(self, bpm):
        self.beat = 60 / bpm
        self.n = int(RATE * self.beat * 64)
        self.buf = np.zeros((self.n, 2))
    def add(self, beat, wave, gain, pan=0.0):
        at = (int(beat * self.beat * RATE) + np.arange(len(wave))) % self.n
        np.add.at(self.buf[:, 0], at, wave * gain * (1 - max(pan, 0)))
        np.add.at(self.buf[:, 1], at, wave * gain * (1 + min(pan, 0)))
    def save(self, name, wet=0.35):
        out = self.buf.copy()
        # Dairesel yankı: döngü noktasında kesilmez.
        for delay, g in ((0.031, .5), (0.067, .42), (0.113, .36), (0.19, .28), (0.31, .2), (0.47, .13)):
            out += wet * g * np.roll(self.buf[:, ::-1], int(delay * RATE), axis=0)
        out *= 0.8 / np.abs(out).max()
        path = OUT / f"{name}.ogg"
        with sf.SoundFile(path, "w", RATE, 2, format="OGG", subtype="VORBIS", compression_level=0.75) as f:
            for i in range(0, len(out), 8192):
                f.write(out[i:i + 8192])
        print(name, f"{len(out) / RATE:.1f} sn, {path.stat().st_size // 1024} KB")

def env(n, attack, release):
    e = np.ones(n)
    a, r = min(int(attack * RATE), n // 2), min(int(release * RATE), n // 2)
    e[:a] = np.linspace(0, 1, a) ** 1.5
    e[-r:] *= np.linspace(1, 0, r) ** 1.5
    return e

def strings(midi, sec, attack=0.35, release=0.9, bright=5):
    n = int((sec + release) * RATE); t = np.arange(n) / RATE; out = np.zeros(n)
    for detune in (-0.06, 0.0, 0.07):
        f = hz(midi + detune)
        phase = 2 * np.pi * f * t + 0.012 * f / 5 * np.sin(2 * np.pi * 5.1 * t + detune * 40)
        for k in range(1, bright + 1):
            out += np.sin(k * phase) / k ** 1.6
    return out / 3 * env(n, attack, release)

def pluck(midi, sec=2.2):
    t = np.arange(int(sec * RATE)) / RATE; f = hz(midi)
    return sum(np.sin(2 * np.pi * f * k * t) * np.exp(-t * (1.6 + k * 1.3)) / k for k in range(1, 6)) * np.minimum(t * 300, 1)

def choir(midi, sec):
    n = int((sec + 0.6) * RATE); t = np.arange(n) / RATE; out = np.zeros(n)
    for detune in (-0.12, -0.04, 0.05, 0.11):
        f = hz(midi + detune)
        for k in range(1, 14):
            out += np.exp(-((f * k - 650) / 260) ** 2) * np.sin(2 * np.pi * f * k * t + k * detune * 9) + 0.25 / k ** 2 * np.sin(2 * np.pi * f * k * t)
    return out / 4 * env(n, 0.18, 0.6)

def drum(f0, f1, sec, noise):
    t = np.arange(int(sec * RATE)) / RATE
    f = f1 + (f0 - f1) * np.exp(-t * 28)
    return (np.sin(2 * np.pi * np.cumsum(f) / RATE) + noise * rng.normal(size=len(t)) * np.exp(-t * 40)) * np.exp(-t * 5 / sec)

def bed(tr, pad=0.05, bass=0.12):
    for bar, chord in enumerate(CHORDS):
        for k, note in enumerate(chord):
            tr.add(bar * 4, strings(note, 4 * tr.beat, 0.7, 1.4, 4), pad, (k - 1) * 0.4)
        tr.add(bar * 4, strings(chord[0] - 12, 4 * tr.beat, 0.4, 0.8, 3), bass)

calm = Track(72)
bed(calm)
for beat, length, note in MELODY:
    calm.add(beat, strings(note, length * calm.beat * 0.95), 0.11, -0.15)
for bar, chord in enumerate(CHORDS):
    for k, step in enumerate((0, 1, 2, 1)):
        calm.add(bar * 4 + k + 0.5, pluck(chord[step] + 12), 0.05, 0.35)
calm.save("MUS_001", 0.5)

# Savaş katmanı: MUS_001 ile aynı tempo ve uzunluk, üstüne çalınır.
war = Track(72)
for bar, chord in enumerate(CHORDS):
    for b in (0, 1.5, 2, 3.5):
        war.add(bar * 4 + b, drum(130, 48, 0.55, 0.15), 0.5)
    for b in (1, 3):
        war.add(bar * 4 + b, drum(230, 120, 0.25, 0.9), 0.22, 0.2)
    for b in np.arange(0, 4, 0.5):
        war.add(bar * 4 + b, strings(chord[0] - 12 + (12 if b % 1 else 0), 0.18, 0.02, 0.12, 6), 0.2, -0.2)
war.save("MUS_002", 0.25)

boss = Track(112)
bed(boss, 0.05, 0.14)
for beat, length, note in MELODY:
    boss.add(beat, choir(note, length * boss.beat * 0.95), 0.075)
    boss.add(beat, strings(note - 12, length * boss.beat * 0.9, 0.08, 0.3, 7), 0.08, 0.25)
for bar, chord in enumerate(CHORDS):
    for b in (0, 0.75, 1.5, 2, 2.75, 3.5):
        boss.add(bar * 4 + b, drum(140, 44, 0.5, 0.2), 0.42)
    for b in (1, 3, 3.75):
        boss.add(bar * 4 + b, drum(250, 120, 0.25, 1.0), 0.2, 0.2)
    for b in np.arange(0, 4, 0.5):
        boss.add(bar * 4 + b, strings(chord[0] - 12 + (12 if b % 1 else 0), 0.12, 0.01, 0.1, 7), 0.17, -0.25)
boss.save("MUS_003", 0.3)
