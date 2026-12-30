#!/usr/bin/env bash
# Titreyen yüzey ve ekran kenarında belirme taraması (tools/titreme.gd): KALITE=0 bash tools/titreme.sh MAP_009,MAP_001 /tmp/klasor
B="${BOY:-800x360}"; P="${PROJE:-$(dirname "$0")/..}"; cd "$P"; mkdir -p "$2"; rm -f "$2"/*.png
H=$(mktemp -d); trap 'rm -rf "$H"' EXIT
XDG_DATA_HOME="$H" timeout "${SURE:-280}" xvfb-run -a -s "-screen 0 ${B}x24" godot --audio-driver Dummy --rendering-driver opengl3 --resolution "$B" --fixed-fps 60 \
  --script tools/titreme.gd -- "$@" 2>&1 | grep -E "^TITREME|SCRIPT ERROR"
