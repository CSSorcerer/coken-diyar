#!/usr/bin/env python3
"""Ganimet ve ekonomi tahmini: python3 tools/denge_sim.py ganimet [tekrar]. Kurallar loot.gd ile aynıdır, sayılar data/'dan okunur.
Kahraman 1. bölümü sırayla oynar; eline geçeni şartı tutuyorsa ve onu güçlendiriyorsa kuşanır. Oyun denemesinin yerini tutmaz."""
import json,random,pathlib,collections
R=pathlib.Path(__file__).resolve().parent.parent/"data"
j=lambda p:json.loads((R/p).read_text(encoding="utf-8"))
load=lambda d:{f.stem:json.loads(f.read_text(encoding="utf-8")) for f in (R/d).glob("*.json")}
B=j("denge.json");G=B["ganimet"];F=B["fiyat"];IT=load("items");AF=load("affixes");EN=load("enemies");MP=load("maps");BO=load("bosses");W=j("weapons/WPN_001.json")
RANK=[(1,1),(3,3),(8,8)];TUR=[("MAP_009",2),("MAP_001",3),("MAP_007",3),("MAP_008",1),("MAP_007",3)]
YET=1.2 # Yetenekler asanın yanına bu kadar hasar ekler (denge_dovus.gd: 6-12. seviyede öbek asayla 2-2,5 kat sürede biter).
YUVA=["silah","yan_el","baslik","zirh","eldiven","kemer","ayakkabi","yuzuk","yuzuk2","muska"]
def pick(w):
    r=random.random()*sum(w.values())
    for k,v in w.items():
        r-=v
        if r<=0:return k
def by_level(ids,at):
    w={i:1/(1+(at-IT[i].get("seviye",1))/G["taban_yayilim"]) for i in ids if IT[i].get("seviye",1)<=at}
    return pick(w) if w else min(ids,key=lambda i:IT[i].get("seviye",1))
BASE=[i for i in IT if "temel" in IT[i] and "sabit" not in IT[i]]
NAMED={r:[i for i in IT if "sabit" in IT[i] and ("set" in IT[i])==(r=="set")] for r in("set","benzersiz")}
def roll(slot,rar,at):
    lo,hi=G["ek_sayisi"][rar];lim=1 if rar=="buyulu" else 2;side=collections.Counter();grp=set();out=[]
    for _ in range(random.randint(lo,hi)):
        p={i:a["siklik"] for i,a in AF.items() if a["seviye"]<=at and a["grup"] not in grp and side[a["tur"]]<lim and slot in a["yuvalar"]}
        if not p:break
        a=AF[pick(p)];grp.add(a["grup"]);side[a["tur"]]+=1;out.append((a,random.uniform(a["min"],a["max"])))
    return out
def make(rar,at):
    if rar in NAMED:
        n=[i for i in NAMED[rar] if IT[i].get("seviye",1)<=at+G["adli_pay"]]
        return {"i":by_level(n or NAMED[rar],at+G["adli_pay"]),"r":rar,"e":[],"s":at}
    i=by_level(BASE,at);return {"i":i,"r":rar,"e":roll(IT[i]["yuva"],rar,at),"s":at}
def stats(it):
    d=IT[it["i"]];o=collections.Counter({d["temel"]["stat"]:d["temel"]["artis"]})
    for k in("ozellik","sabit"):
        for s,v in d.get(k,{}).items():o[s]+=v
    for a,v in it["e"]:o[a["stat"]]+=v
    return o
