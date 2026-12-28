#!/usr/bin/env python3
"""Web derlemesini yayına hazırlar: python3 tools/web/bitir.py build/web

- index.wasm.bin üretir (gzip; sunucu sıkıştırmasa da motor 40 MB yerine 10 MB iner).
- index.html içine dosyaların gerçek boyunu ve içerik özetini yazar: ilerleme çubuğu doğru sayar,
  tarayıcı deposu yeni sürümü özetinden tanır (bayat dosya kalmaz).
- Perde paketlerini (paket_2.pck...) aynı listeye `sonra` işaretiyle ekler.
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
    gz = gzip.compress(wasm, 9, mtime=0)
    (yer / "index.wasm.bin").write_bytes(gz)
    paket = {
        "index.wasm": {"b": len(gz), "h": ozet(gz), "gz": True, "ham": len(wasm), "hamh": ozet(wasm)},
        "index.pck": {"b": len(pck), "h": ozet(pck)},
    }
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
    print(f"WEB: pck {len(pck) / 1e6:.1f} MB + motor {len(gz) / 1e6:.1f} MB (ham {len(wasm) / 1e6:.1f}) + sayfa {len(html) / 1e3:.0f} KB" + "".join(f" · {ad} {p['b'] / 1e6:.1f} MB (sonra)" for ad, p in paket.items() if p.get("sonra")))


if __name__ == "__main__":
    main()
