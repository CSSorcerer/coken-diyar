"""Ses günlüğünün dökümü: python3 tools/ses/gunluk.py [--karis <çıktı.wav> <baş sn> <sn>] günlük.log...
Günlüğü tools/ses/gunluk.sh'nin kurduğu kopya yazar: her satır [kare, bölge, hava, tür, ...].
 E istenen olay (1 çaldı, 0 beklemede/uzakta/dolu, -1 kuralı yok) · V çalan ses · X yer bulamadı · P eski çağrı · M müzik düzeyleri
Döküm: kuralı olmayan adlar, bölge bölge en sık olaylar, saniyedeki ses sayısı, kesilen sesler, müziğin hâli.
--karis: aynı anı dosyalardan yeniden karıştırır (yankısız) ve maskeleme ile kırpmayı ölçer."""
import collections, json, pathlib, sys
import numpy as np
import sentez as s
import denetle_hepsi as d

ROOT = pathlib.Path(__file__).resolve().parents[2]
MUSIC, EFFECT = 20 * np.log10(0.7), 20 * np.log10(0.8)  # settings.gd varsayılanı
SPAM = 5.0  # Bir olay saniyede bundan sık çalarsa makineli tüfek gibidir


def read(path):
    for line in open(path, encoding="utf-8"):
        try: yield json.loads(line)
        except ValueError: pass


