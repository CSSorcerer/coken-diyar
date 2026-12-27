#!/usr/bin/env bash
# Oyunu kendi kendine oynatıp sesini kaydeder: bash tools/ses/dene.sh /tmp/kayit.wav
cd "$(dirname "$0")/../.."
H=$(mktemp -d); trap 'rm -rf "$H"' EXIT
XDG_DATA_HOME="$H" timeout 170 godot --headless --audio-driver Dummy --max-fps 60 --script tools/ses/dene.gd -- "$@" 2>&1 | grep -E "^SES|SCRIPT ERROR|^ERROR|at: " | sort | uniq -c | sort -rn | head -30
