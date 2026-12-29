#!/usr/bin/env bash
# Oyun sonunun resimleri: bash tools/vitrin_sonrasi.sh kat3,karar3,raf:KOY /tmp/x [dokun] [tr]
cd "$(dirname "$0")/.."
H=$(mktemp -d); trap 'rm -rf "$H"' EXIT; mkdir -p "$2"
XDG_DATA_HOME="$H" timeout 200 xvfb-run -a -s "-screen 0 1280x720x24" godot --audio-driver Dummy --rendering-driver opengl3 --resolution 1280x720 --fixed-fps 60 \
  --quit-after 4000 --script tools/vitrin_sonrasi.gd -- "$@" 2>&1 | grep -E "^VITRIN|SCRIPT ERROR|SHADER ERROR|at: " | grep -v "cleanup\|clear (core\|Paged" | uniq -c | head -40
