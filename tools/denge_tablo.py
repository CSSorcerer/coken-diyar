#!/usr/bin/env python3
"""tools/denge_tur.sh çıktısının tablosu: `python3 tools/denge_tablo.py <klasör> [<başka klasör> ...]`.
Hücre: kahraman başına tohumların ortalaması; son sütun hepsinin ortalaması ± aynı kahramanın tohumları arasındaki sapma. ✗n: n koşu 12 dakikada bitmedi."""
import collections, pathlib, re, statistics as st, sys
YOL = ["MAP_009","MAP_001","MAP_007","MAP_008","MAP_012","MAP_002","MAP_013","MAP_014","MAP_016","MAP_003","MAP_017","MAP_018","MAP_004","MAP_006","MAP_005","MAP_021"]
BOSS = {"MAP_008": "BOS_001", "MAP_014": "BOS_002", "MAP_018": "BOS_003", "MAP_021": "BOS_004"}
SATIR = re.compile(r"SEFER (\S+)\s+(CHR_\d+) (\S+)\s+(MAP_\d+)\s+(BİTMEDİ)?\s*sv\s*(\d+)-\s*(\d+)\s+([\d.]+) dk \(dövüş\s+([\d.]+)\) ölüm\s+(\d+) can %\s*(\d+) iksir\s+(\d+).*kalan (\d+)/(\d+)")
def oku(yer):
    out = collections.defaultdict(list)
    for f in sorted(pathlib.Path(yer).glob("*.txt")):
        for s in f.read_text().splitlines():
            m = SATIR.search(s)
            if m:
                z, k, a, h, bit, s0, s1, dk, dov, ol, can, ik, kal, ilk = m.groups()
                out[z, h, k].append({"dk": float(dk), "dov": float(dov), "olum": int(ol), "can": int(can), "bit": bool(bit), "sv": (int(s0), int(s1)), "oldu": max(int(ilk) - int(kal), 1)})
            elif not s.startswith("BOSS"):
                print("!", f.name, s.strip()[:150])
    return out
def ort(l): return sum(l) / len(l) if l else 0.0
def ic(v, z, h, kim, al): # Aynı kahramanın tohumları arasındaki sapma.
    l = [st.stdev([al(r) for r in v[z, h, k]]) for k in kim if len(v.get((z, h, k), [])) > 1]
    return ort(l)
def tablo(v, boss):
    kim = sorted({k for _, _, k in v})
    for z in ("normal", "kabus", "cehennem"):
        if not any(a == z and (h in BOSS) == boss for a, h, _ in v): continue
        print(f"\n**{z}, {'boss: dövüş dk / ölüm' if boss else 'bölge: dövüş dk / ölüm / kesilen başına sn'}**\n")
        print("| yer | " + " | ".join(kim) + " | hepsi ± sapma | koşu |\n|" + "---|" * (len(kim) + 3))
        for h in YOL:
            hepsi = [r for k in kim for r in v.get((z, h, k), [])]
            if (h in BOSS) != boss or not hepsi: continue
            hucre = []
            for k in kim:
                l = v.get((z, h, k), [])
                bit = sum(r["bit"] for r in l)
                hucre.append("-" if not l else f"{ort([r['dov'] for r in l]):.1f} / {ort([r['olum'] for r in l]):.1f}" + ("" if boss else f" / {ort([r['dov'] * 60 / r['oldu'] for r in l]):.1f}") + (f" ✗{bit}" if bit else ""))
            print(f"| {BOSS.get(h, h)} | " + " | ".join(hucre) + f" | {ort([r['dov'] for r in hepsi]):.1f} ± {ic(v, z, h, kim, lambda r: r['dov']):.1f} / {ort([r['olum'] for r in hepsi]):.1f} ± {ic(v, z, h, kim, lambda r: r['olum']):.1f} | {len(hepsi)} |")
for yer in sys.argv[1:]:
    print(f"\n## {yer}")
    v = oku(yer)
    tablo(v, True)
    tablo(v, False)