def report(path):
    print(f"##### {path}")
    miss, asked, played, drop, cut = (collections.Counter() for _ in range(5))
    per, span, second = collections.defaultdict(collections.Counter), collections.Counter(), collections.defaultdict(collections.Counter)
    lost_file, mood_gap, last = collections.Counter(), [], {}
    busy = collections.defaultdict(set)
    for r in read(path):
        frame, look, mood, kind = r[:4]
        if kind == "E":
            asked[r[4]] += 1
            if r[5] == -1: miss[r[4]] += 1
            if r[5] == 1: played[r[4]] += 1; per[look][r[4]] += 1; second[(look, frame // 60)][r[4]] += 1
        elif kind == "X":
            (lost_file if r[6] else drop)[r[4]] += 1
        elif kind == "V":
            if r[10]: cut[r[4]] += 1
            busy[(look, frame // 60)].add((frame, r[9]))
        elif kind == "P":
            asked[r[4]] += 1
            if r[5] == 0: lost_file[r[4]] += 1
        elif kind == "M":
            span[look] += 0.1
            loud = {k for k, v in r[4].items() if v > -30}
            last.setdefault((look, mood), collections.Counter()).update(["+".join(sorted(loud))])
    print("kuralı yok:", ", ".join(f"{k} {n}" for k, n in miss.most_common() if k))
    if lost_file: print("dosyası yok:", dict(lost_file))
    if drop: print("yer bulamadı:", dict(drop.most_common(12)))
    if cut: print("kesti:", dict(cut.most_common(8)))
    for look, count in per.items():
        sec = max(span[look], 1)
        rush = collections.Counter()
        for (l, _), c in second.items():
            if l == look:
                for k, n in c.items(): rush[k] = max(rush[k], n)
        v = [len(b) for (l, _), b in busy.items() if l == look]
        print(f"-- {look} {sec:.0f} sn, saniyede ses ort {sum(v) / sec:.1f} en çok {max(v or [0])}: " + ", ".join(f"{k} {n}" + (f" (!{rush[k]}/sn)" if rush[k] > SPAM else "") for k, n in count.most_common(14)))
    for (look, mood), sets in last.items():
        print(f"   müzik {look}/{mood}: " + " | ".join(f"{k or 'sessiz'} {n / 10:.0f} sn" for k, n in sets.most_common(5)))
    return played, asked


def mix(path, out, start, length):
    """Çalan her sesi gücü, yönü, perdesiyle yeniden toplar; ana sınırlayıcı yoktur (tarayıcıdaki gibi)."""
    rate = s.SR
    n = int(length * rate)
    parts = {"müzik": np.zeros((n, 2)), "yatak": np.zeros((n, 2)), "olay": np.zeros((n, 2))}
    cache, levels, each = {}, collections.defaultdict(dict), []

    def wave(file):
        if file not in cache:
            x, r = s.load(ROOT / file.replace("res://", ""))
            x = x if x.ndim == 2 else np.stack([x, x], 1)
            if r != rate: x = np.stack([np.interp(np.arange(0, len(x) - 1, r / rate), np.arange(len(x)), x[:, c]) for c in (0, 1)], 1)
            cache[file] = x
        return cache[file]
    for r in read(path):
        t = r[0] / 60 - start
        if t > length: break
        if r[3] == "M":
            for k, v in r[4].items(): levels[k][t] = v
        elif r[3] == "V" and t > -6:
            _, name, file, db, side, pitch = r[3:9]
            x = wave(file)
            if pitch != 1: x = np.stack([np.interp(np.arange(0, len(x) - 1, pitch), np.arange(len(x)), x[:, c]) for c in (0, 1)], 1)
            p = np.clip(0.5 + side, 0, 1)  # Godot 2B çalar: kanal kazancı 0..1, ortada yarı
            y = x * 10 ** ((db + EFFECT) / 20) * np.array([1 - p, p])
            a = int(t * rate)
            b0, a = max(-a, 0), max(a, 0)
            m = min(len(y) - b0, n - a)
            if m > 0:
                parts["olay"][a:a + m] += y[b0:b0 + m]
                each.append((a, m, name, y[b0:b0 + m]))
    for k, pts in levels.items():
        file = "assets/audio/" + k.split(":")[-1] + ".ogg"
        if not any(v > -70 for t, v in pts.items() if t >= 0): continue
        x = wave(file)
        t = np.arange(n) / rate
        ts = sorted(pts)
        g = 10 ** ((np.interp(t, ts, [pts[q] for q in ts], left=-80, right=pts[ts[-1]]) + (EFFECT if k.startswith("y:") else MUSIC)) / 20)
        g[(t < ts[0]) | (t > ts[-1] + 0.2)] = 0
        idx = (np.arange(n) + int(start * rate)) % len(x)
        parts["yatak" if k.startswith("y:") else "müzik"] += x[idx] * g[:, None]
    total = sum(parts.values())
    print(f"##### karışım {pathlib.Path(path).name} {start:.0f}..{start + length:.0f} sn")
    print(f"tepe {np.abs(total).max():.2f}, 1'i aşan örnek %{(np.abs(total) > 1).any(1).mean() * 100:.3f}")
    for k, x in parts.items():
        mono = x.mean(1)
        print(f"{k:6} bütün {d.level(mono, rate, whole=True):6.1f} dB  telefon {d.level(mono, rate, small=True, whole=True):6.1f} dB  en yüksek {d.level(mono, rate):6.1f}")
    small = d.level(total.mean(1), rate, small=True, whole=True)
    print(f"karışımın bütünü {d.level(total.mean(1), rate, whole=True):.1f} dB, telefon {small:.1f} dB")
    # Maskeleme: olayın telefon bandındaki gücü, aynı 0,2 sn'de geri kalan her şeyden kaç dB yukarıda?
    rest = {}
    for a, m, name, y in each:
        w = min(m, int(0.2 * rate))
        if w < 800: continue
        own = d.level(y[:w].mean(1), rate, small=True, whole=True)
        other = d.level((total[a:a + w] - y[:w]).mean(1), rate, small=True, whole=True)
        rest.setdefault(name, []).append(own - other)
    worst = sorted((float(np.median(v)), k, len(v)) for k, v in rest.items())
    print("duyulmayan (kalandan 12 dB+ aşağıda):", ", ".join(f"{k} {v:.0f} dB x{n}" for v, k, n in worst if v < -12))
    print("en baskın:", ", ".join(f"{k} {v:+.0f} dB x{n}" for v, k, n in worst[-6:]))
    s.save(out, np.clip(total, -1, 1).astype(np.float32), quality=3) if out.endswith(".ogg") else wav(out, total, rate)


def wav(out, x, rate):
    import wave as w
    with w.open(out, "wb") as f:
        f.setnchannels(2); f.setsampwidth(2); f.setframerate(rate)
        f.writeframes((np.clip(x, -1, 1) * 32767).astype("<i2").tobytes())


if __name__ == "__main__":
    args = sys.argv[1:]
    if args[0] == "--karis":
        mix(args[4], args[1], float(args[2]), float(args[3]))
    else:
        played, asked = collections.Counter(), collections.Counter()
        for path in args:
            p, a = report(path); played += p; asked += a
        rules = json.loads((ROOT / "data/ses_olaylari.json").read_text(encoding="utf-8"))["olaylar"]
        never = [k for k in rules if k not in played]
        print(f"===== {len(played)}/{len(rules)} kural en az bir kez çaldı; hiç çalmayanlar: " + " ".join(never))
