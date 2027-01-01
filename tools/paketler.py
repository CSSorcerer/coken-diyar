#!/usr/bin/env python3
"""Perde ve kahraman paketleri (GDD 11 "Perde paketleri"): 1. perdenin ikinci yarısının (paket 1), 2, 3 ve 4. perdenin yalnız kendisinin
kullandığı dosyalar ana web paketinden ayrılır; ana pakette (0) kasaba ve ilk bölge (MAP_009) kalır.
Kurye'den başka her kahramanın modeli, atlası, arayüz atlası ve sesleri de kendi paketindedir (paket 102 = CHR_002, 103 = CHR_003...).

  python3 tools/paketler.py             data/paketler.json'u veriden yeniden yazar (yeni takım, canavar ya da müzik ekleyince çalıştır)
  python3 tools/paketler.py --denetle   değiştirmez; liste eskiyse hata verir (testler ve Actions)
  python3 tools/paketler.py --ayir index.pck   paketi böler: ana paket yerinde küçülür, yanına paket_1.pck, paket_2.pck... yazılır

Liste nasıl çıkar: her haritadan başlanır, verideki kimlikler izlenir (canavar -> model -> atlas, görünüm -> takım, bölge -> müzik).
İlk bölgenin, kasabanın, kahramanların ve betiklerin kullandığı her şey ana pakette kalır. İki ileri perdede geçen dosya öncekinin
paketindedir; `gerek` o perde için hangi paketlerin inmiş olması gerektiğini söyler."""
import hashlib
import json
import pathlib
import re
import struct
import sys

K = pathlib.Path(__file__).resolve().parent.parent
LISTE = K / "data/paketler.json"
PERDELER = (1, 2, 3, 4, 5, 6)  # 1: 1. perdenin ikinci yarısı (mezarlık, zindan, ilk arena). Ana paket 0: kasaba ve Mezarlık Yolu (MAP_009 `paket`: 0). 5: 4. perdenin ikinci yarısı (ocak, kule, son arena); haritanın `paket` alanı perdesinden ayırır. 6: ek boss BOS_006 (MAP_031)
# Yalnız ileri perdenin mekaniği ve canavarı çalan sesler (data/ses_olaylari.json olayla bağlar, haritadan ulaşılmaz).
SES_PERDE = {n: 1 for n in (11, 366, 367, *range(42, 46), 47, 48, *range(52, 56))} | {n: 2 for n in (*range(121, 127), *range(136, 148),)} | {n: 3 for n in (*range(127, 136), *range(171, 183), 377, 378)} | {n: 4 for n in (*range(195, 203), *range(223, 237), *range(251, 257),)} | {n: 5 for n in (*range(203, 211), *range(237, 251), *range(320, 340))} | {n: 6 for n in range(340, 360)}  # 320-339 Ayıklama Makinesi, 340-359 Adressiz Ev
# Yalnız bir kahramanın olaylarında çalan sesler (tests/bolum_paket.gd denetler).
SES_KAHRAMAN = {2: range(156, 171), 3: range(183, 195), 4: range(211, 223), 5: range(257, 269)}
KAHRAMAN = 100  # Paket numarası: bu + sınıfın sırası
KIMLIK = re.compile(r"(?:CHR|ENM|BOS|WPN|SKL|ITM|AFX|TRP|MDL|SFX|MUS|NPC|QST|SET)_\d{3}")


def oku(p: pathlib.Path) -> dict:
    return json.loads(p.read_text(encoding="utf-8")) if p.exists() else {}


