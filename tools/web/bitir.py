#!/usr/bin/env python3
"""Web derlemesini yayına hazırlar: python3 tools/web/bitir.py build/web

- index.wasm.bin ve index.pck.bin üretir (gzip; sunucu sıkıştırmasa da motor 40 MB yerine 10 MB, ana paket 20 MB yerine 17 MB iner).
- index.html içine dosyaların gerçek boyunu ve içerik özetini yazar: ilerleme çubuğu doğru sayar,
  tarayıcı deposu yeni sürümü özetinden tanır (bayat dosya kalmaz).
- Perde paketlerini (paket_1.pck...) aynı listeye `sonra` işaretiyle ekler.
- Ses deneyini (ses_deney.js) sayfanın yanına koyar; yalnız ?ses=1 ile açılınca iner.
- Açılış resmini sayfanın içine gömer.
"""
import base64
import gzip
import hashlib
import json
import pathlib
import sys


def ozet(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()[:16]


def main() -> None:
    yer = pathlib.Path(sys.argv[1])
    pck, wasm = (yer / "index.pck").read_bytes(), (yer / "index.wasm").read_bytes()
    paket = {}
    for ad, ham in (("index.wasm", wasm), ("index.pck", pck)):
        gz = gzip.compress(ham, 9, mtime=0)
        (yer / (ad + ".bin")).write_bytes(gz)
        paket[ad] = {"b": len(gz), "h": ozet(gz), "gz": True, "ham": len(ham), "hamh": ozet(ham)}
    # Perde paketleri (tools/paketler.py --ayir): açılışta beklenmez, oyun içinden istenir.
    for p in sorted(yer.glob("paket_*.pck")):
        b = p.read_bytes()
        paket[p.name] = {"b": len(b), "h": ozet(b), "sonra": True}
    kapak = base64.b64encode(pathlib.Path(__file__).with_name("kapak.webp").read_bytes()).decode()
    html = (yer / "index.html").read_text()
    for eski, yeni in {
        "/*PAKET*/null": json.dumps(paket),
        "/*KAPAK*/": "data:image/webp;base64," + kapak,
        'src="index.js"': f'src="index.js?h={ozet((yer / "index.js").read_bytes())}"',
    }.items():
        if html.count(eski) != 1:
            sys.exit(f"index.html içinde '{eski}' bir kez olmalı ({html.count(eski)} bulundu)")
        html = html.replace(eski, yeni)
    (yer / "index.html").write_text(html)
    (yer / "ses_deney.js").write_bytes(pathlib.Path(__file__).with_name("ses_deney.js").read_bytes())
    print(f"WEB: pck {paket['index.pck']['b'] / 1e6:.1f} MB (ham {len(pck) / 1e6:.1f}) + motor {paket['index.wasm']['b'] / 1e6:.1f} MB (ham {len(wasm) / 1e6:.1f}) + sayfa {len(html) / 1e3:.0f} KB" + "".join(f" · {ad} {p['b'] / 1e6:.1f} MB (sonra)" for ad, p in paket.items() if p.get("sonra")))


if __name__ == "__main__":
    main()
