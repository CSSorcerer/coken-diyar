#!/usr/bin/env python3
"""Kaba tempo tahmini: seviye ve gereken/olası hasar. Oyun denemesinin yerini tutmaz."""
import json,pathlib,sys
if sys.argv[1:2]==["ganimet"]: # Ganimet ve ekonomi: ayrı dosyada.
    import ganimet_sim;ganimet_sim.main(int(sys.argv[2]) if len(sys.argv)>2 else 60);sys.exit()
R=pathlib.Path(__file__).resolve().parent.parent/"data"
j=lambda p:json.loads((R/p).read_text(encoding="utf-8"))
b=j("denge.json");w=j("waves/WAV_001.json");E={f.stem:json.loads(f.read_text(encoding="utf-8")) for f in (R/"enemies").glob("*.json")}
W={f.stem:json.loads(f.read_text(encoding="utf-8")) for f in (R/"weapons").glob("*.json")}
def dps(i,l):
    d=dict(W[i])
    for k in d["seviyeler"][:l-1]:d.update(k)
    return d["hasar"]*d["adet"]/d.get("bekleme",d.get("vurus_araligi"))*(0.6 if i=="WPN_002" else 0.8)
xp=0;lv=1;sil={"WPN_001":1};mul=1.0;kart=0
for t in range(w["boss_sn"]):
    ev=[e for e in w["evreler"] if e["bas"]<=t][-1];T=sum(ev["agirlik"].values())
    ort=lambda k:sum(E[i][k]*a for i,a in ev["agirlik"].items())/T
    ger=ev["dogum_sn"]*ort("can")*(1+b["dusman_can_dakika"]*t/60)
    ola=sum(dps(i,l) for i,l in sil.items())*mul
    xp+=ev["dogum_sn"]*ort("tecrube")*.85*min(1,ola/ger)
    while xp>=b["seviye_taban"]+b["seviye_carpan"]*lv:
        xp-=b["seviye_taban"]+b["seviye_carpan"]*lv;lv+=1;kart+=1
        # ortalama oyuncu: 3 kartta 1 silah, 1 hasar, 1 diğer
        if kart%3==1:
            i=("WPN_002","WPN_003","WPN_001")[(kart//3)%3];sil[i]=min(5,sil.get(i,0)+1)
        elif kart%3==2:mul+=.15
    if t%60==0:print(f"{t//60:2} dk  seviye {lv:2}  gereken hasar/sn {ger:5.0f}  olası {ola:5.0f}  oran {ola/ger:.2f}")
bo=j("bosses/BOS_001.json")["can"];print(f"boss süresi ~{bo/ola:.0f} sn (kaçış hariç)")
