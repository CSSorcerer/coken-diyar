#!/usr/bin/env bash
# Önbellek doluysa takılma görünmez: ilk açılışı ölçmek için başına MESA_SHADER_CACHE_DISABLE=true yaz.
# Açılış süresi ve takılma: bash tools/takilma.sh [kalite 0-2] [paket klasörü]. Klasör verilirse yalnız oradaki index.pck'ten açılır (proje dosyası yok),
# öteki paketler ancak ilk bölge oynandıktan sonra görünür: ana paketin tek başına yettiği böyle sınanır. YOL=MAP_009,MAP_001: yalnız o bölgeler.
cd "$(dirname "$0")/.."
H=$(mktemp -d); trap 'rm -rf "$H"' EXIT
BETIK="$PWD/tools/takilma.gd"; EK=(); [ -n "$2" ] && { cd "$H"; EK=(--main-pack "$2/index.pck"); }
PAKET="$2" XDG_DATA_HOME="$H" timeout 280 xvfb-run -a -s "-screen 0 1280x720x24" godot "${EK[@]}" --rendering-driver opengl3 --resolution 320x180 \
  --script "$BETIK" -- "${1:-0}" 2>&1 | grep -E "^(TAKILMA|TAMAM|HATA|HAZIR)|ERROR|SCRIPT" | sed '/^TAKILMA bitti/q' | awk '!g[$0]++' | head -60
