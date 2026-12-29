#!/usr/bin/env bash
# Web indirmesi büyürse derlemeyi kırar: bash tools/boyut.sh [klasör]. Kullanıcı telefondan, yavaş bağlantıyla dener.
# Aşınca önce en büyük dosyalara bak (liste aşağıda basılır); sınırı ancak bilerek yükselt.
set -euo pipefail
cd "$(dirname "$0")/.."
SINIR_MB=18 # Ana paketin inen (gzip) boyu için üst sınır; motorun ~10 MB'ı ayrı. T-F16: 25,3 -> 17 MB (1. perdenin ikinci yarısı paket_1'de, paket sıkışık iner).
D="${1:-build/web}"
B=$(stat -c %s "$D/index.pck.bin" 2>/dev/null || gzip -9 -c "$D/index.pck" | wc -c); W=$(stat -c %s "$D/index.wasm.bin" 2>/dev/null || echo 0)
echo "BOYUT: pck $((B / 1000000)) MB (sınır $SINIR_MB) · motor $((W / 1000000)) MB · toplam $(((B + W) / 1000000)) MB"
python3 tools/web/pck_liste.py "$D/index.pck"
PERDE_MB=12 # Perde ve kahraman paketi başına sınır (paket_2.pck, paket_102.pck...): oyun sürerken iner.
for P in "$D"/paket_*.pck; do
  [ -f "$P" ] || continue
  N=$(stat -c %s "$P"); echo "$(basename "$P"): $((N / 1000000)) MB (sınır $PERDE_MB)"; python3 tools/web/pck_liste.py "$P"
  if [ "$N" -gt $((PERDE_MB * 1000000)) ]; then echo "HATA: $(basename "$P") $PERDE_MB MB sınırını aştı"; exit 1; fi
done
if [ "$B" -gt $((SINIR_MB * 1000000)) ]; then echo "HATA: web paketi $SINIR_MB MB sınırını aştı"; exit 1; fi
