#!/usr/bin/env bash
# Görüntü bütçesini ölçer: bash tools/olcum.sh MAP_001 0 [/tmp/resim.png]   (AYRINTI=30: en çok üçgen tutan parçalar)
cd "$(dirname "$0")/.."
H=$(mktemp -d); trap 'rm -rf "$H"' EXIT
XDG_DATA_HOME="$H" timeout 70 xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 1280x720 --fixed-fps 60 \
  --quit-after 400 --script tools/olcum.gd -- "$@" 2>&1 | grep -E "^OLCUM|SCRIPT ERROR|SHADER ERROR" | awk '!g[$0]++' | head -${AYRINTI:-12}
