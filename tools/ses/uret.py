"""Ses dosyalarını üretir: python3 tools/ses/uret.py [SFX_013 ...]  (kimlik verilmezse hepsi)
Yazar: assets/audio/<kimlik>[_n].ogg, data/audio/<kimlik>.json, registry kaydı. Aynı girdi aynı sesi verir."""
import json, sys, pathlib
from concurrent.futures import ProcessPoolExecutor
import sentez as s
import sesler_dunya, sesler_varlik, sesler_esya, sesler_bolge, sesler_orman, sesler_tavuk, sesler_maden, sesler_sovalye, sesler_nine, sesler_sehir
import sesler_perde4
import sesler_saatci
import sesler_ocak
import sesler_gelgit
import sesler_ocak, sesler_son
import sesler_zorluk
import sesler_hikaye1
import sesler_hikaye3
import sesler_ekboss

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT, DATA = ROOT / "assets/audio", ROOT / "data/audio"
SES = sesler_dunya.SES


def name(kimlik, n):
    return f"{kimlik}.ogg" if n == 0 else f"{kimlik}_{n + 1}.ogg"


def make(kimlik):
    ad, count, level, recipe, extra = SES[kimlik]
    size, loud = 0, []
    for n in range(count):
        s.seed(int(kimlik[4:]) * 100 + n + int(extra.get("tohum", 0)))
        raw = recipe()
        if "telefon" in extra:  # Yalnız bas olan ses telefonda da duyulsun.
            raw = s.lift(raw, extra["telefon"])
        wave = s.finish(raw, hp=extra.get("hp", 38))
        if "bas" in extra:  # Baştaki cılız gürültü vuruşu geciktirmesin.
            wave = s.lead(wave, extra["bas"])
        loud.append(s.loudness(wave))
        path = OUT / name(kimlik, n)
        s.save(path, wave)
        size += path.stat().st_size
    for old in OUT.glob(f"{kimlik}_*.ogg"):
        if int(old.stem.split("_")[2]) > count:
            old.unlink()
    # Dosyalar dolu düzeyde durur; oyundaki yerini `db` belirler.
    db = round(min(level - sum(loud) / count, 3.0), 1)
    (DATA / f"{kimlik}.json").write_text(json.dumps({"id": kimlik, "ad": ad, "dosya": f"assets/audio/{kimlik}.ogg", "cesit": count, "db": db}, ensure_ascii=False, indent=1), encoding="utf-8")
    return kimlik, ad, count, size, db


if __name__ == "__main__":
    wanted = sys.argv[1:] or sorted(SES)
    with ProcessPoolExecutor(2) as pool:
        rows = list(pool.map(make, wanted))
    path = ROOT / "data/id_registry.json"
    reg = json.loads(path.read_text(encoding="utf-8"))
    order = list(reg)
    for kimlik, ad, *_ in rows:  # Sıra bozulmaz: yeni kimlik kendi türünün son küçüğünün ardına girer.
        if kimlik not in reg:
            order.insert(max([k for k, v in enumerate(order) if v[:4] == kimlik[:4] and v < kimlik], default=len(order) - 1) + 1, kimlik)
        reg[kimlik] = {"ad": ad, "status": "active"}
    path.write_text(json.dumps({k: reg[k] for k in order}, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"{len(rows)} ses, {sum(r[2] for r in rows)} dosya, {sum(r[3] for r in rows) / 1024:.0f} KB")
    print("en büyük:", sorted(((r[3] // r[2], r[0], r[1]) for r in rows), reverse=True)[:8])
