"""Üretilen sesleri dinlemeden sınar: python3 tools/ses/denetle.py [--resim /tmp/klasor] [kimlik...]
Bakılan: kırpma, düzey, baş ve son tıkı, bip gibi tek tonlu olma, çeşitlerin birbirine benzerliği, döngü dikişi."""
import json, pathlib, sys
import numpy as np
import sentez as s

ROOT = pathlib.Path(__file__).resolve().parents[2]
LOOPED = {f"MUS_{n:03d}" for n in (1, 2, 3, 4, 5, 8, 9, 10, 11, 12, 30, 31, 32, 33)}


def spectrum(x, rate, win=1024):
    x = np.pad(x, (0, max(win * 2 - len(x), 0)))
    hop = max((len(x) - win) // 400, win // 4)
    starts = np.arange(0, len(x) - win, hop)
    return np.abs(np.fft.rfft(x[starts[:, None] + np.arange(win)] * np.hanning(win), axis=1)) + 1e-7


def tone(x, rate):
    """Enerjinin tek dar tepedeki payı: 1'e yakınsa bip gibidir."""
    p = np.abs(np.fft.rfft(x * np.hanning(len(x)), max(len(x), rate))) ** 2
    f = np.fft.rfftfreq(max(len(x), rate), 1 / rate)
    k = p.argmax()
    return p[np.abs(f - f[k]) < max(f[k] * 0.03, 6)].sum() / p.sum()


def profile(x, rate):
    m = spectrum(x, rate).mean(0)
    e = np.array([np.abs(c).mean() for c in np.array_split(x, 24)])
    return np.concatenate([np.log(np.add.reduceat(m, np.unique(np.geomspace(1, len(m) - 1, 24).astype(int)))), np.log(e + 1e-4)])


def picture(x, rate, w=230, h=130):
    from PIL import Image
    db = 20 * np.log10(spectrum(x, rate)).T
    n = db.shape[0]
    rows = np.clip(np.geomspace(50, rate / 2, h) / (rate / 2) * (n - 1), 0, n - 1).astype(int)
    cols = np.linspace(0, db.shape[1] - 1, w).astype(int)
    v = np.clip((db[rows][:, cols] - db.max() + 65) / 65, 0, 1)[::-1]
    return Image.fromarray((np.stack([v ** .8, v ** 1.8, .25 + .3 * v - .45 * v ** 3], -1).clip(0, 1) * 255).astype(np.uint8))


def main():
    args = sys.argv[1:]
    folder = None
    if "--resim" in args:
        k = args.index("--resim")
        folder = pathlib.Path(args[k + 1])
        folder.mkdir(parents=True, exist_ok=True)
        del args[k:k + 2]
    bad, tiles, total = [], [], 0
    for info in sorted((ROOT / "data/audio").glob("*.json")):
        kimlik = info.stem
        if args and kimlik not in args:
            continue
        data = json.loads(info.read_text(encoding="utf-8"))
        kinds = []
        for n in range(int(data.get("cesit", 1))):
            path = ROOT / (data["dosya"] if n == 0 else data["dosya"].replace(".ogg", f"_{n + 1}.ogg"))
            total += path.stat().st_size
            x, rate = s.load(path)
            mono = x if x.ndim == 1 else x.mean(1)
            top = np.abs(x).max()
            edge = max(abs(mono[0]), abs(mono[-1]))
            t = tone(mono, rate)
            tiles.append((f"{kimlik}{'' if n == 0 else '_%d' % (n + 1)} {data['ad'][:26]} {len(mono) / rate:.2f}s", mono, rate))
            kinds.append(profile(mono, rate))
            note = []
            if top > 0.97: note.append(f"kırpma {top:.2f}")
            if abs(mono.mean()) > 0.004: note.append(f"doğru akım {mono.mean():.3f}")
            if kimlik in LOOPED:
                d = np.abs(np.diff(mono))
                jump = abs(mono[0] - mono[-1])
                near = np.percentile(np.concatenate([d[:400], d[-400:]]), 99) * 2.5 + 1e-4
                if jump > near: note.append(f"döngü dikişi {jump:.4f} > {near:.4f}")
            elif edge > 0.012: note.append(f"uçta tık {edge:.3f}")
            if t > 0.55 and kimlik.startswith("SFX"): note.append(f"tek ton {t:.2f}")
            if note: bad.append(f"{path.name} {data['ad']}: " + ", ".join(note))
        for a in range(len(kinds)):
            for b in range(a):
                if np.abs(kinds[a] - kinds[b]).mean() < 0.10: bad.append(f"{kimlik}: çeşit {b + 1} ve {a + 1} çok benzer")
    if folder:
        from PIL import Image, ImageDraw
        for page in range(0, len(tiles), 40):
            sheet = Image.new("RGB", (5 * 240, 8 * 150), (10, 10, 14))
            pen = ImageDraw.Draw(sheet)
            for k, (label, x, rate) in enumerate(tiles[page:page + 40]):
                at = (k % 5 * 240 + 5, k // 5 * 150 + 14)
                sheet.paste(picture(x, rate), at)
                pen.text((at[0], at[1] - 12), label, fill=(220, 220, 200))
            sheet.save(folder / f"tayf_{page // 40:02d}.png")
    print("\n".join(bad))
    print(f"{len(tiles)} dosya, {total / 1024:.0f} KB, {len(bad)} uyarı")


main()
