#!/usr/bin/env python3
"""Açılış ekranının resmi: tools/kapak.gd'nin kare görüntüsünü karartır, feneri tek ışık kaynağı yapar.

  python3 tools/web/kapak.py /tmp/k.png 0.402 0.455     (fenerin resimdeki yeri, 0-1)
Çıktı tools/web/kapak.webp. Yer değişirse kabuk.html'deki --fx / --fy de değişir.
"""
import pathlib
import sys

from PIL import Image, ImageChops, ImageFilter

BOY = 1000


def isik(x: float, y: float, yaricap: float, us: float) -> Image.Image:
    """Fener çevresinde 255, uzaklaştıkça sönen maske (yarım boyda hesaplanır)."""
    n = 250
    m = Image.new("L", (n, n))
    m.putdata([int(255 * max(0.0, 1 - (((i % n) / n - x) ** 2 + ((i // n) / n - y) ** 2) ** 0.5 / yaricap) ** us) for i in range(n * n)])
    return m.resize((BOY, BOY), Image.BICUBIC)


def main() -> None:
    x, y = float(sys.argv[2]), float(sys.argv[3])
    im = Image.open(sys.argv[1]).convert("RGB").resize((BOY, BOY), Image.LANCZOS)
    # Fırça izi: küçük pürüzler erir, kenarlar kalır (dosya da küçülür).
    im = Image.blend(im, im.filter(ImageFilter.ModeFilter(5)), 0.55)
    gece = ImageChops.multiply(im, Image.new("RGB", im.size, (58, 66, 104)))
    sicak = ImageChops.multiply(im, Image.new("RGB", im.size, (255, 214, 164)))
    im = Image.composite(sicak, gece, isik(x, y, 0.62, 1.25))
    # Ufuk karanlığa karışır: ay ve uzak kuleler yalnız sezilir.
    ust = Image.new("L", (1, 100))
    ust.putdata([int(255 * min(1.0, 0.25 + k / 42)) for k in range(100)])
    im = ImageChops.multiply(im, Image.merge("RGB", [ust.resize(im.size)] * 3))
    hale = Image.merge("RGB", [isik(x, y, 0.2, 2.2).point(lambda v, k=k: int(v * k)) for k in (0.6, 0.36, 0.14)])
    im = ImageChops.screen(im, hale)
    hedef = pathlib.Path(__file__).with_name("kapak.webp")
    im.save(hedef, quality=74, method=6)
    im.save("/tmp/kapak_onizleme.png")
    print(hedef, hedef.stat().st_size)


if __name__ == "__main__":
    main()
