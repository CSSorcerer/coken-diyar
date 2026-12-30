#!/usr/bin/env python3
"""Dört perde ve üç zorluğun kaba denge tablosu (GDD 17, 19). Taslak veriyi de okur. Oyun denemesinin yerini tutmaz.
Varsayım: her bölge bir kez temizlenir, canavarların %85'i ölür; ortalama oyuncu nitelik puanını hasar ve cana böler."""
import json,pathlib,sys
K=pathlib.Path(__file__).resolve().parent.parent
def oku(tur,i):
    for kok in (K/"data",K/"data_taslak"):
        f=kok/tur/f"{i}.json"
        if f.exists():return json.loads(f.read_text(encoding="utf-8"))
    sys.exit(f"{tur}/{i} yok")
Z=json.loads((K/"data_taslak/zorluk.json").read_text(encoding="utf-8")) if (K/"data_taslak/zorluk.json").exists() else json.loads((K/"data/denge.json").read_text(encoding="utf-8"))["zorluk"]
D=json.loads((K/"data/denge.json").read_text(encoding="utf-8"))
YOL=["MAP_009","MAP_001","MAP_007","MAP_008","MAP_012","MAP_002","MAP_013","MAP_014","MAP_016","MAP_003","MAP_017","MAP_018","MAP_004","MAP_006","MAP_005","MAP_021"]
CAN,HASAR=(1.0,3.0,8.0),(1.0,1.5,1.6)
def silah(s):return 10*1.048**s                      # eşya seviyesi hedefi (T-F10)
def carpan(s):return 1+.03*2.5*s+.06*min(10,s/2.5)+.02*s # çeviklik + pasif + ek
def sds(s):return silah(s)*carpan(s)/.8*.72*1.45      # isabet ve boş zaman .72, yetenekler +%45
def oyuncu_can(s):return 100*(1+.05*1.8*s+.012*s)
def savunma(s):return .7*s+s*.35
sv=1
print("bölge    zorluk     güç   seviye  sıradan  şampiyon  boss     ölümcül vuruş (en ağır canavar / boss)")
for z in Z["siralama"]:
    c=Z[z];xp=0.0
    for i in YOL:
        m=oku("maps",i);g=c["carpan"]*m["guc"]**c["us"];hg=g**Z["hasar_us"]*c.get("hasar_kat",1)
        E=[oku("enemies",e) for e in m["dusmanlar"]];B=oku("bosses",m["boss"]) if "boss" in m and "izgara" in m else None
        bas=sv
        if "obek" in m:
            o=m["obek"];n=o["sayi"]*sum(o["boyut"])/2;ort=sum(e["tecrube"] for e in E)/len(E)
            xp+=.85*ort*g*(n+2*(o["sayi"]-o.get("benzersiz",0))*(o["sampiyon_sans"]+c["sampiyon_art"])+7*o.get("benzersiz",0))
        if B:xp+=B["tecrube"]*g
        while sv<c["seviye_siniri"] and xp>=D["seviye_taban"]+D["seviye_carpan"]*sv**2:
            xp-=D["seviye_taban"]+D["seviye_carpan"]*sv**2;sv+=1
        s=(bas+sv)/2;d=sds(s)*(1-c["canavar_direnc"]*.5);h=sum(e["can"] for e in E)/len(E)*g
        w=max(e["hasar"] for e in E)*hg;al=lambda x:max(x-savunma(s),x*.25)
        t=f'{B["can"]*g/d:5.0f} sn' if B else "    -   "
        b=f'{oyuncu_can(s)/al(B["hasar"]*hg):.1f}' if B else "-"
        print(f'{i}  {z:9} {g:5.1f}  {bas:2}-{sv:2}   {h/d:4.1f} sn  {3*h/d:5.1f} sn {t}   {oyuncu_can(s)/al(w):4.1f} / {b}')
