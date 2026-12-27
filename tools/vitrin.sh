#!/usr/bin/env bash
# Modellerin oyun içi resmi: bash tools/vitrin.sh MAP_009 sira /tmp/a.png [kare,kare]
cd "$(dirname "$0")/.."
H=$(mktemp -d); trap 'rm -rf "$H"' EXIT
XDG_DATA_HOME="$H" timeout 110 xvfb-run -a -s "-screen 0 1280x720x24" godot --audio-driver Dummy --rendering-driver opengl3 --resolution 1280x720 --fixed-fps 60 \
  --quit-after 1500 --script tools/vitrin.gd -- "$@" 2>&1 | grep -E "^VITRIN|SCRIPT ERROR|SHADER ERROR" | sort | uniq -c | sort -rn | head -12
