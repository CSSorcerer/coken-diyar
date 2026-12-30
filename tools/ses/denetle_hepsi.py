"""Bütün seslerin ölçümü (GDD 09): python3 tools/ses/denetle_hepsi.py [--json /tmp/x.json] [--olay ÖNEK] [kimlik...]
Kulak yokken ses mühendisi gibi bakar. Üç bölüm yazar:
 1. DOSYA  kırpma, doğru akım, baştaki sessizlik, uç tıkı, döngü dikişi, tek ton, benzer çeşit, telefonda kaybolan ses
 2. OLAY   her kuralın oyundaki düzeyi (dosya + kural dB, `ton` uygulanmış): tam bant ve telefon hoparlörü; kümesinin dışına düşenler
 3. KAPSAM koddaki olay adı <-> kural <-> dosya
Çıkış kodu: uyarı varsa 1. Eşikler aşağıda; bilerek öyle olanlar BILEREK listesinde gerekçesiyle durur."""
import json, pathlib, sys
from concurrent.futures import ThreadPoolExecutor
import numpy as np
import sentez as s
import kapsam

ROOT = pathlib.Path(__file__).resolve().parents[2]
CENTER = 3.0 - 6.0  # audio.gd CENTER_DB, ortadaki 2B çaların kısması
LATE_MS = 15.0  # Vuruşta kulağın "geç" dediği süre
PHONE_LOSS = 9.0  # Telefon hoparlöründe bundan çok yiten ses yalnız bastır
SAME = 0.10
TONE = 0.55
# Bilerek öyle: kimlik -> (susturulan uyarının başı, gerekçe)
BILEREK = {
    "SFX_001": ("tek ton", "asanın camı çınlar"), "SFX_012": ("tek ton", "menünün küçük çanı"), "SFX_049": ("tek ton", "toynağın gövdesi"), "SFX_050": ("tek ton", "ağır adımın gövdesi"),
    "SFX_078": ("tek ton", "çan"), "SFX_113": ("tek ton", "baykuş ıslığı"), "SFX_114": ("tek ton", "boru"), "SFX_124": ("tek ton", "şapkanın zarı davul gibidir"),
    "SFX_133": ("tek ton", "durgunluk tek notadır"), "SFX_138": ("tek ton", "çan"), "SFX_158": ("tek ton", "civciv cıvıltısı"), "SFX_179": ("tek ton", "asansör kafesinin buyruğu"),
    "SFX_182": ("tek ton", "düdük"), "SFX_185": ("tek ton", "motor uğultusu"), "SFX_212": ("tek ton", "küreğin düzü çınlar"),
    "SFX_175": ("çeşit", "Kanarya hep aynı şarkıyı aynı yerde keser"),
    **{k: ("dikişte", "parça dairesel kurulur (sıçrama yok); döngü vuruşla başlar, sönen notayla biter") for k in ("MUS_013", "MUS_015", "MUS_019", "MUS_021", "MUS_023")}}


OLAY_BILEREK = {"mudur_olur": "son sahnede ezgi başlar, Müdür sessizce gider", "dolap_ugultu": "3,4 saniyede bir gelen kısık uğultu: sürekli duyulan ses yormasın"}


def passed(k, note):
    return k in BILEREK and note.startswith(BILEREK[k][0])


def onset(x, rate, below):
    """Zarfın tepesinin `below` dB altına ilk vardığı an (ms)."""
    k = max(int(rate * 0.001), 1)
    e = np.sqrt(np.add.reduceat(x ** 2, np.arange(0, len(x), k)) / k)
    return float(np.argmax(e > e.max() * 10 ** (-below / 20)))


def ear(f):
    return 1 / np.sqrt(1 + (70 / f) ** 4) * (1 + 0.585 / (1 + (1500 / f) ** 4))


def phone(f):
    """Küçük telefon hoparlörü: 450 Hz altı oktavda 18 dB söner, 10 kHz üstü de."""
    return 1 / np.sqrt(1 + (450 / f) ** 6) / np.sqrt(1 + (f / 10000) ** 4)


def quick(n):
    """n'den büyük, dönüşümü hızlı uzunluk."""
    k = 2 ** int(np.floor(np.log2(n)))
    return next(int(k * r) for r in (1, 1.125, 1.25, 1.5, 2) if k * r >= n)


def level(x, rate, ton=1.0, small=False, win=0.1, whole=False):
    """En gürültülü `win` saniyenin (ya da bütünün) duyulan düzeyi, dB. `ton`: çalarken perde."""
    n = quick(len(x) + 512)
    f = np.maximum(np.fft.rfftfreq(n, 1 / rate) * ton, 1)
    y = np.fft.irfft(np.fft.rfft(x, n) * ear(f) * (phone(f) if small else 1), n)[:len(x)] ** 2
    if whole:
        return 10 * np.log10(max(y.mean(), 1e-12))
    w = int(win * rate * ton)
    k = min(w, len(y))
    c = np.concatenate([[0], np.cumsum(y)])
    return 10 * np.log10(max((c[k:] - c[:-k]).max() / w, 1e-12))