def need(it):return max([IT[it["i"]].get("gerekli_seviye",0)]+[int(a["seviye"]*.75) for a,_ in it["e"]]),IT[it["i"]].get("gerekli_guc",0)
class Hero:
    def __init__(s):s.lv=1;s.xp=0;s.str=0;s.on={};s.t=collections.Counter()
    def total(s):
        o=collections.Counter()
        for it in s.on.values():
            for k,v in stats(it).items():o[k]+=v
        return o
    def fight(s,o,foe={}):
        """Vuruş, saniyedeki hasar, eşya puanı. `foe`: canavarın direnci; yanık ve zehir payı etkinin içindedir."""
        pts=(s.lv-1)*B["nitelik_puani"];rest=pts-s.str;dex=rest*.6;vit=rest*.4
        crit=min(o["kritik"],.6)*(.5+o["kritik_hasar"])
        hit=((W["hasar"]+o["silah_hasari"])*(1+dex*B["nitelik"]["ceviklik"]["hasar"]+o["hasar"])*(1+crit))
        S=B["savas"];res=lambda e:1-min(foe.get(e,0),.75)
        hit=hit*res("fiziksel")+sum(o[e+"_hasar"]*res(e)*{"ates":1+S["ates_pay"],"zehir":S["zehir_pay"]}.get(e,1) for e in("ates","buz","isik","zehir"))
        if o["isik_hasar"]:hit*=1+S["isik_zayiflik"]
        dps=hit/(W["bekleme"]*max(1+o["bekleme"],.4))*(1+YET*(1+o["yetenek_hasar"])*min(1,s.lv/12))
        life=100*(1+vit*.05+o["can"])+15*(o["savunma"]+s.str)+4*o["oldurme_can"]+60*o["can_calma"]*10
        return hit,dps,dps*life**.8*(1+o["hiz"]*.5)*(1+.4*o["blok"]+.3*sum(o["direnc_"+e] for e in("ates","buz","isik","zehir","hepsi")))
    def offer(s,it):
        """Kuşanır mı? Güç şartı için en çok puanın yarısını ayırır."""
        lv,g=need(it)
        if lv>s.lv or g>(s.lv-1)*B["nitelik_puani"]//2:return False
        sl=IT[it["i"]]["yuva"];slots=["yuzuk","yuzuk2"] if sl=="yuzuk" else [sl]
        best=None;old=s.fight(s.total())[2]
        for q in slots:
            keep=s.on.get(q),s.str;s.on[q]=it;s.str=max(s.str,g);v=s.fight(s.total())[2]
            if v>old*1.02:best=q;old=v
            s.str=keep[1]
            if keep[0]:s.on[q]=keep[0]
            else:del s.on[q]
        if best:s.on[best]=it;s.str=max(s.str,g);return True
