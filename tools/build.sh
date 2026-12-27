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
godot --headless --export-release Web build/web/index.html 2>&1 | tail -5
godot --headless --export-release Windows build/windows/CokenDiyar.exe 2>&1 | tail -5
test -s build/web/index.pck && test -s build/windows/CokenDiyar.exe && echo "DERLEME TAMAM"
