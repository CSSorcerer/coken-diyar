#!/usr/bin/env bash
# Bütün sınamalar üç pay halinde yan yana; her pay ayrı ve boş kayıt klasörüyle koşar.
cd "$(dirname "$0")/.." || exit 1
d=$(mktemp -d); p=()
for i in 1 2 3; do
	mkdir -p "$d/$i"
	XDG_DATA_HOME="$d/$i" timeout 600 godot --headless --script tests/run.gd -- "$i/3" > "$d/$i.txt" 2>&1 & p+=($!)
done
k=0
XDG_DATA_HOME="$d/1" timeout 200 godot --headless --script tests/derlenir.gd > "$d/derlenir.txt" 2>&1 || k=1 # Her betik derleniyor mu?
grep -E "HATA|DERLENIR" "$d/derlenir.txt"
for i in 0 1 2; do wait "${p[$i]}" || k=1; done
grep -hE "^HATA|^  - |ERROR|SONUC" "$d"/[123].txt | sort | uniq -c | sort -rn | head -30
[ "$(cat "$d"/[123].txt | grep -c "SONUC: 0 hata")" = 3 ] || k=1
echo "sınama: $(cat "$d"/[123].txt | grep -cE "^(OK|HATA) ") tek, çıkış $k"
exit $k