def cikar() -> dict:
    veri = {}
    for kok in ("data_taslak", "data"):  # Aynı kimlik ikisinde de varsa oyundaki geçerlidir.
        for p in sorted((K / kok).glob("*/*_[0-9][0-9][0-9].json")):
            if p.parent.name != "konaklar":
                veri[p.stem] = oku(p)
    gorunum = oku(K / "data_taslak/gorunum_ek.json") | oku(K / "data/gorunum.json")
    sesler = oku(K / "data/ses_olaylari.json").get("bolgeler", {})
    atlas = dict(re.findall(r'"(MDL_\d{3})": "(\w+)"', (K / "game/scripts/map/models.gd").read_text(encoding="utf-8")))

    def yuru(ilk) -> set:
        gorulen, sira = set(), list(ilk)
        while sira:
            i = sira.pop()
            if i in gorulen:
                continue
            gorulen.add(i)
            # Bilgi alanları (sahip, eşyayı bırakan boss) ve kahramanın gelecekteki işi bağ sayılmaz.
            d = {a: b for a, b in veri.get(i, {}).items() if a not in ("sahip", "id", "yalniz_boss")}
            sira += KIMLIK.findall(json.dumps(d))
        return gorulen

    def haritanin(i: str) -> list:
        d = veri[i]
        look = d.get("gorunum", "")
        return KIMLIK.findall(json.dumps([d, gorunum.get(look, {}), sesler.get(look, {})]))

    # Ana paket: ilk bölge, kasaba, kahraman ve herkesin kullandığı.
    kok = KIMLIK.findall(json.dumps([oku(K / "data/kasaba.json"), gorunum["kasaba"], sesler.get("kasaba", {}), sesler.get("varsayilan", {})]))
    kok += [i for i, d in veri.items() if i[:3] in ("CHR", "WPN", "SKL", "ITM", "SET") or (i[:3] == "NPC" and not d.get("harita"))]
    for p in (K / "game/scripts").rglob("*.gd"):
        if p.name not in ("models.gd", "remains.gd", "pose_bank.gd") and not p.name.startswith(("tales_", "life_")):  # remains.gd ve pose_bank.gd yalnız ad sayar, model istemez. tales_ ve life_ yalnız kendi perdesinin haritasında kurulur; paket o zaman inmiştir.
            kok += re.findall(r'"(MDL_\d{3})', p.read_text(encoding="utf-8"))
    haritalar = {i: int(d.get("paket", d.get("perde", 1))) for i, d in veri.items() if i.startswith("MAP")}
    for i, n in haritalar.items():
        if n < 1:
            kok += haritanin(i)
    ana = yuru(kok)
    perde = {}
    for n in PERDELER:
        ilk = [x for i, m in haritalar.items() if m == n for x in haritanin(i)]
        ilk += [i for i, d in veri.items() if i[:3] == "NPC" and haritalar.get(d.get("harita"), 0) == n]
        perde[n] = {i for i in yuru(ilk) if i[:3] in ("MDL", "MUS")} - ana
    # Hiçbir haritadan ulaşılmayan boyalı takım, sahibinin perdesinindir.
    for i in atlas:
        n = haritalar.get(veri.get(i, {}).get("sahip"), 0)
        if n > 0 and i not in ana and not any(i in s for s in perde.values()):
            perde[n].add(i)

    for n, p in SES_PERDE.items():
        perde[p].add(f"SFX_{n:03d}")

    def dosyalar(i: str) -> list:
        if i[:3] == "SFX":  # Çeşitleriyle: SFX_121.ogg, SFX_121_2.ogg...
            return sorted(str(p.relative_to(K)) for p in (K / "assets/audio").glob(f"{i}*.ogg"))
        ad = [veri.get(i, {}).get("dosya", ""), f"assets/models/{i}_sade.glb"]  # Sade takım (tools/blender/sade.py) asılıyla iner.
        if i in atlas:
            ad += [f"assets/textures/{atlas[i]}_renk.jpg", f"assets/textures/{atlas[i]}_kabartma.png"]
        return [a for a in ad if a and (K / a).exists()]

    ev = {}  # kimlik -> paketi; diskte henüz dosyası olmayan sayılmaz
    for n in PERDELER:
        for i in perde[n]:
            if dosyalar(i):
                ev.setdefault(i, n)
    kahraman = {}
    for i in sorted(veri):
        n = int(i[4:]) if i[:3] == "CHR" else 0
        if n < 2 or not (K / f"data/characters/{i}.json").exists():
            continue
        dosya = [a for m in sorted(atlas) if veri.get(m, {}).get("sahip") == i for a in dosyalar(m)] + [f"assets/arayuz/kahraman_{i}.webp"]
        dosya += [a for s in SES_KAHRAMAN.get(n, ()) for a in dosyalar(f"SFX_{s}")]
        kahraman[str(KAHRAMAN + n)] = {"gerek": [KAHRAMAN + n], "dosya": [a for a in dosya if (K / a).exists()]}
    ek = {5: sorted(str(p.relative_to(K)) for p in (K / "assets/arayuz").glob("son_*.webp")) + dosyalar("MUS_017")}  # Son ekranının resimleri ve ezgisi: haritadan ulaşılmaz.
    # Ortak atlas ilk geçtiği paketindir; sonraki paket onu `gerek` ile ister. Ana paketteki modelin atlası ana pakettedir (0): başka paketteki model onu paylaşsa da taşınmaz.
    ilk, cikti = {a: 0 for i in sorted(ana) if i[:3] == "MDL" for a in dosyalar(i)}, {}
    for n in PERDELER:
        dosya = list(dict.fromkeys(a for i in sorted(ev) if ev[i] == n for a in dosyalar(i))) + ek.get(n, [])
        cikti[str(n)] = {"gerek": sorted({ev[i] for i in perde[n] if i in ev} | {ilk.setdefault(a, n) for a in dosya} - {0}), "dosya": [a for a in dosya if ilk.setdefault(a, n) == n]}
    return cikti | kahraman


