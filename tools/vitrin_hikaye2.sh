#!/usr/bin/env bash
# 2. perdenin çevre hikâyelerinin resmi: bash tools/vitrin_hikaye2.sh MAP_002 LEVHA /tmp/levha 28,60,120
cd "$(dirname "$0")/.."
H=$(mktemp -d); trap 'rm -rf "$H"' EXIT
XDG_DATA_HOME="$H" timeout 170 xvfb-run -a -s "-screen 0 1280x720x24" godot --audio-driver Dummy --rendering-driver opengl3 --resolution 1280x720 --fixed-fps 60 \
  --quit-after 3000 --script tools/vitrin_hikaye2.gd -- "$@" 2>&1 | grep -E "^RESIM|^HIKAYE|SCRIPT ERROR|SHADER ERROR|Parse Error|   at:" | awk '!g[$0]++' | grep -v "^   at:.*\(drivers\|core\|platform\|servers\|scene\)" | head -14
