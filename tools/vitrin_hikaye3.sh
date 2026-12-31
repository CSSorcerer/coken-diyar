#!/usr/bin/env bash
# 3. ve 4. perdenin küçük hikâyelerinin resimleri: bash tools/vitrin_hikaye3.sh kartopu,lamba /tmp/x
cd "$(dirname "$0")/.."
H=$(mktemp -d); trap 'rm -rf "$H"' EXIT; mkdir -p "$2"
XDG_DATA_HOME="$H" timeout 500 xvfb-run -a -s "-screen 0 1280x720x24" godot --audio-driver Dummy --rendering-driver opengl3 --resolution 1280x720 --fixed-fps 60 \
  --quit-after 9000 --script tools/vitrin_hikaye3.gd -- "$@" 2>&1 | grep -E "^VITRIN|SCRIPT ERROR|SHADER ERROR|at: " | grep -v "cleanup\|clear (core\|Paged" | uniq -c | head -40