# ================= Paket dosyası (Godot PCK, sürüm 3 ve 4; dizin sonda, dosya yerleri file_base'e göredir)
def pck_oku(b: bytes) -> list[dict]:
    surum = struct.unpack_from("<I", b, 4)[0]
    if b[:4] != b"GDPC" or surum < 3:
        sys.exit(f"tanınmayan pck (sürüm {surum})")
    bayrak, taban, yer = struct.unpack_from("<IQQ", b, 20)
    if bayrak & 1:
        sys.exit("şifreli pck bölünmez")
    adet = struct.unpack_from("<I", b, yer)[0]
    yer += 4
    liste = []
    for _ in range(adet):
        n = struct.unpack_from("<I", b, yer)[0]
        ad = b[yer + 4:yer + 4 + n]
        yer += 4 + n
        bas, boy = struct.unpack_from("<QQ", b, yer)
        liste.append({"ham": ad, "ad": ad.rstrip(b"\0").decode(), "b": b[taban + bas:taban + bas + boy], "md5": b[yer + 16:yer + 32], "bayrak": b[yer + 32:yer + 36]})
        if hashlib.md5(liste[-1]["b"]).digest() != liste[-1]["md5"]:
            sys.exit(f"{liste[-1]['ad']}: özeti tutmuyor, pck biçimi değişmiş olabilir")
        yer += 36
    return liste


def pck_yaz(bas: bytes, liste: list[dict]) -> bytes:
    """`bas`: asıl paketin ilk 112 baytı (sürüm bilgisi). Dosyalar 32 bayta hizalanır."""
    taban = 128
    govde, dizin = bytearray(), bytearray(struct.pack("<I", len(liste)))
    for d in liste:
        govde += b"\0" * (-len(govde) % 32)
        dizin += struct.pack("<I", len(d["ham"])) + d["ham"] + struct.pack("<QQ", len(govde), len(d["b"])) + d["md5"] + d["bayrak"]
        govde += d["b"]
    govde += b"\0" * (-len(govde) % 32)
    ust = bytearray(bas[:112])
    struct.pack_into("<IQQ", ust, 20, struct.unpack_from("<I", bas, 20)[0] | 2, taban, taban + len(govde))
    return bytes(ust) + b"\0" * (taban - 112) + bytes(govde) + bytes(dizin)


def ayir(yol: pathlib.Path) -> None:
    b = yol.read_bytes()
    dosyalar = pck_oku(b)
    icerik = {d["ad"].removeprefix("res://"): d for d in dosyalar}
    kalan = dict(icerik)
    for n, paket in oku(LISTE).items():
        parca = []
        for ad in paket["dosya"]:
            # Kaynağın kendisi pakete girmez: .import dosyası ve gösterdiği işlenmiş hâl girer.
            yon = kalan.pop(ad + ".import", None) or sys.exit(f"{ad}: pakette yok")
            parca.append(yon)
            for asil in sorted(set(re.findall(r"res://(\.godot/imported/[^\"]+)", yon["b"].decode()))):
                if asil in kalan:
                    parca.append(kalan.pop(asil))
        if not parca:
            continue
        yeni = pck_yaz(b, parca)
        (yol.parent / f"paket_{n}.pck").write_bytes(yeni)
        print(f"PAKET {n}: {len(parca)} dosya, {len(yeni) / 1e6:.1f} MB")
    yeni = pck_yaz(b, list(kalan.values()))
    yol.write_bytes(yeni)
    print(f"ANA PAKET: {len(kalan)} dosya, {len(b) / 1e6:.1f} -> {len(yeni) / 1e6:.1f} MB")


def main() -> int:
    if "--ayir" in sys.argv:
        ayir(pathlib.Path(sys.argv[sys.argv.index("--ayir") + 1]))
        return 0
    yeni = json.dumps(cikar(), ensure_ascii=False, indent=1) + "\n"
    if "--denetle" in sys.argv:
        if not LISTE.exists() or LISTE.read_text(encoding="utf-8") != yeni:
            print("PAKET LİSTESİ ESKİ: python3 tools/paketler.py çalıştır")
            return 1
        print("PAKET LİSTESİ TAMAM")
        return 0
    LISTE.write_text(yeni, encoding="utf-8")
    print("\n".join(f"paket {n}: gerek {d['gerek']}, {len(d['dosya'])} dosya" for n, d in json.loads(yeni).items()))
    return 0


if __name__ == "__main__":
    sys.exit(main())
