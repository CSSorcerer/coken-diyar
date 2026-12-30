#!/usr/bin/env bash
# Görüntü taraması: KALITE=0 [BOY=1600x720] [CANAVAR=1] bash tools/gezinti.sh MAP_009,MAP_001 /tmp/klasor [0,0.5,k0,parca]
# Sonra: python3 tools/gezinti_tabaka.py /tmp/klasor /tmp/tabaka.png [sütun]
B="${BOY:-1600x720}"; P="${PROJE:-$(dirname "$0")/..}"; cd "$P"; mkdir -p "$2"; rm -f "$2"/*.png
H=$(mktemp -d); trap 'rm -rf "$H"' EXIT
XDG_DATA_HOME="$H" timeout "${SURE:-280}" xvfb-run -a -s "-screen 0 ${B}x24" godot --audio-driver Dummy --rendering-driver opengl3 --resolution "$B" --fixed-fps 60 \
  --script tools/gezinti.gd -- "$@" 2>&1 | grep -E "ERROR|WARNING" | sort | uniq -c | sort -rn | head -12
