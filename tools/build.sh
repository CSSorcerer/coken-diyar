#!/usr/bin/env bash
# Web ve Windows derlemesi. Asıl yeri GitHub Actions; oturumda çalıştırma (1.3 GB indirir).
set -euo pipefail
cd "$(dirname "$0")/.."
V=4.7.2; D="$HOME/.local/share/godot/export_templates/$V.stable"
if [ ! -f "$D/android_release.apk" ]; then
  mkdir -p "$D"
  T="${TEMPLATES:-/tmp/templates.tpz}"
  [ -f "$T" ] || curl -fsSL --retry 3 -o "$T" "https://github.com/godotengine/godot/releases/download/$V-stable/Godot_v$V-stable_export_templates.tpz"
  unzip -qjo "$T" templates/version.txt templates/web_nothreads_release.zip templates/web_nothreads_debug.zip templates/windows_release_x86_64.exe templates/windows_debug_x86_64.exe templates/android_release.apk -d "$D"
fi
mkdir -p build/web build/windows; touch build/.gdignore
godot --headless --export-release Windows build/windows/CokenDiyar.exe 2>&1 | tail -5
# Web: dokular WebP olur (tools/doku_ayar.py --web). Ayar yalnız geçici kopyada değişir, depodaki .import'lar bilgisayarın kalır.
K="$(mktemp -d)"; trap 'rm -rf "$K"' EXIT
tar cf - --exclude=./.git --exclude=./.godot --exclude=./build . | tar xf - -C "$K"
python3 tools/doku_ayar.py --web "$K"
# İlk tur dokuları yeniden işler; motor bu turda ender olarak çöker (2027-01-01, çıkış 134). İkinci tur kaldığı yerden bitirir ve hatası derlemeyi kırar.
godot --headless --path "$K" --import 2>&1 | tail -3 || echo "İlk içe aktarma turu yarıda kaldı, ikincisi tamamlayacak"
godot --headless --path "$K" --import 2>&1 | tail -3
godot --headless --path "$K" --export-release Web "$PWD/build/web/index.html" 2>&1 | tail -5
python3 tools/paketler.py --ayir build/web/index.pck # 2-4. perdenin dosyaları ayrı pakete: oyunda sonra iner
python3 tools/web/bitir.py build/web
test -s build/web/index.pck && test -s build/windows/CokenDiyar.exe && echo "DERLEME TAMAM"
