#!/usr/bin/env bash
# Godot'yu bulut oturumuna kurar. Kuruluysa hemen çıkar.
set -euo pipefail
V=4.7.2
if command -v godot >/dev/null && godot --version 2>/dev/null | grep -q "^$V"; then echo "Godot $V hazır"; exit 0; fi
T=$(mktemp -d)
curl -fsSL --retry 3 -o "$T/g.zip" "https://github.com/godotengine/godot/releases/download/$V-stable/Godot_v$V-stable_linux.x86_64.zip"
python3 -m zipfile -e "$T/g.zip" "$T"
DEST=/usr/local/bin; [ -w "$DEST" ] || { DEST="$HOME/.local/bin"; mkdir -p "$DEST"; }
install -m755 "$T/Godot_v$V-stable_linux.x86_64" "$DEST/godot"
rm -rf "$T"; echo "Kuruldu: $("$DEST/godot" --version)"
