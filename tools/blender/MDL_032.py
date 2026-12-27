"""MDL_032 Satıcı Hüsnü (boyanmış, iskeletli). Ön yüz -Y, sağ el -X. Klipler: idle work greet.
Yıkılan köylerden toparladığı malı sırtında taşır; dükkânı artık bu küfedir. Her parça bir şey anlatır."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from koylu import *

reset(32)
T_ = V(.31, -.47, .93) # terazinin asıldığı sol el
arm = rig({
    "kok": (None, (0, 0, 0)), "kalca": ("kok", (0, 0, .45)), "gobek": ("kalca", (0, -.1, .66)), "gogus": ("kalca", (0, .02, .82)), "kafa": ("gogus", (0, 0, 1.13)),
    "kapak": ("kafa", (0, -.2, 1.38)), "biyik": ("kafa", (0, -.27, 1.29)), "sapka": ("kafa", (0, -.02, 1.52)), "puskul": ("sapka", (.14, -.03, 1.73)),
    "kol_sol": ("gogus", (.3, .02, 1.02)), "dirsek_sol": ("kol_sol", (.49, -.06, .8)), "el_sol": ("dirsek_sol", T_), "terazi": ("el_sol", (.31, -.47, .84)), "kefe_sol": ("terazi", (.45, -.47, .84)), "kefe_sag": ("terazi", (.17, -.47, .84)), "yigin": ("kefe_sag", (.17, -.47, .645)),
    "kol_sag": ("gogus", (-.3, .02, 1.02)), "dirsek_sag": ("kol_sag", (-.49, -.05, .8)), "el_sag": ("dirsek_sag", (-.36, -.42, .74)), "para": ("el_sag", (-.33, -.5, .74)),
    "etek_on": ("kalca", (0, -.3, .62)), "etek_ark": ("kalca", (0, .3, .62)), "kese": ("kalca", (-.12, -.4, .6)), "anahtar": ("kalca", (.33, -.29, .58)),
    "kufe": ("gogus", (0, .42, .85)), "ust_yuk": ("kufe", (0, .6, 1.3)), "fener": ("kufe", (-.53, .12, 1.93)), "tava": ("kufe", (.42, .56, 1.42)), "ibrik": ("kufe", (-.4, .66, .98)),
})
COAT = paint("kaban", "3f240e", "a86a22", "e2a748", scale=1.5, stroke=(2.2, 2.2, .4), bump=.35, edge=.6, stain="5a2a10")
SHIRT = paint("gomlek", "8a7352", "dcc8a0", "fff0cf", scale=2, stroke=(2, 2, .5), edge=.4)
SASH = paint("kusak", "1c2a4a", "35588e", "6d97c4", scale=3, stroke=(.5, .5, 4), edge=.5)
PANTS = paint("salvar", "20161c", "4a3440", "77586a", scale=2, stroke=(2, 2, .4), edge=.4)
WOOL = paint("yun", "7d6a55", "d8c8ae", "fff6e2", scale=4, bump=.6, edge=.3)
FELT = paint("kece", "1e2f38", "3f6673", "79a5a8", scale=3, stroke=(3, 3, 1), edge=.6)
LEATHER = paint("deri", "24140e", "5c3a26", "96694a", scale=3, edge=.7)
SKIN = paint("ten", "e09068", "fab488", "ffd4ac", scale=1.6, bump=.08, edge=.12)
HAND = paint("el", "9a4e36", "e2946a", "ffc096", scale=2.4, bump=.12, edge=.3)
HAIR = paint("kil", "160f10", "3a2620", "7b5640", scale=5, stroke=(1, 1, 3), bump=.6, edge=.6)
WOOD = paint("tahta", "2c1a12", "6e4a30", "ab7f55", scale=2.4, stroke=(3, 3, .5), edge=.8)
CRATE = paint("sandik", "4a3018", "9c6e3e", "d0a365", scale=2, stroke=(.6, 3, 4), edge=.8, stain="5a3218")
RUG = paint("kilim", "3a1430", "7c2f5c", "b45f86", scale=2.6, stroke=(6, 1, 1), bump=.5, edge=.4)
RUG2 = paint("kilim2", "12363a", "2b7472", "68b0a0", scale=2.6, stroke=(6, 1, 1), bump=.5, edge=.4)
QUILT = paint("yorgan", "4a2030", "a0506a", "dc92a0", scale=2.4, bump=.5, edge=.6)
SACK = paint("cuval", "5a4630", "a88d62", "d9c394", scale=3.4, bump=.6, edge=.5)
COPPER = paint("bakir", "4a1f10", "b8683a", "f2b27a", scale=3, edge=1.0, stain="2f6b52")
IRON = paint("demir", "0f1016", "33353f", "8a8892", scale=3, edge=.9)
BRASS = paint("pirinc", "5e3f10", "c89632", "ffe08a", scale=4, edge=1.0)
ROPE = paint("ip", "4b3a26", "9a8058", "d8c294", scale=6, edge=.5)
FIRE = light("alev", "ffc861")

# ---------- Yüzey resimleri
c = Resim("silindir", (-1.35, 1.35), (.15, 1.15), r=.43)
for k in range(46): # Etek ucu: yoldan sıçrayan çamur
    c.oval(R(-1.35, 1.35), .2 + abs(R(-.1, .13)), R(.01, .04), R(.008, .03), "3a2a20", .5, .003)
for s in (-1, 1): # Önü: koyu biye ve iri dikiş
    c.poly([(s * .13, 1.12), (s * .17, 1.12), (s * .285, .15), (s * .2, .15)], "5a2f14", .9); c.dash([(s * .185, 1.1), (s * .30, .2)], .008, "f2d79a", .03)
    for z in (.92, .78, .64): c.oval(s * (.21 + (.92 - z) * .12), z, .018, .018, "2a1810"); c.oval(s * (.21 + (.92 - z) * .12) - .004, z + .004, .009, .009, "e8c878")
c.line([(-1.35, .33), (1.35, .33)], .02, "6a3614", .8); c.dash([(-1.35, .355), (1.35, .355)], .008, "f2d79a", .034); c.dash([(-1.35, .305), (1.35, .305)], .008, "f2d79a", .034)
for u, z, w, h, a, col, chk in ((-.52, .55, .17, .19, .12, "3f6a86", "a8d0dc"), (.6, .46, .19, .16, -.2, "7a3a6a", None), (.42, .82, .12, .13, .3, "5f7a3e", "c8d890"), (-1.0, .62, .2, .2, -.1, "8a4a26", "e8b070"), (1.05, .8, .17, .15, .15, "35588e", None), (-.75, .86, .12, .12, .4, "c8b48a", "7a5a3a"), (.95, .5, .14, .13, .4, "3f6a5a", None)):
    c.patch(u, z, w, h, a, col, check=chk)
isle(COAT, c, .5)
c = Resim("silindir", (-.7, .7), (.42, 1.15), r=.38)
for k in range(-9, 10): c.line([(k * .045, .42), (k * .045, 1.12)], .009, "b0563a" if k % 2 else "4a7288", .75)
c.line([(0, .7), (0, 1.12)], .012, "8a7048"); [c.oval(0, z, .014, .014, "5c3a26") for z in (1.02, .92, .82)]
c.blot(.1, .84, .022, "9a4a1c", .55, 1) # öğle yemeğinin çorba lekesi
isle(SHIRT, c)
c = Resim("silindir", (-1.35, 1.35), (.5, .75), r=.42)
for k in range(5): c.line([(-1.35, .54 + k * .04), (1.35, .54 + k * .04)], .012, ("e8c060", "e8e0c8", "8a3a5a", "e8e0c8", "e8c060")[k], .9)
for k in range(-30, 31): c.star(k * .045, .62, .013, "ffe9a8", 4)
isle(SASH, c, .3)
soft_, sharp_ = Resim("on", (-.27, .27), (1.1, 1.64), ppm=1500), Resim("on", (-.27, .27), (1.1, 1.64), ppm=1500)
yuz_ciz((soft_, sharp_), 1.375, goz=.09, iris="5a3418", yas=.55, agiz=False, buyuk=1.05)
soft_.oval(0, 1.232, .045, .018, "b84a38", .95, .003); sharp_.line([(-.06, 1.25), (-.03, 1.236), (.03, 1.236), (.06, 1.25)], .007, "551a16")
soft_.oval(0, 1.345, .05, .035, "e2553a", .55, .012); soft_.oval(0, 1.2, .16, .07, "7a5040", .4, .02) # soğuktan kızaran burun, sakal gölgesi
isle(SKIN, soft_, yon=(0, -1, 0)); isle(SKIN, sharp_, late=True, yon=(0, -1, 0))
for m, y, z, cols in ((RUG, .56, 1.03, ("f0d090", "2b7472", "f6ead0")), (RUG2, .6, 1.24, ("f0c878", "8a2f4c", "f4ead0"))): # Kilim: aşınmış uçlar, göz motifi
    c = Resim("rulo", (-.5, .5), (-.4, .4), merkez=(0, y, z), r=.105)
    for x in (-.36, -.3, .3, .36): c.line([(x, -.4), (x, .4)], .018, cols[0]); c.dash([(x + .025, -.4), (x + .025, .4)], .012, cols[2], .03)
    for k in range(-5, 6):
        for x in (-.18, 0, .18): c.star(x, k * .11, .055, cols[1], 4, .72); c.star(x, k * .11, .032, cols[0], 4, .72); c.oval(x, k * .11, .01, .01, cols[2])
    isle(m, c, .4)
c = Resim("rulo", (-.4, .5), (-.4, .4), merkez=(.03, .53, 1.76), r=.12)
for k in range(-7, 8): c.line([(k * .06, -.4), (k * .06, .4)], .022, "f0d8b8" if k % 2 else "4a6a86", .85); c.dash([(k * .06 + .03, -.4), (k * .06 + .03, .4)], .006, "f6ead0", .03)
isle(QUILT, c, .4)
c = Resim("yan", (.4, 1.0), (.4, .9)) # Sandığın yanına çentik: köylünün borç hesabı
for k in range(3):
    for q in range(4): c.line([(.55 + k * .1 + q * .017, .68), (.553 + k * .1 + q * .017, .75)], .007, "f2e2b8")
    if k < 2: c.line([(.54 + k * .1, .69), (.612 + k * .1, .74)], .007, "f2e2b8")
isle(CRATE, c)
c = Resim("on", (-.3, .3), (.4, .9))
for z in (.51, .6, .69, .78): c.line([(-.3, z), (.3, z)], .01, "24140a", .85)
c.star(0, .645, .07, "3a1c0e", 8, .5, alpha=.8); c.star(0, .645, .035, "e8c070", 8, .5) # tüccar loncasının damgası
isle(CRATE, c, yon=(0, 1, 0))

# ---------- Gövde
P = []
def b(o, how, ring=0): P.append(bind(o, how, ring)); return o
coat = kumas([(.505, .25), (.48, .36), (.462, .5), (.45, .64), (.43, .78), (.385, .92), (.31, 1.04), (.17, 1.13)], COAT, 24, 7, .075, .05, .92, gap=lambda t: .52 - .2 * t, wave_low=1.7)
P.append(yumusat(bind(coat, etek(.66, .34))))
def belly(co):
    k = soft((-co.y - .12) / .22) * soft((.98 - co.z) / .2); w = soft((co.z - .66) / .12); return {"gobek": k * .7, "gogus": (1 - k * .7) * w, "kalca": (1 - k * .7) * (1 - w)}
b(kumas([(.36, .48), (.412, .64), (.408, .77), (.35, .92), (.16, 1.1)], SHIRT, 14, 3, .0, .0, .94), belly)
b(put(lathe([(.4, -.075), (.425, -.04), (.43, .03), (.405, .075)], SASH, 14, .008, 4), (0, 0, .615), scale=(.94, .985, 1)), belly)
b(boru([(V(.1, -.42, .62), .03), (V(.14, -.46, .54), .036), (V(.15, -.45, .42), .045), (V(.155, -.44, .36), .05)], SASH, 5, .4), "etek_on") # kuşağın ucu
b(put(lathe([(.17, 0), (.23, .03), (.225, .09), (.15, .12)], WOOL, 9, .02, 7), (0, 0, 1.03), scale=(1, .95, 1)), "gogus")
for s, n in ((1, "sol"), (-1, "sag")):
    b(boru([(V(s * .16, 0, .56), .17), (V(s * .17, -.01, .34), .165), (V(s * .16, -.01, .2), .1)], PANTS, 8), "kok")
    b(put(lathe([(.09, 0), (.098, .08), (.105, .15)], LEATHER, 6, .004), (s * .16, 0, .09)), "kok"); b(put(block((.19, .33, .13), LEATHER, .01, 0, .045), (s * .165, -.07, .075), (0, 0, s * .15)), "kok")
    if s > 0: b(put(orb(.05, LEATHER, 1, 0, scale=(1, .9, .8)), (s * .19, -.25, .13)), "kok") # kalkık burun
    H = iskelet._heads["el_" + n]; E = iskelet._heads["dirsek_" + n]; w = (H - E).normalized()
    b(boru([(V(s * .2, .02, 1.07), .1), (V(s * .34, .01, 1.0), .118), (V(s * .43, -.02, .89), .115), (E + V(0, -.02, -.01), .118), (E + w * .16, .108), (E + w * .30, .108)], COAT, 9, rough=.006), chain(["gogus", "kol_" + n, "dirsek_" + n], .08), 9)
    b(boru([(E + w * .275, .122), (E + w * .325, .118)], WOOL, 9), "dirsek_" + n)
    for q in el(H, HAND, s, (0, -1, 0), buyuk=1.2): b(q, "el_" + n)
# ---------- Kafa: kel tepe kasketin altında, kulak, burun, burma bıyık
C = V(0, -.01, 1.37)
face = join([bind(put(orb(.25, SKIN, 3, 0, scale=(1, .96, 1.06)), C), "kafa"), bind(put(orb(.056, SKIN, 1, 0, scale=(1.05, 1, .95)), (0, -.262, 1.345)), "kafa")] + [bind(put(orb(.055, SKIN, 1, 0, scale=(.5, .8, 1.15)), (s * .25, .0, 1.36)), "kafa") for s in (-1, 1)], "yuz")
kapak = kapaklar(1.375, .09, ("e09068", "fab488", "ffd4ac"), 1.0, -.185)
for s in (-1, 1):
    b(boru([(V(0, -.262, 1.292), .02), (V(s * .05, -.28, 1.29), .038), (V(s * .105, -.265, 1.262), .034), (V(s * .165, -.245, 1.275), .023), (V(s * .2, -.23, 1.325), .015), (V(s * .175, -.24, 1.365), .005)], HAIR, 6), "biyik")
    b(boru([(V(s * .038, -.25, 1.49), .014), (V(s * .09, -.24, 1.488), .02), (V(s * .15, -.2, 1.44), .007)], HAIR, 5), "kafa")
    b(put(orb(.07, HAIR, 1, .01, scale=(.5, 1.3, 1.2)), (s * .225, .08, 1.36)), "kafa") # şakak saçı
b(put(orb(.2, HAIR, 1, .01, scale=(1, .5, .6)), (0, .15, 1.33)), "kafa")
b(put(lathe([(.262, 0), (.272, .035), (.262, .075)], WOOL, 12, .008, 6), (0, .0, 1.49), (.1, 0, 0)), "sapka")
b(put(lathe([(.245, 0), (.235, .08), (.19, .15), (.08, .185), (.02, .19)], FELT, 12, .008), (0, .015, 1.55), (.12, .06, 0)), "sapka")
b(boru([(V(.02, .0, 1.745), .016), (V(.14, -.03, 1.735), .016), (V(.245, -.06, 1.65), .015), (V(.285, -.075, 1.57), .026), (V(.29, -.08, 1.49), .038)], BRASS, 5), chain(["sapka", "puskul"], .05)) # püskül: her kapanan borçta bir düğüm
b(boru([(V(-.2, -.13, 1.55), .012), (V(-.23, -.1, 1.68), .03), (V(-.24, -.04, 1.8), .004)], RUG2, 4, .3), "sapka") # hesap yazdığı tüy kalem
b(put(block((.075, .008, .055), SHIRT, 0, 0, 0), (-.13, -.245, 1.535), (.1, .2, -.45)), "sapka") # şapkadaki fiyat kâğıdı
# ---------- Kuşaktaki eşya
b(put(orb(.085, LEATHER, 2, .008, scale=(1, .8, 1)), (-.12, -.465, .52)), "kese"); b(boru([(V(-.12, -.465, .585), .045), (V(-.12, -.465, .605), .022), (V(-.12, -.47, .635), .05)], LEATHER, 7), "kese")
for x, y, z in ((-.09, -.535, .555), (-.14, -.54, .54)): b(put(lathe([(.026, 0), (.026, .01)], BRASS, 7, 0), (x, y, z), (1.1, 0, 0)), "kese") # ağzından taşan para
b(put(block((.13, .08, .13), LEATHER, .004, 0, .025), (-.36, -.27, .53), (0, 0, -.9)), "kalca"); b(put(block((.14, .092, .05), LEATHER, .0, 0, 0), (-.365, -.275, .585), (0, 0, -.9)), "kalca")
b(boru([(V(.33, -.32, .5) + V(math.cos(a) * .05, -.02, math.sin(a) * .05), .009) for a in [math.tau * k / 8 for k in range(9)]], IRON, 3), "anahtar")
for k, (a, l) in enumerate(((-.5, .13), (0, .17), (.45, .12))): # üç anahtar: artık yerinde olmayan üç dükkânın
    q = V(.33 + math.sin(a) * .05, -.345, .5 - math.cos(a) * .05); d = V(math.sin(a) * .6, 0, -1).normalized(); m = (BRASS, IRON, IRON)[k]
    b(boru([(q, .011), (q + d * l, .009)], m, 4), "anahtar"); b(put(block((.045, .012, .028), m, 0, 0, 0), q + d * (l - .012) + V(.018, 0, 0), (0, -a * .6, 0)), "anahtar")
# ---------- Terazi: sol elde; pirinç kefeler
def disc(x, w): return put(lathe([(.02, -.022), (.06, -.016), (.082, 0), (.076, .004), (.05, -.006)], BRASS, 8, 0), (x, T_.y, .645))
b(boru([(T_ + V(0, -.01, .02), .008), (V(.31, -.47, .84), .008)], BRASS, 4), "terazi")
b(boru([(V(.155, -.47, .845), .009), (V(.23, -.47, .85), .013), (V(.31, -.47, .855), .018), (V(.39, -.47, .85), .013), (V(.465, -.47, .845), .009)], BRASS, 5), "terazi"); b(boru([(V(.31, -.485, .85), .009), (V(.31, -.485, .915), .003)], IRON, 4), "terazi")
for x, n in ((.45, "kefe_sol"), (.17, "kefe_sag")):
    b(disc(x, 0), n)
    for k in range(3): a = math.tau * k / 3 + .5; b(boru([(V(x, -.47, .842), .004), (V(x + math.cos(a) * .074, -.47 + math.sin(a) * .074, .648), .004)], ROPE, 3, cap=False), n)
b(put(lathe([(.026, 0), (.03, .012), (.022, .04), (.01, .045), (.014, .06)], IRON, 7, 0), (.45, -.47, .635)), "kefe_sol") # tartı ağırlığı
for k in range(3): b(put(lathe([(.03, 0), (.03, .012)], BRASS, 7, 0), (.17 + R(-.01, .01), -.47 + R(-.01, .01), .637 + k * .013)), "yigin")
b(put(lathe([(.03, 0), (.03, .01)], BRASS, 8, 0), (-.315, -.505, .755), (.9, 0, .5)), "para")
# ---------- Küfe: tahta iskelet, sandık, kilimler, çuval, döşek
def u(o, n="kufe"): return b(o, n)
for s in (-1, 1): u(boru([(V(s * .27, .45, .3), .026), (V(s * .28, .46, 1.0), .028), (V(s * .26, .47, 1.72), .024)], WOOD, 4, rough=.006)); u(boru([(V(s * .27, .46, .42), .022), (V(s * .29, .86, .4), .022)], WOOD, 4))
for z in (.42, 1.13, 1.6): u(boru([(V(-.33, .46, z), .02), (V(.33, .465, z + .02), .02)], WOOD, 4))
u(put(block((.6, .36, .4), CRATE, .008, 0, .02), (0, .67, .64), (0, 0, .02)))
for x in (-.27, .27): u(put(block((.05, .385, .42), WOOD, .004, 0, 0), (x, .67, .64), (0, 0, .02)))
u(put(lathe([(.075, -.5), (.105, -.49), (.1, 0), (.103, .49), (.07, .5)], RUG, 8, .004), (0, .56, 1.03), (0, math.pi / 2, 0)))
u(put(lathe([(.06, -.42), (.095, -.41), (.1, 0), (.095, .41), (.06, .42)], RUG2, 8, .004), (.02, .6, 1.24), (0, math.pi / 2, .06)), "ust_yuk")
u(put(orb(.21, SACK, 2, .02, 4, scale=(1.05, .8, .95)), (-.12, .74, 1.36), (.1, .1, 0)), "ust_yuk"); u(boru([(V(-.12, .74, 1.53), .07), (V(-.12, .75, 1.57), .04), (V(-.1, .77, 1.64), .085)], SACK, 5), "ust_yuk")
c = u(put(lathe([(.08, -.31), (.115, -.3), (.12, 0), (.115, .3), (.08, .31)], QUILT, 8, .012, 6), (.03, .53, 1.76), (0, math.pi / 2, -.05)), "ust_yuk") # döşek
for x in (-.17, .22): u(boru([(V(x, .53 + math.cos(a) * .128, 1.76 + math.sin(a) * .128), .015) for a in [math.tau * k / 7 for k in range(8)]], LEATHER, 3), "ust_yuk")
for x in (-.2, .23): u(boru([(V(x, .43, .92), .011), (V(x, .5, 1.15), .011), (V(x, .67, 1.17), .011), (V(x, .8, .9), .011), (V(x, .865, .62), .011)], ROPE, 3))
u(put(block((.16, .05, .2), RUG, 0, 0, 0), (.2, .73, 1.42), (.1, .25, .3)), "ust_yuk"); u(put(block((.15, .055, .19), SHIRT, .0, 0, 0), (.207, .727, 1.42), (.1, .25, .3)), "ust_yuk") # veresiye defteri
for s in (-1, 1): u(boru([(V(s * .24, .46, 1.12), .03), (V(s * .23, .2, 1.17), .032), (V(s * .235, -.1, 1.1), .032), (V(s * .285, -.27, .93), .03), (V(s * .35, -.25, .76), .028)], LEATHER, 5, .5), "gogus")
# Fener direği: gece gelen müşteri onu uzaktan görsün
u(boru([(V(-.26, .47, 1.5), .02), (V(-.29, .46, 1.88), .02), (V(-.38, .36, 2.02), .018), (V(-.5, .18, 2.02), .015), (V(-.53, .12, 1.94), .01)], WOOD, 4))
F = V(-.53, .12, 0)
for o in [put(lathe([(.07, 0), (.08, .018), (.07, .03)], IRON, 6, 0), F + V(0, 0, 1.6)), put(lathe([(.088, 0), (.06, .05), (.018, .09)], IRON, 6, 0), F + V(0, 0, 1.78)), boru([(F + V(0, 0, 1.86), .007), (F + V(0, 0, 1.94), .007)], IRON, 4)] + [boru([(F + V(math.cos(a) * .066, math.sin(a) * .066, 1.62), .008), (F + V(math.cos(a) * .068, math.sin(a) * .068, 1.79), .008)], IRON, 3, cap=False) for a in [math.tau * k / 5 for k in range(5)]]: b(o, "fener")
# Tava: içi yanık; bir sapı bükük
b(boru([(V(.42, .56, 1.42), .012), (V(.455, .565, 1.3), .014), (V(.46, .57, 1.17), .016)], IRON, 5), "tava")
b(put(lathe([(.09, 0), (.125, .035), (.118, .04), (.085, .012), (.01, .01)], IRON, 8, 0), (.45, .575, 1.055), (0, math.pi / 2, 0)), "tava"); u(boru([(V(.27, .47, 1.43), .013), (V(.44, .56, 1.45), .013)], WOOD, 4))
# Bakır ibrik: konuğa mutlaka çay
b(put(lathe([(.05, 0), (.085, .05), (.07, .12), (.032, .16), (.04, .19), (.015, .21)], COPPER, 7, 0), (-.41, .66, .74)), "ibrik"); b(boru([(V(-.47, .62, .79), .018), (V(-.55, .57, .85), .011), (V(-.57, .56, .91), .009)], COPPER, 5), "ibrik"); b(boru([(V(-.41, .7, .89), .008), (V(-.41, .79, .87), .009), (V(-.41, .74, .77), .008)], COPPER, 4), "ibrik"); b(boru([(V(-.4, .66, .98), .006), (V(-.41, .66, .93), .006)], ROPE, 3), "ibrik")

alev = bind(put(orb(.045, FIRE, 2, 0, scale=(1, 1, 1.35)), F + V(0, 0, 1.695)), "fener")
if FAST: print("en cok:", sorted([(len(o.data.polygons), n) for n, o in enumerate(P)], reverse=True)[:40], len(P))
# Kol ve küfe ayrı pişer: kol kalkınca altında kara gölge kalmasın.
AYRI = ("kol_", "dirsek_", "el_", "terazi", "kefe_", "yigin", "para"); YUK = ("kufe", "ust_yuk", "fener", "tava", "ibrik")
def kume(o): n = [g.name for g in o.vertex_groups]; return "yuk" if any(x in YUK for x in n) else "kollar" if any(x.startswith(AYRI) for x in n) else "govde"
groups = {k: [o for o in P if kume(o) == k] for k in ("govde", "kollar", "yuk")}
rest = [join(v, k) for k, v in groups.items()] + [kapak]
pisir(rest + [face], "satici", [face], 1.7)
body = join(rest + [face, alev], "satici")

# ---------- Klipler
HL, HR = tuple(T_), (-.36, -.42, .74); KESE = (-.17, -.5, .73)
def sway(t, k=1.0):
    return {"etek_on": (.02 * wave(t), 0, 0), "etek_ark": (.03 * wave(t, 1, -.1), 0, 0), "fener": (.05 * wave(t, 2, .1) * k, .09 * wave(t, 1, .2) * k, 0), "tava": (.13 * wave(t, 2, -.1) * k, .03 * wave(t, 1), 0), "ibrik": (.08 * wave(t, 2, .3) * k, .05 * wave(t, 1), 0),
        "anahtar": (.06 * wave(t, 2, .2) * k, .1 * wave(t, 1, .1) * k, 0), "kese": (.03 * wave(t, 1), 0, 0), "puskul": (.05 * wave(t, 1, -.2), .12 * wave(t, 1), 0), "ust_yuk": (0, .012 * wave(t, 1, -.2), 0)}
def idle(t):
    """Ağırlığını bir ayaktan ötekine verir; müşteri var mı diye bakınır, bıyığını oynatır."""
    s = wave(t); look = key(t, (0, 0), (.12, .32), (.36, .32), (.5, -.3), (.78, -.3), (.95, 0)); p = sway(t)
    p.update({"kalca.p": (.018 * wave(t, 1, .1), 0, -.006 + .006 * wave(t, 2)), "kalca": (0, .02 * s, 0), "gogus": (.02 * wave(t, 2, -.05), -.015 * s, .05 * look), "gobek.s": 1 + .018 * wave(t, 2, -.05), "kafa": (.02 * wave(t, 2), .05 * look, look), "biyik": (0, .1 * darbe(t, .4, .47) - .1 * darbe(t, .45, .52), 0), "biyik.p": (0, 0, .012 * darbe(t, .4, .52)),
        "kapak.p": kirp(t, .1, .47, .52, .86, sure=.028), "kufe": (.015 * wave(t, 2, -.15), .012 * s, 0), "yigin.s": .02, "para.s": .02, "terazi": (0, .05 * wave(t, 1, .1), 0)})
    uzan(p, "sol", arti(HL, (0, 0, .012 * wave(t, 2, -.1)))); uzan(p, "sag", arti(HR, (0, 0, .012 * wave(t, 2, -.1))))
    for n, q in (("kefe_sol", .1), ("kefe_sag", .25)): p[n] = (.05 * wave(t, 2, q), -.05 * wave(t, 1, .1) + .04 * wave(t, 2, q), 0)
    return p
def work(t):
    """Keseden üç para çıkarır, kefeye tek tek bırakır, dengeyi gözler, onaylar, parayı keseye döker."""
    p = idle(t); e = key(t, (0, 0), (.08, 1), (.9, 1), (1, 0))
    L_ = arti(HL, (-.09, -.03, .06), e); pan = V(*L_) + V(-.14, 0, -.13); drops = (.20, .36, .52)
    path = [(0, HR), (.07, KESE), (.10, arti(KESE, (0, .01, -.05)))]
    for k, d in enumerate(drops): path += [(d - .02, tuple(pan)), (d + .01, tuple(pan))] + ([(d + .08, KESE), (d + .10, arti(KESE, (0, .01, -.05)))] if k < 2 else [])
    path += [(.62, (-.3, -.44, .86)), (.74, (-.3, -.44, .86)), (.80, tuple(pan + V(-.02, 0, -.02))), (.84, tuple(pan + V(-.02, 0, -.02))), (.90, KESE), (.93, KESE), (1, HR)]
    h = yol(t, *path); carry = max(1.0 if a <= t < d else .02 for a, d in ((.10, .20), (.29, .36), (.45, .52))); back = .84 <= t < .92
    n = sum(t >= d for d in drops) if t < .84 else 0
    tilt = key(t, (.0, .16), (.2, .16), (.24, .10), (.36, .10), (.40, .04), (.52, .04), (.57, -.05), (.62, .025), (.68, -.01), (.72, 0), (.84, 0), (.9, .2), (1, .05 * wave(0, 1, .1))) * e
    look = key(t, (0, 0), (.08, .15), (.17, -.2), (.25, .05), (.33, -.2), (.41, .05), (.49, -.25), (.8, -.25), (.9, .1), (1, 0)); nod = darbe(t, .68, .72) + darbe(t, .72, .77)
    p.update({"gogus": (.05 * e + .02 * wave(t, 3), 0, .10 * e), "kafa": (.2 * e + .10 * nod, .08 * e, -look), "kapak.p": kirp(t, .15, .44, .78, .95, sure=.02), "biyik": (0, .10 * wave(t, 6) * darbe(t, .54, .72), 0), "biyik.p": (0, 0, .012 * nod),
        "para.s": carry if not back else 1.0, "yigin.s": max(.02, (.0, .8, .93, 1.05)[n] if n else .02), "terazi": (0, tilt, 0), "kefe_sol": (.05 * wave(t, 3), -tilt, 0), "kefe_sag": (.10 * sum(darbe(t, d, d + .08) for d in drops) + .05 * wave(t, 3, .2), -tilt, 0),
        "kese": (.12 * sum(darbe(t, d, d + .06) for d in (.07, .27, .43, .89)), .06 * wave(t, 4), 0), "ust_yuk": (0, .02 * wave(t, 2), 0)})
    uzan(p, "sol", L_); uzan(p, "sag", h, (key(t, (.17, 0), (.2, .5), (.22, 0)) if t < .3 else 0, 0, .35 * e))
    return p
def greet(t):
    """Kasketini kaldırıp eğilir; küfede ne varsa şıngırdar."""
    v = key(t, (0, 0), (.25, 1), (.68, 1), (1, 0)); bow = key(t, (.18, 0), (.42, 1), (.6, 1), (.85, 0)); j = key(t, (.3, 0), (.42, 1), (.55, -.6), (.68, .35), (.8, -.15), (1, 0)); p = idle(0)
    hat = key(t, (.2, 0), (.38, 1), (.62, 1), (.8, 0))
    hand = yol(t, (0, HR), (.22, (-.33, -.22, 1.52)), (.38, (-.42, -.24, 1.66)), (.62, (-.42, -.24, 1.66)), (.8, (-.33, -.22, 1.52)), (1, HR))
    p.update({"kalca": (.10 * bow, 0, 0), "kalca.p": (0, .03 * bow, -.02 * bow), "gogus": (.16 * bow, 0, -.05 * v), "kafa": (.12 * bow - .1 * v, .10 * v, 0), "biyik.p": (0, 0, .014 * v), "biyik": (0, .1 * j, 0), "kapak.p": (0, -.05 * bow, 0),
        "sapka.p": arti((0, 0, 0), (-.14, -.03, .15), hat), "sapka": (-.15 * hat, -.5 * hat, 0), "puskul": (.5 * j, .5 * hat, 0), "gobek.s": 1 + .03 * j, "kufe": (.05 * j, .02 * j, 0), "ust_yuk": (.05 * j, .04 * j, 0), "tava": (.7 * j - .2 * bow, .2 * abs(j), 0), "fener": (.45 * j - .25 * bow, .2 * j, 0), "ibrik": (.5 * j - .2 * bow, -.2 * abs(j), 0),
        "anahtar": (.3 * j - .2 * bow, .2 * j, 0), "kese": (.2 * j, 0, 0), "etek_on": (-.1 * bow, 0, 0), "etek_ark": (.08 * j, 0, 0), "terazi": (0, .05 * wave(0, 1, .1) + .2 * j, 0), "kefe_sol": (.3 * j, -.2 * j, 0), "kefe_sag": (.25 * j, -.2 * j, 0)})
    uzan(p, "sol", arti(HL, (.06, .02, -.03), v)); uzan(p, "sag", hand, kutup=(-.7, .1, -.4)); return p
for n, sec, f in (("idle", 3.6, idle), ("work", 5.0, work), ("greet", 1.3, greet)): clip(arm, n, sec, bas(f, -.08))
export_rig(arm, body, "assets/models/MDL_032.glb", 9000 if FAST else 4500)
