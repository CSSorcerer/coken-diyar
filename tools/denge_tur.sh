#!/usr/bin/env bash
# Denge turu: beş kahraman x üç zorluk, birbirinden bağımsız paylar halinde tools/denge_sefer.gd ile (GDD 14, 19).
# `bash tools/denge_tur.sh <sonuç klasörü (tam yol)> <tur|boss> "<tohumlar>" [zorluklar] [kahramanlar] [perdeler 0-3 ya da boss sıraları]`
#   tur : Normal tek zincirdir (0-15); Kâbus ve Cehennem perde perde, her perdeye beklenen kuşamla girer.
#   boss: yalnız boss arenaları (sıra 3 7 11 15), her biri beklenen kuşamla tek başına.
# IS=2: yan yana süreç. HIZLI=0: görünüş düğümleri de çalışır (denetim için). AGAC=fener: tek ağaç. KOK=<başka kopya>: aynı koşu başka bir sürümle. Biten pay yeniden koşmaz, yarım kalan baştan koşar; tablo: `python3 tools/denge_tablo.py <klasör>`.
KOK="${KOK:-$(cd "$(dirname "$0")/.." && pwd)}"
son="$1"; ne="$2"; tohum="$3"; zor="${4:-normal kabus cehennem}"; kim="${5:-1 2 3 4 5}"; yer="$6"
agac=("" fener safak soguk kurek saniye)
mkdir -p "$son"
pay() { # <kök> <son> <kahraman> <ağaç> <zorluk> <ilk> <son sıra> <tohum>
	local ad="$2/$8_$3_$4_$5_$6-$7"
	[ "$(grep -c ^SEFER "$ad.txt" 2>/dev/null)" = $(($7 - $6 + 1)) ] && return # Yarım pay baştan koşar.
	local dene
	for dene in 1 2; do # Motor açılışta seyrek çöker (iş parçacığı): bir kez daha denenir.
		mkdir -p "$ad.kayit/ev_$$_$dene"
		(cd "$1" && XDG_DATA_HOME="$ad.kayit/ev_$$_$dene" HIZLI="${HIZLI:-1}" KAHRAMAN="CHR_00$3" TOHUM="$8" SON="$ad.kayit" timeout 7000 godot --headless --fixed-fps 60 --script tools/denge_sefer.gd -- "$4" "$6" "$7" "$5") > "$ad.log" 2>&1
		grep -q ^SEFER "$ad.log" && break
	done
	grep -E "^SEFER|TAKILDI |İLERLEMİYOR|SCRIPT ERROR|^BOSS" "$ad.log" > "$ad.txt"
}
export -f pay
for t in $tohum; do for z in $zor; do for k in $kim; do
	a="${AGAC:-${agac[$k]}}"
	if [ "$ne" = boss ]; then
		for b in ${yer:-3 7 11 15}; do echo "$KOK $son $k $a $z $b $b $t"; done
	elif [ "$z" = normal ] && [ -z "$yer" ]; then
		echo "$KOK $son $k $a $z 0 15 $t"
	else
		for p in ${yer:-0 1 2 3}; do echo "$KOK $son $k $a $z $((p * 4)) $((p * 4 + 3)) $t"; done
	fi
done; done; done | xargs -P "${IS:-2}" -L 1 bash -c 'pay "$@"' _
