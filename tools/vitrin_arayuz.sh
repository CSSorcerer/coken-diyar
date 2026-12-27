#!/usr/bin/env bash
# Arayüz ekranlarının resimleri: bash tools/vitrin_arayuz.sh hepsi /tmp/ekran [dokun] [tr] [MAP_001]; en-boy: OLCU=1600x720
cd "$(dirname "$0")/.."
H=$(mktemp -d); trap 'rm -rf "$H"' EXIT; mkdir -p "$2"; O=${OLCU:-1280x720}
XDG_DATA_HOME="$H" timeout 300 xvfb-run -a -s "-screen 0 ${O}x24" godot --audio-driver Dummy --rendering-driver opengl3 --resolution "$O" --fixed-fps 60 \
  --quit-after 3000 --script tools/vitrin_arayuz.gd -- "$@" 2>&1 | grep -E "^VITRIN|ERROR|error|at: " | grep -v "ObjectDB\|leaked" | uniq -c | head -40
