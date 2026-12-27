#!/usr/bin/env python3
"""Bir .pck içindekileri türüne göre toplar, en büyük on dosyayı yazar: python3 tools/web/pck_liste.py index.pck"""
import collections
import struct
import sys


def oku(b: bytes) -> list[tuple[str, int]]:
    """Godot 4 paket dizini (sürüm 2 ve 3): [(yol, bayt)]."""
    if b[:4] != b"GDPC":
        sys.exit("pck değil")
    surum = struct.unpack_from("<I", b, 4)[0]
    yer = struct.unpack_from("<Q", b, 32)[0] if surum >= 3 else 96
    adet = struct.unpack_from("<I", b, yer)[0]
    yer += 4
    liste = []
    for _ in range(adet):
        n = struct.unpack_from("<I", b, yer)[0]
        ad = b[yer + 4:yer + 4 + n].rstrip(b"\0").decode()
        yer += 4 + n
        liste.append((ad, struct.unpack_from("<Q", b, yer + 8)[0]))
        yer += 36
    return liste


def tur(ad: str) -> str:
    if ".ctex" in ad:
        t = "kabartma" if "_kabartma." in ad else "boya" if "_renk." in ad else "düz"
        return f"doku {t}" + next((f" ({f}) WEB AYARI YOK" for f in ("s3tc", "etc2") if f".{f}." in ad), "")
    for uzanti, t in {".scn": "model", ".oggvorbisstr": "ses", ".sample": "ses", ".gdc": "betik", ".gd": "betik", ".json": "veri"}.items():
        if ad.endswith(uzanti):
            return t
    return "diğer"


def main() -> None:
    liste = oku(open(sys.argv[1], "rb").read())
    top = collections.Counter()
    for ad, n in liste:
        top[tur(ad)] += n
    for t, n in top.most_common():
        print(f"  {t:28}{n / 1e6:7.2f} MB")
    print("  En büyükler:", ", ".join(f"{ad.rsplit('/', 1)[-1].split('-')[0]} {n / 1e6:.1f}" for ad, n in sorted(liste, key=lambda x: -x[1])[:10]))


if __name__ == "__main__":
    main()
