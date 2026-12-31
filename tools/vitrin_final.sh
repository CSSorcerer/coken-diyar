#!/usr/bin/env bash
# Final Notice eşyalarının resimleri: bash tools/vitrin_final.sh canta,ihtar,imza,adressiz,kapi,iade,sefer,yer,el /tmp/x
cd "$(dirname "$0")/.."
mkdir -p "$2"
for one in ${1//,/ }; do
  H=$(mktemp -d)
  XDG_DATA_HOME="$H" timeout 200 xvfb-run -a -s "-screen 0 1280x720x24" godot --audio-driver Dummy --rendering-driver opengl3 --resolution 1280x720 --fixed-fps 60 \
    --quit-after 2000 --script tools/vitrin_final.gd -- "$one" "$2" 2>&1 | grep -E "^VITRIN|SCRIPT ERROR|SHADER ERROR|at: .*res:" | uniq -c | head -8
  rm -rf "$H"
done
