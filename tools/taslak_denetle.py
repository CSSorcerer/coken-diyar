#!/usr/bin/env python3
"""data_taslak/ denetimi: kimlik, başvuru, metin, alan sözleşmesi, harita bütünlüğü. Taslak data/ya taşındıkça küçülür."""
import csv,json,pathlib,random,re,sys
K=pathlib.Path(__file__).resolve().parent.parent;T=K/"data_taslak";err=[]
reg=json.loads((K/"data/id_registry.json").read_text(encoding="utf-8"))
PAT=re.compile(r"(CHR|ENM|BOS|WPN|SKL|ITM|AFX|TRP|MAP|ROM|MDL|NPC|QST|SET)_\d{3}")
metin=[r for y in (K/"localization/metin.csv",T/"metin_ek.csv") for r in list(csv.reader(y.open(encoding="utf-8")))[1:]]
keys=[r[0] for r in metin]
if len(keys)!=len(set(keys)):err.append("metin anahtarı iki kez: "+str({k for k in keys if keys.count(k)>1}))
for r in metin:
    if len(r)!=2 or not all(r):err.append(f"eksik metin: {r}")
def oku(tur,i):
    f=T/tur/f"{i}.json"
    return json.loads((f if f.exists() else K/"data"/tur/f"{i}.json").read_text(encoding="utf-8"))
def deger(x):
    if isinstance(x,str):yield x
    elif isinstance(x,(dict,list)):
        for v in (x.values() if isinstance(x,dict) else x):yield from deger(v)
D={}
for f in sorted(T.glob("*/*.json")):
    d=json.loads(f.read_text(encoding="utf-8"))
    if f.parent.name=="konaklar":
        if len(d["izgara"])!=12 or any(len(r)!=12 for r in d["izgara"]):err.append(f"{f.name}: konak 12x12 değil")
        continue
    i=d["id"];D[i]=d
    if i!=f.stem:err.append(f"{f.name}: id farklı")
    if reg.get(i,{}).get("status")!="planned":err.append(f"{i}: kayıtta planned değil (data/ya taşındıysa taslağı sil)")
    if i[:3] in("CHR","ENM","BOS","WPN","SKL","TRP","MAP","QST","NPC") and i+"_NAME" not in keys:err.append(f"{i}: adı yok")
    if i[:3] in("SKL","QST") and i+"_DESC" not in keys:err.append(f"{i}: açıklaması yok")
    for s in deger(d):
        if PAT.fullmatch(s) and s not in reg:err.append(f"{i}: bilinmeyen {s}")
SART={"mermi":["hasar","hiz","menzil"],"zincir":["hasar","adet","menzil","sicrama_m"],"nova":["hasar","yaricap"],"alan":["yaricap"],"kapan":["hasar","en_cok_kurulu","yaricap","sure"],"taret":["hasar","en_cok_kurulu","sure"],
 "yoldas":["birim","adet","can"],"guclen":["sure"],"aura":["sure","yaricap"],"atil":["mesafe","hiz","genislik"],"isinlan":["menzil","yaricap"],"kanal":["hasar","menzil","sure","genislik"],"isaret":["menzil","yaricap","etki"]}
ETKI={"yanik","bagli","donma","zehir","sersem","korku","kanama","isaret","yavas"}
STAT={"hasar","hiz","can","mana","bekleme","savunma","sans","blok","oldurme_can","ates_yuzde","buz_yuzde","cagri_hasar","cagri_adet","tuzak_hasar","etki_sure","mana_dolum","kacinma"}
def etkiler(x):
    if isinstance(x,dict):
        for k,v in x.items():
            if k in("etki","iz_etki","mermi_etki") and isinstance(v,dict):yield from v
            yield from etkiler(v)
    elif isinstance(x,list):
        for v in x:yield from etkiler(v)
