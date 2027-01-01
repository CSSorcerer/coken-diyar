#!/usr/bin/env python3
"""Kimlik doğrulayıcı. --lock: yayınlanan kimlikleri kilitler."""
import json,re,sys,pathlib
R=pathlib.Path(__file__).resolve().parent.parent/"data"
PAT=re.compile(r"(CHR|ENM|BOS|WPN|SKL|UPG|ITM|AFX|TRP|MAP|ROM|MDL|SFX|MUS|WAV|NPC|QST|SET)_\d{3}")
err=[]
def pairs(p):
    d={}
    for k,v in p:
        if k in d: err.append(f"tekrar eden anahtar: {k}")
        d[k]=v
    return d
def load(f):
    try: return json.loads(f.read_text(encoding="utf-8"),object_pairs_hook=pairs)
    except Exception as e: err.append(f"{f.name}: okunamadı ({e})"); return {}
reg=load(R/"id_registry.json"); lock=load(R/"id_lock.json")
def strings(x):
    if isinstance(x,str): yield x
    elif isinstance(x,dict):
        for v in x.values(): yield from strings(v)
    elif isinstance(x,list):
        for v in x: yield from strings(v)
for i,e in reg.items():
    if not PAT.fullmatch(i): err.append(f"bozuk kimlik: {i}")
    if e.get("status") not in ("planned","active","deprecated"): err.append(f"{i}: geçersiz status")
files={}
for f in R.glob("*/*.json"):
    d=load(f); i=d.get("id")
    if i!=f.stem: err.append(f"{f.name}: id ile dosya adı farklı")
    if i in files: err.append(f"{i}: iki veri dosyası")
    files[i]=f
    if i not in reg: err.append(f"{i}: registry'de yok")
    elif reg[i]["status"]=="planned": err.append(f"{i}: dosyası var, status active olmalı")
    for s in strings(d):
        if PAT.fullmatch(s) and s not in reg: err.append(f"{f.name}: bilinmeyen başvuru {s}")
for i,e in reg.items():
    if e.get("status")=="active" and i not in files: err.append(f"{i}: active ama veri dosyası yok")