def spectrum(x, rate, win=1024):
    x = np.pad(x, (0, max(win * 2 - len(x), 0)))
    starts = np.arange(0, len(x) - win, max((len(x) - win) // 400, win // 4))
    return np.abs(np.fft.rfft(x[starts[:, None] + np.arange(win)] * np.hanning(win), axis=1)) + 1e-7


def tone(x, rate):
    n = quick(max(len(x), rate))
    p = np.abs(np.fft.rfft(x * np.hanning(len(x)), n)) ** 2
    f = np.fft.rfftfreq(n, 1 / rate)
    k = p.argmax()
    return p[np.abs(f - f[k]) < max(f[k] * 0.03, 6)].sum() / p.sum()


def profile(x, rate):
    m = spectrum(x, rate).mean(0)
    e = np.array([np.abs(c).mean() for c in np.array_split(x, 24)])
    return np.concatenate([np.log(np.add.reduceat(m, np.unique(np.geomspace(1, len(m) - 1, 24).astype(int)))), np.log(e + 1e-4)])


def paths(data):
    return [ROOT / (data["dosya"] if n == 0 else data["dosya"].replace(".ogg", f"_{n + 1}.ogg")) for n in range(int(data.get("cesit", 1)))]


def measure(path):
    x, rate = s.load(path)
    mono = x if x.ndim == 1 else x.mean(1)
    m = spectrum(mono, rate).mean(0) ** 2
    f = np.fft.rfftfreq(1024, 1 / rate)
    small = level(mono, rate, small=True)
    return {"yol": path, "x": mono, "hiz": rate, "sure": len(mono) / rate, "tepe": float(np.abs(x).max()), "kirpik": int((np.abs(x) > 0.985).sum()),
            "dc": float(mono.mean()), "uc": float(max(abs(mono[0]), abs(mono[-1]))), "bas": onset(mono, rate, 34), "govde": onset(mono, rate, 12),
            "duyulan": level(mono, rate), "butun": level(mono, rate, whole=True), "telefon": small, "kayip": level(mono, rate) - small,
            "orta": float(m[(f > 300) & (f < 5000)].sum() / m.sum()), "ton": tone(mono, rate), "iz": profile(mono, rate)}


def seam(x):
    """Sonu başına bağlanınca oluşan sıçrama, çevresindeki örnek farklarına göre; 1'den büyükse tık duyulur."""
    d = np.abs(np.diff(x))
    return abs(x[0] - x[-1]) / (np.percentile(np.concatenate([d[:400], d[-400:]]), 99) * 2.5 + 1e-4)


def seam_level(x, rate):
    """Dikişin iki yanındaki yarım saniyenin düzey farkı (dB)."""
    n = rate // 2
    return level(x[:n], rate, whole=True) - level(x[-n:], rate, whole=True)


# --- Kümeler: (ad, olay adının sınayıcısı, telefon düzeyi alt, üst) ---
def group(name, rule, creatures):
    if rule.get("arayuz") or name.startswith(("ui_", "ekran_")): return "arayüz"
    if "adim" in name or name in ("pelerin", "elde_fener", "ayak_surter"): return "adım"
    head = name.split("_")[0]
    if head in creatures:
        return "boss" if creatures[head].startswith("BOS") else "canavar"
    if name in kapsam.tekil_adlari: return "çevre tekil"
    return "vuruş/yetenek/dünya"


def main():
    args = sys.argv[1:]
    out = prefix = None
    if "--json" in args:
        k = args.index("--json"); out = args[k + 1]; del args[k:k + 2]
    if "--olay" in args:
        k = args.index("--olay"); prefix = args[k + 1]; del args[k:k + 2]
    cfg = json.loads((ROOT / "data/ses_olaylari.json").read_text(encoding="utf-8"))
    rules = cfg["olaylar"]
    beds = {b["yatak"] for b in cfg["bolgeler"].values()}
    music = {m for b in cfg["bolgeler"].values() for l in b["muzik"].values() for m in l}
    infos = {p.stem: json.loads(p.read_text(encoding="utf-8")) for p in sorted((ROOT / "data/audio").glob("*.json"))}
    if args: infos = {k: v for k, v in infos.items() if k in args}
    warn, files = [], {}
    todo = [(k, p) for k, d in infos.items() for p in paths(d)]
    missing = [str(p.relative_to(ROOT)) for _, p in todo if not p.exists()]
    warn += [f"dosya yok: {m}" for m in missing]
    with ThreadPoolExecutor(3) as pool:
        for (k, p), m in zip(todo, pool.map(lambda t: measure(t[1]) if t[1].exists() else None, todo)):
            if m: files.setdefault(k, []).append(m)
    # Hangi olay hangi dosyayı kullanıyor: vuruşta gecikme sıkı ölçülür, uzayan seste değil.
    print("=== DOSYA")
    for k, kinds in files.items():
        for m in kinds:
            note, name = [], m["yol"].name
            if m["kirpik"]: note.append(f"kırpma {m['kirpik']} örnek")
            elif m["tepe"] > 0.97: note.append(f"tepe {m['tepe']:.2f}")
            if abs(m["dc"]) > 0.004: note.append(f"doğru akım {m['dc']:.3f}")
            if k in beds | music:
                if seam(m["x"]) > 1: note.append(f"döngü dikişi x{seam(m['x']):.1f}")
                if abs(seam_level(m["x"], m["hiz"])) > (4 if k in beds else 9): note.append(f"dikişte düzey farkı {seam_level(m['x'], m['hiz']):.1f} dB")
            else:
                if m["uc"] > 0.02: note.append(f"uçta tık {m['uc']:.3f}")
                if k.startswith("SFX") and m["bas"] > LATE_MS and m["govde"] - m["bas"] < 25: note.append(f"başta {m['bas']:.0f} ms sessiz")
            if k.startswith("SFX") and m["ton"] > TONE: note.append(f"tek ton {m['ton']:.2f}")
            if m["kayip"] > PHONE_LOSS: note.append(f"telefonda {m['kayip']:.0f} dB yiter")
            note = [w for w in note if not passed(k, w)]
            if note:
                warn.append(f"{name} {infos[k]['ad'][:44]}: " + ", ".join(note)); print(warn[-1])
        for a in range(len(kinds)):
            for b in range(a):
                far = np.abs(kinds[a]["iz"] - kinds[b]["iz"]).mean()
                if far < SAME and not passed(k, "çeşit"):
                    warn.append(f"{k} {infos[k]['ad'][:44]}: çeşit {b + 1} ve {a + 1} çok benzer ({far:.3f})")
                    print(warn[-1])
    if args: return
    print("=== MÜZİK VE YATAK (bütünün düzeyi, dB)")
    for k in sorted(beds | music | {cfg["zafer"], cfg["yenilgi"]}):
        for m in files.get(k, []):
            print(f"{k} {infos[k]['ad'][:40]:40} {m['sure']:6.1f} sn  bütün {m['butun'] + infos[k].get('db', 0):6.1f}  en yüksek {m['duyulan'] + infos[k].get('db', 0):6.1f}  telefon {m['telefon'] + infos[k].get('db', 0):6.1f}")
    print("=== OLAY (oyundaki düzey, dB; telefonda duyulan)")
    creatures = {c["ad"]: k for k, c in cfg["canavarlar"].items()}
    rows, by, known = {}, {}, {}
    for name, rule in rules.items():
        ton = float(rule.get("ton", 1.0))
        full = small = -120.0
        for k in rule["ses"]:
            if (k, ton) not in known:
                known[k, ton] = [(level(m["x"], m["hiz"], ton), level(m["x"], m["hiz"], ton, True)) for m in files.get(k, [])]
            for a, b in known[k, ton]:
                gain = infos[k]["db"] + float(rule.get("db", 0)) + CENTER
                full = max(full, a + gain)
                small = max(small, b + gain)
        rows[name] = {"kume": group(name, rule, creatures), "tam": round(full, 1), "telefon": round(small, 1), "ses": rule["ses"], "ton": ton, "db": rule.get("db", 0)}
        by.setdefault(rows[name]["kume"], []).append(name)
    for g, names in by.items():
        v = np.array([rows[n]["telefon"] for n in names]); w = np.array([rows[n]["tam"] for n in names])
        mid = np.median(v)
        print(f"-- {g}: {len(names)} olay, tam orta {np.median(w):.1f}, telefon orta {mid:.1f} (%10 {np.percentile(v, 10):.1f}, %90 {np.percentile(v, 90):.1f})")
        for n in sorted(names, key=lambda n: rows[n]["telefon"]):
            r = rows[n]
            if prefix and n.startswith(prefix): print(f"   {n:34} tam {r['tam']:6.1f} tel {r['telefon']:6.1f} {r['ses']} ton {r['ton']}")
            if n in OLAY_BILEREK: continue
            if r["tam"] - r["telefon"] > PHONE_LOSS and r["telefon"] < mid - 6:
                warn.append(f"olay {n} ({g}): telefonda duyulmaz, tam {r['tam']}, telefon {r['telefon']}, {r['ses']} ton {r['ton']}"); print(warn[-1])
            elif abs(r["telefon"] - mid) > 12:
                warn.append(f"olay {n} ({g}): kümesinden {r['telefon'] - mid:+.0f} dB, tam {r['tam']}, telefon {r['telefon']}, {r['ses']} ton {r['ton']}"); print(warn[-1])
    print("=== KAPSAM")
    for line in kapsam.bak(): warn.append(line); print(line)
    if out: pathlib.Path(out).write_text(json.dumps({"olay": rows, "dosya": {m["yol"].name: {a: (round(b, 3) if isinstance(b, float) else b) for a, b in m.items() if a not in ("x", "iz", "yol")} for v in files.values() for m in v}}, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"{sum(len(v) for v in files.values())} dosya, {len(rules)} olay, {len(warn)} uyarı")
    sys.exit(1 if warn else 0)


if __name__ == "__main__":
    main()
