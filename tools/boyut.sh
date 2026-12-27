#!/usr/bin/env bash
# Web indirmesi büyürse derlemeyi kırar: bash tools/boyut.sh [klasör]. Kullanıcı telefondan, yavaş bağlantıyla dener.
# Aşınca önce en büyük dosyalara bak (liste aşağıda basılır); sınırı ancak bilerek yükselt.
set -euo pipefail
cd "$(dirname "$0")/.."
SINIR_MB=20 # index.pck için üst sınır (motorun ~10 MB'ı ayrı: toplam 30).
D="${1:-build/web}"
B=$(stat -c %s "$D/index.pck"); W=$(stat -c %s "$D/index.wasm.bin" 2>/dev/null || echo 0)
echo "BOYUT: pck $((B / 1000000)) MB (sınır $SINIR_MB) · motor $((W / 1000000)) MB · toplam $(((B + W) / 1000000)) MB"
python3 tools/web/pck_liste.py "$D/index.pck"
if [ "$B" -gt $((SINIR_MB * 1000000)) ]; then echo "HATA: web paketi $SINIR_MB MB sınırını aştı"; exit 1; fi
