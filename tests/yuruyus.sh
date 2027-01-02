#!/usr/bin/env bash
# Bütün sahneyi açan tam yürüyüşler (main.tscn), ikişer ikişer, her biri ayrı süreçte ve boş kayıtla: bash tests/yuruyus.sh [ad ...]
# Adsız: derlemede koşanlar. yol3, yol4, dokunus ve maymun burada yok, onları tests/run.gd zaten ayrı süreçte koşar.
cd "$(dirname "$0")/.." || exit 1
export D; D=$(mktemp -d); trap 'rm -rf "$D"' EXIT
[ $# -gt 0 ] || set -- boss2 boss4 son dunya eski degis bellek durus uyari tasima hikaye1 hikaye2 hikaye3 olum sonrasi giris pencere perde grafik boss3 boss5 boss6
bir() {
	mkdir -p "$D/$1"; local t=$SECONDS k=0
	XDG_DATA_HOME="$D/$1" timeout 300 godot --headless --fixed-fps 60 --script "tests/$1_oyun.gd" > "$D/$1.txt" 2>&1 || k=$?
	# Motor, betik açılmasa da 0 ile çıkabilir: betik hatası da kırar.
	grep -qE "SCRIPT ERROR|Parse Error|Failed to load script|Can't load script" "$D/$1.txt" && [ $k = 0 ] && k=99
	[ $k = 0 ] && { echo "GEÇTİ $1 ($((SECONDS - t)) sn)"; return 0; }
	echo "DÜŞTÜ $1 (çıkış $k)"; grep -vE "leaked at exit" "$D/$1.txt" | tail -40; return 1
}
export -f bir
printf '%s\n' "$@" | xargs -P 2 -I{} bash -c 'bir {}'
