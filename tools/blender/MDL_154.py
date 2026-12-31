#!/usr/bin/env python3
"""MDL_154 mezarlığın ve zindanın küçük hikâyeleri (GDD 16, satır 3-6): ılık çay, ölçü ipi, meleğin posta kutusu, "Please knock" kartı. Doku yok, esya atlası.
python3 tools/blender/MDL_154.py   Ön yüz -Y. ip üst ucundan sallanır, kapak menteşesinden döner."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from parca import *
from esya_boya import *
reset(154)
M = boya()
CAY = light("cay", "a8480f")

def bardak():
    o = [renk(lathe([(.10, 0), (.17, .012), (.2, .035), (.185, .04), (.08, .02)], M, 12, .0), "keten")]
    o.append(renk(put(ring(.196, .008, M, 12, 4), (0, 0, .037)), "muhur"))
    for a, b in (((.055, .024), (.075, .04)), ): o.append(renk(lathe([(.06, .022), (.078, .035)], M, 10, 0), "cam"))
    o.append(renk(put(lathe([(.082, .262), (.1, .29), (.094, .294)], M, 10, 0), (0, 0, 0)), "cam"))
    o.append(renk(put(ring(.098, .007, M, 10, 4), (0, 0, .295)), "pirinc"))
    o.append(renk(put(solid((.02, .17, .012), M, 0), (.13, -.02, .05), (0, .1, .5)), "pirinc"))   # kaşık
    o.append(renk(put(solid((.045, .045, .04), M, 0, .006), (-.13, -.04, .055), (0, 0, .4)), "sari_kagit")) # şeker
    return join(o, "bardak"), lathe([(.072, .036), (.088, .075), (.074, .14), (.066, .17), (.082, .262), (.03, .266)], CAY, 10, 0)

BOY = [.34, .56, .74, .9, 1.02, 1.14, 1.27, 1.42, 1.6] # Dipten yükseklik: herkesin boyu.
UST = 1.92

def dugum(z, n):
    k = 1.0 + .25 * (n % 3 == 0); o = [renk(put(orb(.052 * k, M, 1, .01, scale=(1, 1, .8)), (0, 0, z)), "muhur" if n == 0 else "ip")]
    s = -1 if n % 2 else 1; o.append(renk(put(plate([(0, -.045), (.05, -.06), (.2, -.06), (.2, .06), (.05, .06), (0, .045)], .01, M, under=True), (s * .05, -.03, z - .015), (1.45, .2 * s, 0), (s, 1, 1)), "kagit"))
    return o

def ip_direk():
    o = [renk(tube([(V(0, 0, 0), .075), (V(.01, 0, 1.1), .062), (V(-.02, 0, 2.2), .056)], M, 6, .012), "tahta")]
    o.append(renk(tube([(V(-.2, 0, 2.08), .045), (V(.3, 0, 2.12), .046), (V(.78, 0, 2.08), .036)], M, 6, .01), "tahta"))
    o.append(renk(tube([(V(0, 0, 1.62), .03), (V(.38, 0, 2.08), .03)], M, 5), "tahta"))
    o.append(renk(put(ring(.055, .018, M, 8, 4), (.6, 0, 2.09), (0, math.pi / 2, 0)), "ip")); o.append(renk(put(ring(.075, .02, M, 8, 4), (0, 0, 2.07)), "ip"))
    for k in range(4): o.append(renk(put(solid((.32 - k * .03, .2, .08), M, .015, .015), (0, .02, .03 + k * .001), (0, 0, k * .8)), "koyu"))
    for n, z in enumerate(BOY): o.append(renk(put(solid((.09, .012, .018), M, 0), (0, -.068, z + .16)), "sari_kagit")) # Direkteki çentikler
    return join(o, "ip_direk")

def ip(): # Üst ucu 0'da: oradan sallanır.
    o = [renk(tube([(V(0, 0, 0), .017), (V(.012, 0, -.9), .017), (V(0, 0, -UST + .08), .017)], M, 5), "ip")]
    for n, z in enumerate(BOY): o += dugum(z - UST - .02, n)
    o.append(renk(put(solid((.09, .09, .1), M, .008, .014), (0, 0, -UST + .1)), "koyu")) # ucundaki taş
    return join(o, "ip")

def yatik(): # Kesik ipin yere düşen bir düğümü.
    return join([renk(tube([(V(-.16, .02, .018), .016), (V(-.05, -.01, .03), .017), (V(.07, .01, .03), .017), (V(.17, -.03, .018), .015)], M, 5), "ip")] +
        [renk(put(orb(.058, M, 1, .01, scale=(1, 1, .8)), (0, 0, .045)), "ip"), renk(put(plate([(0, -.04), (.05, -.06), (.22, -.06), (.22, .06), (.05, .06), (0, .04)], .012, M, under=True), (0, -.05, .008), (0, 0, -1.5)), "kagit")], "dugum")

def kutu():
    w, d, h = .56, .30, .42
    o = [renk(put(solid((w, d, h), M, .006, .02), (0, 0, h / 2)), "mavi"), renk(put(solid((w + .05, d + .05, .05), M, .004, .012), (0, 0, .025)), "tahta")]
    o.append(renk(put(solid((w * .74, .02, .07), M, 0), (0, -d / 2 - .004, h * .74)), "koyu"))                       # ağız
    o.append(renk(put(plate([(-.13, -.09), (.13, -.09), (.13, .09), (-.13, .09)], .014, M), (0, -d / 2, h * .36), (math.pi / 2, 0, 0)), "pirinc")) # lonca levhası
    o.append(renk(put(solid((.07, .02, .07), M, 0), (0, -d / 2 - .016, h * .36), (0, math.pi / 4, 0)), "muhur"))
    for k, x in enumerate((-.15, -.02, .13)): o.append(renk(put(solid((.2, .02, .13), M, 0), (x, -d / 2 - .03, h * .76), (-.35, .16 * (k - 1), 0)), "kagit" if k != 1 else "sari_kagit")) # taşan zarflar
    for s in (-1, 1): o.append(renk(put(solid((.035, d + .03, h + .02), M, 0, .006), (s * w * .44, 0, h / 2)), "pirinc"))
    return join(o, "kutu")

def kapak(): # Menteşe arkada (y=0), öne uzanır.
    return join([renk(put(solid((.62, .36, .05), M, .004, .015), (0, -.18, .025)), "mavi"), renk(put(solid((.12, .05, .05), M, 0, .008), (0, -.35, .03)), "pirinc"), renk(put(solid((.62, .03, .055), M, 0), (0, -.01, .025)), "pirinc")], "kapak")

def kart():
    o = [renk(plate([(-.25, -.15), (.24, -.16), (.25, .15), (-.24, .16)], .016, M, .004, under=True), "kagit"), renk(put(orb(.024, M, 1, 0), (0, .12, .02)), "muhur")]
    for y, l in ((.04, .30), (-.05, .36)): # İki satır: PLEASE / KNOCK
        x = -l / 2
        while x < l / 2: w = random.uniform(.03, .05); o.append(renk(put(solid((w, .05, .006), M, 0), (x + w / 2, y, .019), (0, 0, random.uniform(-.1, .1))), "koyu")); x += w + .014
    return join(o, "kart")

def cukur(): # Yarım mezar: yalnız baş ucu kazılmış; içi karanlık, toprağı kesek kesek iki yana atılmış.
    w, d = .66, .46; o = [renk(plate([(-w, -d), (w, -d + .05), (w - .04, d), (-w + .05, d - .03)], .015, M), "kara")]
    for k in range(34): # Kenar keseklerden örülür: düz çizgi yok.
        t = k / 34 * 4; s_ = int(t); f = (t - s_) * 2 - 1; x, y = [(f * w, -d), (w, f * d), (-f * w, d), (-w, -f * d)][s_]
        r = random.uniform(.06, .12) * (1.25 if s_ == 2 else .8)
        o.append(renk(put(orb(1, M, 1, .22, 2.0, scale=(r * 1.25, r, r * .75)), (x + random.uniform(-.04, .04), y + random.uniform(-.04, .04), .02), (0, 0, random.uniform(0, 3))), ("deri_koyu", "keten", "deri_koyu")[k % 3]))
    for k in range(12): r = random.uniform(.1, .2); a = random.uniform(0, 6.28); q = random.uniform(0, .26); o.append(renk(put(orb(1, M, 1, .25, 2.0, scale=(r * 1.2, r, r * .8)), (.98 + math.cos(a) * q, .12 + math.sin(a) * q, .05 + (.26 - q) * .6), (0, 0, a)), "deri_koyu" if k % 4 else "keten"))
    o.append(renk(put(solid((.5, .3, .05), M, .006, .01), (-.18, -.02, .05), (0, 0, .12)), "tahta")) # Bardağın altındaki tahta
    return join(o, "cukur")

b, cay = bardak()
parca = [join([b, cay], "bardak"), ip_direk(), ip(), yatik(), kutu(), kapak(), kart(), cukur()]
export(parca, "assets/models/MDL_154.glb", 5200)