TUR=("fiziksel","isik","ates","buz","zehir") # Hasar türleri (skills/status.gd)
ETKI=load(R/"denge.json")["etki"]
STAT={"hasar","hiz","can","bekleme","toplama","alan","sans","yansitma","savunma","silah_hasari","mana","koli_hasar","koli_adet",
"mana_dolum","kritik","kritik_hasar","ates_hasar","buz_hasar","isik_hasar","zehir_hasar",*("direnc_"+t for t in TUR),"direnc_hepsi",
"can_calma","mana_calma","oldurme_can","can_dolum","altin_bulma","blok","toparlanma","atilma","yetenek_hasar","yetenek_bekleme","mermi_adet","delme",
"isik_yak","alindi","sicim","kis_yolu",
"ates_yuzde","buz_yuzde","cagri_hasar","cagri_adet","tuzak_hasar","etki_sure","kacinma"}
GUC={"patlayan_olu","zincir","her_ucuncu","durgun","son_gayret","hasat","kan_bedeli","donduran","solgun_cevre","blok_dalgasi","koli_yagmuru","son_nefes","mana_kalkani","altin_zirh","atilma_kolisi",
"fisilti","spor_adimi","okur_lamba","on_ikinci","yirmi_dort","onuncu","sicak_corba","duduk","emir","su_perdesi","ceyrek_kala","kara_zarf",
"son_ihtar","imza_bekler","adressiz","uc_kapi","geri_doner","son_sefer"}
for i,f in files.items():
    d=load(f); st=[d.get("stat"),(d.get("temel") or {}).get("stat"),*(d.get("sabit") or {}),*(d.get("ozellik") or {}),*(k for g in (d.get("yuvada") or {}).values() for k in g)]
    guc=[]
    if i[:3] in ("ITM","SET"): guc=[d["etki"]] if "tur" in (d.get("etki") or {}) else list((d.get("etki") or {}).values())
    else: # Yetenek, tuzak ve canavar: durum etkileri ve hasar türleri.
        for k in [*(d.get("etki") or {}),*((d.get("vurus") or {}).get("etki") or {}),*((d.get("mermi") or {}).get("etki") or {}),*(d.get("etki_direnc") or {})]:
            if k not in ETKI: err.append(f"{i}: bilinmeyen durum etkisi {k}")
        for k in (d.get("direnc") or {}):
            if k not in TUR: err.append(f"{i}: bilinmeyen hasar türü {k}")
    for g in guc:
        if g.get("tur") not in GUC: err.append(f"{i}: bilinmeyen özel güç {g}")
    if i.startswith("ITM") and not {"tur","renk","malzeme"}<=set(d.get("simge") or {}): err.append(f"{i}: simge ipucu eksik")
    if i.startswith("AFX") and (d.get("tur") not in("on","son") or not d.get("grup") or not d.get("yuvalar") or "seviye" not in d): err.append(f"{i}: ek alanı eksik")
    if i.startswith("SET"): st+=[k for b in d["bonus"].values() for k in b]
    for x in st:
        if x and x not in STAT: err.append(f"{i}: bilinmeyen stat {x}")
    for k in (d.get("agirlik") or {}):
        if k not in reg: err.append(f"{i}: bilinmeyen {k}")
    for ev in d.get("evreler",[]):
        for k in ev["agirlik"]:
            if k not in reg: err.append(f"{i}: bilinmeyen {k}")
    if i.startswith("ROM"):
        g=d["izgara"]
        if len(g)!=12 or any(len(r)!=12 for r in g): err.append(f"{i}: 12x12 değil"); continue
        if any(c not in ".#T_" for r in g for c in r): err.append(f"{i}: bilinmeyen simge")
        ok={(x,y) for y in range(12) for x in range(12) if g[y][x] in ".T"}
        if any(p not in ok for p in [(5,0),(6,0),(5,11),(6,11),(0,5),(0,6),(11,5),(11,6)]): err.append(f"{i}: kapı kapalı")
        st=[next(iter(ok))]; seen=set(st)
        while st:
            x,y=st.pop()
            for q in((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
                if q in ok and q not in seen: seen.add(q); st.append(q)
        if seen!=ok: err.append(f"{i}: kopuk zemin")
csvf=R.parent/"localization/metin.csv"
import csv
keys=[r[0] for r in csv.reader(csvf.open(encoding="utf-8"))]
if len(keys)!=len(set(keys)): err.append("metin.csv: tekrar eden anahtar")
for i,e in reg.items():
    if e["status"]=="active" and i[:3] in("CHR","ENM","BOS","WPN","SKL","UPG","ITM","AFX","TRP","MAP","SET") and i+"_NAME" not in keys: err.append(f"{i}: metin.csv'de adı yok")
for i,e in reg.items():
    if e["status"]=="active" and i.startswith("ITM") and i+"_LORE" not in keys: err.append(f"{i}: metin.csv'de hikâyesi yok")
for z in load(R/"run_sozleri.json")["sozler"]:
    if z["anahtar"] not in keys: err.append(f"{z['anahtar']}: rün sözünün adı yok")
    st=[k for k in z["sabit"] if k not in STAT]+[g for g in [z.get("etki",{}).get("tur")] if g and g not in GUC]+[r for r in z["runler"] if r not in reg]
    if st: err.append(f"{z['anahtar']}: bilinmeyen {st}")
for i in lock:
    if i not in reg: err.append(f"KİLİTLİ kimlik silinmiş: {i}")
if err:
    print("\n".join(err[:30])); print(f"{len(err)} hata"); sys.exit(1)
if "--lock" in sys.argv:
    ids=sorted(set(lock)|{i for i,e in reg.items() if e["status"]!="planned"})
    (R/"id_lock.json").write_text(json.dumps(ids),encoding="utf-8")
    print(f"{len(ids)} kimlik kilitlendi")
print(f"Tamam: {len(reg)} kimlik, {len(files)} veri dosyası")
