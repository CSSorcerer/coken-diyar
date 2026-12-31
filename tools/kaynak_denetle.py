#!/usr/bin/env python3
"""İçerik kaynağı denetimi: python3 tools/kaynak_denetle.py
assets/KAYNAKLAR.md tablosundaki kimlik aralıklarını ve yolları açar; şunlarda hata verir (çıkış kodu 1):
 - kayıtta `planned` olmayan, dosyası bulunan MUS/SFX/MDL kimliğinin satırı yok
 - assets/ içindeki bir dosyanın satırı yok
 - tablodaki kimlik kayıtta yok (yazım hatası, fazla uzun aralık) ya da satırda araç, tarih, lisans eksik
Dosyası bulunmayan kimlikler ile hiçbir dosyaya uymayan yollar yalnız bilgi olarak yazılır."""
import fnmatch, json, pathlib, re, sys

K = pathlib.Path(__file__).resolve().parent.parent
TABLO = K / "assets/KAYNAKLAR.md"
KIMLIK = re.compile(r"\b(MUS|SFX|MDL)_(\d{3})(?:\.\.(?:\1_)?(\d{3}))?(?!\w)")
DOSYA = re.compile(r"((?:MUS|SFX)_\d{3})(?:_\d+)?\.ogg|(MDL_\d{3})\.glb") # Çeşitler (SFX_001_2) kimliğe dahildir, _sade modeller değildir.
MUAF = {"KAYNAKLAR.md", ".gitkeep"}


def suslu(s):
    """a_{b,c} -> a_b, a_c"""
    m = re.search(r"\{([^{}]*)\}", s)
    return [s] if not m else [y for p in m[1].split(",") for y in suslu(s[:m.start()] + p.strip() + s[m.end():])]


def yollar(hucre):
    """Hücredeki yollar, fnmatch kalıbı olarak."""
    out = []
    for s in re.findall(r"`(assets/[^`]+)`", hucre):
        out += suslu(s)
    hucre = re.sub(r"`[^`]*`", " ", hucre)
    for m in re.finditer(r"(assets/[\w./-]+)(?: \(([^)]*)\))?", hucre):
        yol = m[1].rstrip(".,/")
        adlar = [a.strip() for a in (m[2] or "").split(",")]
        if m[2] and all(re.fullmatch(r"[\w*]+", a) for a in adlar): # assets/arayuz (atlas, cam): klasörün yalnız bu dosyaları
            out += [f"{yol}/{a}.*" for a in adlar]
        else:
            out.append(yol if pathlib.PurePath(yol).suffix else yol + "/*")
    out += [f"assets/textures/{a}.*" for a in re.findall(r"(?<![\w/])\w+_(?:renk|kabartma)\b", hucre)]
    return out


def oku(metin):
    """Tablo -> (kimlikler, kalıplar, hatalar)"""
    kimlik, kalip, hata = set(), [], []
    for no, satir in enumerate(metin.splitlines(), 1):
        if not satir.startswith("|") or re.match(r"\|\s*(Kimlik\s*\||-)", satir):
            continue
        h = [x.strip() for x in satir.strip().strip("|").split("|")]
        if len(h) != 4 or not all(h) or not re.fullmatch(r"\d{4}-\d\d-\d\d|bilinmiyor.*", h[2]):
            hata.append(f"KAYNAKLAR.md:{no}: dört dolu sütun ve tarih (ya da 'bilinmiyor') gerekir")
            continue
        for t, a, b in KIMLIK.findall(re.sub(r"`[^`]*`", " ", h[0])):
            if int(b or a) < int(a):
                hata.append(f"KAYNAKLAR.md:{no}: ters aralık {t}_{a}..{b}")
            kimlik |= {f"{t}_{n:03}" for n in range(int(a), int(b or a) + 1)}
        kalip += yollar(h[0]) + yollar(h[3]) # Lisans dosyasının yolu lisans sütunundadır.
    return kimlik, kalip, hata


def main():
    kayit = json.loads((K / "data/id_registry.json").read_text(encoding="utf-8"))
    kimlik, kalip, hata = oku(TABLO.read_text(encoding="utf-8"))
    dosya = sorted(p.relative_to(K).as_posix() for p in (K / "assets").rglob("*") if p.is_file() and p.suffix != ".import" and p.name not in MUAF)
    dosyali = set()
    for f in dosya:
        m = DOSYA.fullmatch(f.rsplit("/", 1)[1])
        i = m and (m[1] or m[2])
        if i:
            dosyali.add(i)
        if i not in kimlik and not any(fnmatch.fnmatchcase(f, k) for k in kalip):
            hata.append(f"{f}: kaynağı yazılmamış")
    ilgili = {i for i in kayit if i[:3] in ("MUS", "SFX", "MDL")}
    hata += [f"{i}: kayıtta var, dosyası var, kaynağı yazılmamış" for i in sorted(ilgili & dosyali - kimlik) if kayit[i]["status"] != "planned"]
    hata += [f"{i}: tabloda var, kayıtta yok" for i in sorted(kimlik - ilgili)]
    for k in kalip:
        if not any(fnmatch.fnmatchcase(f, k) for f in dosya):
            print("bilgi: hiçbir dosyaya uymuyor:", k)
    for t in ("MUS", "SFX", "MDL"):
        hepsi = {i for i in ilgili if i[:3] == t}
        print(f"{t}: kayıtta {len(hepsi)}, dosyası olan {len(hepsi & dosyali)}, dosyasız {len(hepsi - dosyali)}, kaynağı yazılı {len(hepsi & kimlik)}")
    print(f"assets/: {len(dosya)} dosya")
    print("\n".join(hata) if hata else "Kaynaklar tam.")
    return 1 if hata else 0


if __name__ == "__main__":
    sys.exit(main())
