#!/usr/bin/env python3
"""Doku içe aktarma ayarlarının tek kaynağı (GDD 11, "Web açılışı").

  python3 tools/doku_ayar.py             bilgisayar ayarı: assets/textures altındaki .import dosyalarını düzeltir
  python3 tools/doku_ayar.py --denetle   değiştirmez; ayarı bozuk doku varsa hata verir
  python3 tools/doku_ayar.py --web KLASOR   web ayarı: yalnız derlemenin geçici kopyasında (tools/build.sh)

Tür, dosya adının sonundan anlaşılır: `_renk` boya, `_kabartma` kabartma (normal) haritası; kalanı düz resim.
Yeni doku: resmi koy, `godot --headless --import`, bu betik, yeniden `--import`. Kaç kez çalışırsa çalışsın sonuç aynıdır.
"""
import pathlib
import re
import sys

ORTAK = {"mipmaps/generate": "true", "roughness/mode": "0", "detect_3d/compress_to": "1"}
# Bilgisayar ve Android: ekran kartının kendi sıkışık biçimi (az bellek, anında yüklenir).
BILGISAYAR = {
    "renk": {"compress/mode": "2", "compress/high_quality": "false", "compress/normal_map": "2", "process/size_limit": "0"},
    "kabartma": {"compress/mode": "2", "compress/high_quality": "false", "compress/normal_map": "1", "process/size_limit": "0"},
}
# Web: kayıplı WebP. İndirme onda birine iner; açılınca ekran kartında sıkışmamış durur,
# bu yüzden kabartma yarı boydadır (oyun kamerasında fark görünmez, bellek dörtte bire iner).
WEB = {
    "renk": {"compress/mode": "1", "compress/lossy_quality": "0.8", "detect_3d/compress_to": "0"},
    "kabartma": {"compress/mode": "1", "compress/lossy_quality": "0.8", "detect_3d/compress_to": "0"},
    "duz": {"compress/mode": "1", "compress/lossy_quality": "0.85", "detect_3d/compress_to": "0"},
}


def tur(ad: str) -> str:
    govde = ad.rsplit(".", 1)[0]
    return next((t for t in ("renk", "kabartma") if govde.endswith("_" + t)), "duz")


def genislik(resim: pathlib.Path) -> int:
    """PNG ve JPG genişliği (ek kitaplık istemez); bilinmiyorsa 0."""
    b = resim.read_bytes()
    if b[:8] == b"\x89PNG\r\n\x1a\n":
        return int.from_bytes(b[16:20], "big")
    i = 2
    while b[:2] == b"\xff\xd8" and i + 9 < len(b):
        if 0xC0 <= b[i + 1] <= 0xCF and b[i + 1] not in (0xC4, 0xC8, 0xCC):
            return int.from_bytes(b[i + 7:i + 9], "big")
        i += 2 + int.from_bytes(b[i + 2:i + 4], "big")
    return 0


def uygula(metin: str, ayar: dict) -> str:
    for ad, deger in ayar.items():
        satir = f"{ad}={deger}"
        metin, n = re.subn(rf"^{re.escape(ad)}=.*$", satir, metin, flags=re.M)
        if not n:
            metin = metin.rstrip("\n") + f"\n{satir}\n"
    return metin


def main() -> int:
    web = "--web" in sys.argv
    denetle = "--denetle" in sys.argv
    kok = pathlib.Path(sys.argv[sys.argv.index("--web") + 1]) if web else pathlib.Path(__file__).resolve().parent.parent
    degisen = []
    for dosya in sorted((kok / "assets/textures").rglob("*.import")):
        resim = dosya.with_suffix("")
        metin = dosya.read_text()
        if 'importer="texture"' not in metin or not resim.exists():
            continue
        t = tur(resim.name)
        if web:
            # Düz resimlerden yalnız ekran kartı biçiminde olanlar küçülür; arayüz resimleri kendi ayarında kalır.
            if t == "duz" and "compress/mode=2" not in metin:
                continue
            ayar = dict(WEB[t])
            if t == "kabartma":
                ayar["process/size_limit"] = str(max(genislik(resim) // 2, 256))
        elif t == "duz":
            continue
        else:
            ayar = ORTAK | BILGISAYAR[t]
        yeni = uygula(metin, ayar)
        if yeni != metin:
            degisen.append(resim.name)
            if not denetle:
                dosya.write_text(yeni)
    if web:
        # Gölge ağı yalnız gölge çizimini hızlandıran ikinci bir kopyadır: web paketinde model boyunun üçte biri.
        for dosya in sorted((kok / "assets/models").rglob("*.glb.import")):
            metin = dosya.read_text()
            yeni = uygula(metin, {"meshes/create_shadow_meshes": "false"})
            if yeni != metin:
                degisen.append(dosya.name[:-7])
                dosya.write_text(yeni)
    print(f"DOKU AYARI: {len(degisen)} dosya {'bozuk' if denetle else 'düzeltildi'}", *degisen)
    return 1 if denetle and degisen else 0


if __name__ == "__main__":
    sys.exit(main())