def main(rep=60):
    random.seed(7);T=collections.defaultdict(collections.Counter);ups=[];gaps=[];lvl=collections.defaultdict(list);hits=collections.defaultdict(list);bos=[];fit=collections.Counter();tur=collections.defaultdict(lambda:collections.defaultdict(list));giy=collections.defaultdict(collections.Counter)
    for _ in range(rep):
        h=Hero();now=0.;last=0.;gold=0
        for step,(m,n) in enumerate(TUR):
            d=MP[m];key=f"{step+1} {m}"
            for _ in range(n):
                at=d.get("esya_seviyesi",6);mobs=[]
                if "obek" in d:
                    o=d["obek"]
                    for p in range(o["sayi"]):
                        r0=2 if p<o.get("benzersiz",0) else int(random.random()<o["sampiyon_sans"]);e=random.choice(d["dusmanlar"])
                        mobs+=[(EN[e],r0 if k==0 else 0) for k in range(random.randint(*o["boyut"]))]
                else:mobs=[(BO[d["boss"]],3)]
                start=now
                for e,r in mobs:
                    hp=e["can"]*(RANK[r][0] if r<3 else 1)*d["guc"]*d.get("dayanim",1);xp=e["tecrube"]*(RANK[r][1] if r<3 else 8)*d["guc"]
                    hit,dps,_s=h.fight(h.total(),e.get("direnc",{}))
                    if r==0:hits[key].append(hp/hit);tur[key][e["id"]].append(hp/hit)
                    # Pay: atışların %65'i isabet, canavar başına 2.4 sn yol ve toplama; boss'ta zamanın yarısı kaçmakla geçer.
                    dt=hp/(dps*(.65 if r<3 else .5))+(2.4 if r<3 else 0);now+=dt
                    if r==3:bos.append(dt)
                    h.xp+=xp
                    while h.lv<B["en_cok_seviye"] and h.xp>=B["seviye_taban"]+B["seviye_carpan"]*h.lv**2:h.xp-=B["seviye_taban"]+B["seviye_carpan"]*h.lv**2;h.lv+=1
                    if r or random.random()<G["altin_sans"]:g=random.randint(*G["altin"])*xp;gold+=g;T[key]["altin"]+=g
                    for k in("tas","run"):
                        if random.random()<G[k+"_sans"]*(G["rutbe_tas"] if r else 1):T[key][k]+=1
                    cnt=(G["benzersiz_adet"] if r>=2 else G["sampiyon_adet"]) if r else int(random.random()<G["dusman_sans"])
                    for k in range(cnt):
                        rar=pick(G["agirlik"])
                        if r and k==0 and rar=="siradan":rar="buyulu"
                        if k==0 and r==2:rar="benzersiz" if random.random()<G["benzersiz_sans"] else "nadir"
                        if k==0 and r==3:rar="benzersiz"
                        it=make(rar,at+G["rutbe_seviye"][r]);T[key][rar]+=1
                        if h.offer(it):ups.append(now);gaps.append(now-last);last=now;T[key]["yukseltme"]+=1
                        else:v=F["esya"][rar]*(1+F["seviye_artisi"]*it["s"])*F["satis_orani"];T[key]["satis"]+=v
                now+=45;T[key]["sn"]+=now-start;lvl[key].append(h.lv)
            for k,v in h.total().items():giy[key][k]+=v/rep
        for it in h.on.values():fit[it["r"]]+=1
    print("10 dakikada düşen (ortalama), bölge sonundaki seviye, sıradan canavara kaç vuruş")
    print(f"{'bölge':11}{'dk':>5}{'sıradan':>8}{'büyülü':>7}{'nadir':>6}{'set':>5}{'adlı':>5}{'taş':>5}{'rün':>5}{'altın':>7}{'satış':>7}{'yüks.':>6}{'sv':>5}{'vuruş':>7}")
    for k,c in T.items():
        x=600/c["sn"];q=lambda n:c[n]*x
        print(f"{k:11}{c['sn']/60/rep:5.0f}{q('siradan'):8.1f}{q('buyulu'):7.1f}{q('nadir'):6.1f}{q('set'):5.2f}{q('benzersiz'):5.2f}{q('tas'):5.1f}{q('run'):5.1f}{q('altin'):7.0f}{q('satis'):7.0f}{q('yukseltme'):6.1f}{sum(lvl[k])/len(lvl[k]):5.1f}{(sum(hits[k])/len(hits[k]) if hits[k] else 0):7.1f}")
    gaps.sort();print(f"yükseltmeler arası: ortanca {gaps[len(gaps)//2]/60:.1f} dk, en uzun onda bir {gaps[int(len(gaps)*.9)]/60:.1f} dk; toplam oyun {now/60:.0f} dk; boss {sum(bos)/len(bos):.0f} sn")
    for k,m in tur.items():print(f"{k:11} vuruş: "+", ".join(f"{EN[e]['ad']} {sum(v)/len(v):.1f}" for e,v in sorted(m.items())))
    for k,g in giy.items():print(f"{k:11} bölge sonunda eşya: "+", ".join(f"{s} {v:.2f}" for s,v in g.most_common() if v>=.04))
    s=sum(fit.values());print("sonda kuşanılan: "+", ".join(f"{k} %{100*v/s:.0f}" for k,v in fit.most_common()))
if __name__=="__main__":main()