for i,d in D.items():
    for e in etkiler(d):
        if e not in ETKI:err.append(f"{i}: bilinmeyen etki {e}")
    if i.startswith("SKL"):
        if d["tur"]=="pasif":
            if d["stat"] not in STAT:err.append(f"{i}: stat {d['stat']}")
        else:
            for a in SART.get(d["davranis"],["?"+d["davranis"]]):
                if a not in d:err.append(f"{i}: {a} yok")
        o=D.get(d.get("on_kosul"))
        if o and (o["sinif"]!=d["sinif"] or o["agac"]!=d["agac"] or o["gerekli_seviye"]>d["gerekli_seviye"]):err.append(f"{i}: ön koşul uymuyor")
        for s in d.get("sinerji",{}):
            if oku("skills",s)["sinif"]!=d["sinif"]:err.append(f"{i}: sinerji başka sınıftan")
    if i.startswith("BOS"):
        kl=oku("models",d["model"])["klipler"]
        for h in d["hamleler"]:
            if h["klip"] not in kl:err.append(f"{i}: {h['klip']} klibi modelde yok")
            if h["evre"]>len(d["evre_esikleri"])+1:err.append(f"{i}: evre fazla")
    if i.startswith("ENM"):
        for n in range(1,d.get("adlar",0)+1):
            if f"{i}_TITLE_{n}" not in keys:err.append(f"{i}: {n}. adı yok")
        kl=oku("models",d["model"])["klipler"]
        for h in [h["klip"] for h in d.get("hamleler",[])]+list(d.get("model_klip",{}).values()):
            if h not in kl:err.append(f"{i}: {h} klibi modelde yok")
# Haritalar: tohumla dizilir, tek parça kalır (map_builder.gd ile aynı kural).
def cevir(g,t,a):
    for _ in range(t):g=["".join(g[len(g)-1-x][y] for x in range(len(g))) for y in range(len(g))]
    return [r[::-1] for r in g] if a else g
def tek(rows):
    ok={(x,y) for y,r in enumerate(rows) for x,c in enumerate(r) if c in".T"};s=[next(iter(ok))];z=set(s)
    while s:
        x,y=s.pop()
        for q in((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
            if q in ok and q not in z:z.add(q);s.append(q)
    return z==ok
loda=lambda r:json.loads((K/"data/rooms"/f"{r}.json").read_text(encoding="utf-8"))["izgara"]
G=json.loads((T/"gorunum_ek.json").read_text(encoding="utf-8"));eski=json.loads((K/"data/gorunum.json").read_text(encoding="utf-8"));kul=set()
for i,d in D.items():
    if not i.startswith("MAP"):continue
    if d["gorunum"] not in G and d["gorunum"] not in eski:err.append(f"{i}: görünüm yok")
    if d["gorunum"] in kul:err.append(f"{i}: görünüm iki haritada")
    kul.add(d["gorunum"])
    if d.get("guvenli"):continue
    if "izgara" in d:
        if len({len(r) for r in d["izgara"]})!=1 or not tek(d["izgara"]):err.append(f"{i}: arena bozuk")
        continue
    w,h=d.get("boyut",[3,3]);m=d.get("merkez_oda");hav=[r for r in d["odalar"] if r!=m]
    if 2*len(hav)<w*h-bool(m):err.append(f"{i}: oda havuzu az")
    O={r:loda(r) for r in d["odalar"]}
    for t in range(60):
        rg=random.Random(t);p=list(hav);say={};rows=[]
        for ry in range(h):
            L=[]
            for rx in range(w):
                if m and rx==ry==1:L.append(O[m]);continue
                r=rg.choice(p);say[r]=say.get(r,0)+1
                if say[r]>=2:p.remove(r)
                L.append(cevir(O[r],rg.randrange(4),rg.random()<.5))
            rows+=["".join(q[y] for q in L) for y in range(12)]
        if not tek(rows):err.append(f"{i}: tohum {t} kopuk");break
print("\n".join(err[:40]) if err else f"Taslak tamam: {len(D)} veri, {len(metin)} metin satırı");sys.exit(bool(err))
