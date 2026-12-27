#!/usr/bin/env bash
# Yetenek, yeni canavar ve tuzak resimleri: bash tools/vitrin_yetenek.sh MAP_009 yetenek:SKL_030:5 /tmp/a.png 34,50,80 (sahneler: vitrin_yetenek.gd)
cd "$(dirname "$0")/.."
H=$(mktemp -d); trap 'rm -rf "$H"' EXIT
XDG_DATA_HOME="$H" timeout 110 xvfb-run -a -s "-screen 0 1280x720x24" godot --audio-driver Dummy --rendering-driver opengl3 --resolution 1280x720 --fixed-fps 60 \
  --quit-after 1500 --script tools/vitrin_yetenek.gd -- "$@" 2>&1 | tee /tmp/yetenek/son.log | grep -E "^VITRIN|SCRIPT ERROR|SHADER ERROR" | sort | uniq -c | sort -rn | head -12
