#!/usr/bin/env python3
"""Taslağı oyuna taşır: python3 tools/taslak_tasi.py ENM_010 MDL_073 [--metin ACT_2_ NPC_005_]
Dosyayı data_taslak/ -> data/ taşır, kaydı active yapar, metin satırlarını metin.csv'nin sonuna geçirir. Sonra validate_ids çalıştır."""
import csv,json,pathlib,sys
K=pathlib.Path(__file__).resolve().parent.parent;T=K/"data_taslak"
a=sys.argv[1:];n=a.index("--metin") if "--metin" in a else len(a)
ids,bas=a[:n],[i+"_" for i in a[:n]]+a[n+1:]
if not a:sys.exit(__doc__)
yol=K/"data/id_registry.json";reg=json.loads(yol.read_text(encoding="utf-8"))
for i in ids:
    f=next((q for q in T.glob(f"*/{i}.json") if q.parent.name!="konaklar"),None)
    if f is None:sys.exit(f"{i}: taslakta yok")
    if i.startswith("MDL") and not (K/json.loads(f.read_text(encoding="utf-8"))["dosya"]).exists():print(f"uyarı: {i} modelinin GLB dosyası henüz yok")
    h=K/"data"/f.parent.name/f.name;h.parent.mkdir(exist_ok=True);f.rename(h);reg[i]["status"]="active"
    p=T/"konaklar"/f"{i}.json" # Konağın planı haritanın kendi dosyasına girer.
    if p.exists():
        d,k=(json.loads(q.read_text(encoding="utf-8")) for q in (h,p));d.pop("plan",None);c=k.pop("cikis");k.pop("gorunum")
        h.write_text(json.dumps({**d,"cikis":c["harita"],"kapi":c["konum"],"kenar":"orman",**k},ensure_ascii=False,indent=1),encoding="utf-8");p.unlink()
yol.write_text(json.dumps(reg,ensure_ascii=False,indent=1),encoding="utf-8")
c=T/"metin_ek.csv";r=list(csv.reader(c.open(encoding="utf-8")))
al=[x for x in r[1:] if any(x[0].startswith(b) for b in bas)];kal=[x for x in r if x not in al]
m=K/"localization/metin.csv";eski=m.read_text(encoding="utf-8")
with m.open("a",encoding="utf-8",newline="") as f:
    if not eski.endswith("\n"):f.write("\n")
    csv.writer(f,lineterminator="\n").writerows(al)
with c.open("w",encoding="utf-8",newline="") as f:csv.writer(f,lineterminator="\n").writerows(kal)
print(f"{len(ids)} kimlik, {len(al)} metin satırı taşındı")
