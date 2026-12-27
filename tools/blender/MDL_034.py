"""MDL_034 Bilge Rıfat (boyanmış, iskeletli). Ön yüz -Y, sağ el -X. Klipler: idle work greet.
Diyarın çöküşünü yıldızlardan okuyan son kişi. Cübbesindeki takımyıldızlar çökmeden önceki göktür; sönük yıldızlar yıkılan köylerdir."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from koylu import *

reset(34)
HL, HR = (.3, -.5, .74), (-.46, -.38, .92)
K = V(.24, -.58, .80) # kitabın sırtı
Y = V(-.40, -.40, 1.70) # asanın ucundaki yıldız
arm = rig({
    "kok": (None, (0, 0, 0)), "kalca": ("kok", (0, .04, .5)), "gogus": ("kalca", (0, .03, .74)), "kafa": ("gogus", (0, -.17, 1.06)), "kapak": ("kafa", (0, -.42, 1.17)), "gozluk": ("kafa", (0, -.47, 1.13)), "sakal": ("kafa", (0, -.4, 1.03)), "sakal2": ("sakal", (0, -.46, .8)), "sakal3": ("sakal2", (0, -.46, .56)), "kavuk": ("kafa", (0, -.22, 1.3)), "kas": ("kafa", (0, -.45, 1.25)),
    "kol_sol": ("gogus", (.2, -.06, .97)), "dirsek_sol": ("kol_sol", (.37, -.16, .74)), "el_sol": ("dirsek_sol", HL), "kitap": ("el_sol", tuple(K)), "sayfa": ("kitap", tuple(K + V(0, 0, .03))), "zincir": ("kalca", (.17, -.28, .55)),
    "kol_sag": ("gogus", (-.2, -.06, .97)), "dirsek_sag": ("kol_sag", (-.39, -.1, .76)), "el_sag": ("dirsek_sag", HR), "asa": ("el_sag", HR), "yildiz": ("asa", tuple(Y)), "halka_a": ("asa", tuple(Y)), "halka_b": ("asa", tuple(Y)),
    "etek_on": ("kalca", (0, -.2, .56)), "etek_ark": ("kalca", (0, .24, .56)), "rulo": ("gogus", (0, .3, .8)), "saat": ("kalca", (-.28, -.22, .56)),
})
ROBE = paint("cuppe", "17162f", "34335f", "6a6a9e", scale=1.5, stroke=(2.4, 2.4, .35), bump=.3, edge=.6, stain="4a1a5a")
CAPE = paint("harmani", "3a2238", "74506e", "b28ea4", scale=1.7, stroke=(2, 2, .5), bump=.35, edge=.6)
LINING = paint("astar", "4a3a1a", "a88a4a", "e8cc8a", scale=2.5, edge=.6)
WHITE = paint("sarik", "8e8a9a", "dcd8dc", "fffaf2", scale=2, stroke=(1, 1, 3), bump=.45, edge=.6)
BEARD = paint("sakal", "8f8c9e", "d6d4de", "ffffff", scale=2.6, stroke=(4, 4, .35), bump=.8, edge=.7)
SKIN = paint("ten", "dc8c68", "f6b48e", "ffd4b0", scale=1.6, bump=.08, edge=.1)
HAND = paint("el", "a8604a", "e0a080", "fcc8a4", scale=2.6, bump=.2, edge=.35)
WOOD = paint("asa", "2a1a16", "6a4a38", "a8805c", scale=3, stroke=(3, 3, .3), bump=.6, edge=.8)
LEATHER = paint("cilt", "2c1014", "6a2c34", "a85a56", scale=3, edge=.9)
PAGE = paint("sayfa", "b89c68", "ecd9ac", "fff4d4", scale=2.4, bump=.15, edge=.4)
BRASS = paint("pirinc", "5e3f10", "c89632", "ffe08a", scale=4, edge=1.0)
SILVER = paint("gumus", "4a5068", "a4acc4", "f0f4ff", scale=4, edge=1.0)
IRON = paint("demir", "1a1c26", "4a4e5e", "8a8c9c", scale=4, edge=.35)
STAR, MOON = light("yildiz", "a8dcff"), light("ay", "ffe2a0")

# ---------- Yüzey resimleri: gök haritası
G, S_ = "f0cc72", "dfe8ff"
c = Resim("silindir", (-1.25, 1.25), (.02, .8), merkez=(0, .05, 0), r=.38)
c.poly([(-1.25, .05), (1.25, .05), (1.25, .17), (-1.25, .17)], "0e1030", .85)
for z in (.045, .175): c.line([(-1.25, z), (1.25, z)], .008, G); 
for k in range(-10, 11): # Etekte ayın evreleri; dolunay yalnız önde
    x = k * .118; ph = abs(k) / 10; c.oval(x, .11, .032, .032, G); c.oval(x + (.062 - .062 * ph) * (1 if k >= 0 else -1) + (0 if k else .2), .11, .031 if k else 0, .031 if k else 0, "0e1030") if k else c.oval(0, .11, .02, .02, "fff0b8")
    c.star(x + .059, .11, .01, S_, 4, .3)
for pts in (((-1.05, .3), (-.95, .42), (-.82, .38), (-.72, .5), (-.6, .47)), ((-.42, .3), (-.34, .4), (-.44, .52), (-.3, .56)), ((.3, .28), (.42, .36), (.38, .5), (.52, .56), (.6, .44), (.42, .36)), ((.75, .3), (.85, .42), (.98, .4), (1.08, .52), (.92, .56)), ((-.1, .26), (0, .34), (.1, .27))):
    c.line(pts, .005, S_, .75)
    for n, p in enumerate(pts): c.star(*p, .03 if n % 2 else .022, G if n != 2 else "5a5a78", 5 if n % 2 else 4) # üçüncü yıldız sönmüş
for k in range(70): c.star(R(-1.25, 1.25), R(.2, .75), R(.005, .011), R(0, 1) > .5 and G or S_, 4, .35)
for k in range(24): c.oval(R(-1.25, 1.25), R(.02, .06), R(.01, .04), .012, "2a2630", .6, .003)
isle(ROBE, c, .25, late=False)
c = Resim("silindir", (-1.1, 1.1), (.66, 1.12), merkez=(0, -.02, 0), r=.32)
for k in range(-6, 7): c.star(k * .165, .82 + .03 * (k % 2), .034 if k % 2 else .024, G, 8 if k % 2 else 5, .45)
c.line([(-1.1, .735), (1.1, .735)], .008, G); c.dash([(-1.1, .755), (1.1, .755)], .006, S_, .03)
isle(CAPE, c, .25)
c = Resim("silindir", (-.8, .8), (1.2, 1.6), merkez=(0, -.2, 0), r=.25) # Kavuğun kapitone dikişi ve gümüş iplik
for k in range(-8, 9): c.dash([(k * .1, 1.2), (k * .1, 1.6)], .006, G, .022); c.star(k * .1 + .05, 1.45, .014, S_, 4, .35)
Q = paint("kavuk", "1c1c3c", "40447a", "8488b4", scale=1.8, bump=.3, edge=.6); isle(Q, c, .3)
soft_, sharp_ = Resim("on", (-.24, .24), (.9, 1.4), ppm=1500), Resim("on", (-.24, .24), (.9, 1.4), ppm=1500)
yuz_ciz((soft_, sharp_), 1.17, goz=.08, iris="4a78a0", yas=1.0, agiz=False, buyuk=.95, yanak="e07a64", kapak=.22)
for q in ((-.13, 1.08), (.15, 1.21), (.12, 1.07)): soft_.oval(*q, .012, .01, "b06a4a", .6, .002) # yaş lekeleri
isle(SKIN, soft_, yon=(0, -1, 0)); isle(SKIN, sharp_, late=True, yon=(0, -1, 0))
c = Resim("ust", (-.02, .5), (-.75, -.42), ppm=1600) # Açık sayfa: solda yazı, sağda sönen yıldızın çizimi
for k in range(9): c.line([(.045, -.475 - k * .022), (.045 + R(.12, .165), -.475 - k * .022)], .006, "4a3020", .85)
c.oval(.06, -.478, .016, .016, "a83a3a")
for r_ in (.075, .05, .024): c.line([(.345 + math.cos(a) * r_, -.575 + math.sin(a) * r_) for a in [math.tau * k / 24 for k in range(25)]], .004, "38406a")
c.star(.345, -.575, .03, "b0762a", 8, .4); [c.oval(.345 + math.cos(a) * q, -.575 + math.sin(a) * q, .009, .009, "38406a") for a, q in ((.6, .075), (2.4, .05), (4.4, .075))]
isle(PAGE, c, late=False, yon=(0, 0, 1), esik=.3)

LEAF = paint("yaprak", "b89c68", "ecd9ac", "fff4d4", scale=2.4, bump=.15, edge=.4); isle(LEAF, c, yon=(0, 0, 1), esik=.3)
c = Resim("ust", (0, .3), (-.75, -.42), ppm=1600); c.poly([(0, -.75), (.3, -.75), (.3, -.42), (0, -.42)], "e2cfa2") # yaprağın arka yüzü: çevrilince üste gelir
for k in range(9): c.line([(.085, -.475 - k * .022), (.085 + R(.09, .14), -.475 - k * .022)], .005, "4a3020", .8)
isle(LEAF, c, late=True, yon=(0, 0, -1), esik=.2)

# ---------- Gövde: iki büklüm
P = []
def b(o, how, ring=0): P.append(bind(o, how, ring)); return o
def lean(z): return (0, key(z, (0, .03), (.45, .06), (.7, .08), (.88, .02), (1.0, -.09), (1.08, -.16)))
robe = kumas([(.43, .035), (.405, .14), (.375, .28), (.345, .44), (.325, .58), (.325, .74), (.31, .88), (.24, .99), (.13, 1.06)], ROBE, 24, 8, .085, .02, .92, lean=lean)
P.append(yumusat(bind(robe, etek(.56, .15))))
b(kumas([(.345, .7), (.345, .8), (.315, .92), (.24, 1.01), (.14, 1.07)], CAPE, 20, 9, .06, .035, .98, lean=lean), "gogus")
b(put(lathe([(.17, 0), (.2, .035), (.17, .08)], LINING, 12, .006), (0, -.15, 1.0), (.35, 0, 0)), "gogus")
b(put(lathe([(.335, -.03), (.345, 0), (.335, .03)], LINING, 16, .003), (0, .07, .555), scale=(1, .94, 1)), "kalca")
b(put(block((.075, .03, .075), BRASS, 0, 0, .012), (-.02, -.262, .555)), "kalca")
for s, n in ((1, "sol"), (-1, "sag")):
    b(boru([(V(s * .13, -.2, .05), .065), (V(s * .14, -.38, .045), .06), (V(s * .145, -.46, .07), .03), (V(s * .145, -.47, .12), .006)], LEATHER, 6), "kok") # ucu kıvrık terlik
    E, H = iskelet._heads["dirsek_" + n], iskelet._heads["el_" + n]; w = (H - E).normalized()
    b(boru([(V(s * .13, -.05, 1.0), .08), (V(s * .23, -.07, .94), .095), (V(s * .31, -.1, .85), .1), (E + V(0, .01, .0), .11), (E + w * .13 - V(0, 0, .015), .13), (E + w * .25 - V(0, 0, .03), .155), (E + w * .26 - V(0, 0, .02), .10)], ROBE, 9, rough=.004), chain(["gogus", "kol_" + n, "dirsek_" + n], .07), 9)
    b(boru([(E + w * .225 - V(0, 0, .03), .158), (E + w * .262 - V(0, 0, .03), .162), (E + w * .263 - V(0, 0, .03), .13)], LINING, 9), "dirsek_" + n)
    b(boru([(E + w * .2, .042), (H - w * .02, .036)], HAND, 6), "dirsek_" + n)
    for q in el(H, HAND, s, (0, -1, 0) if s < 0 else (-.1, -1, .1), kavra=s < 0, buyuk=1.05): b(q, "el_" + n)
# ---------- Kafa
C = V(0, -.21, 1.165)
face = join([bind(put(orb(.215, SKIN, 3, 0, scale=(1, .97, 1.05)), C), "kafa"), bind(boru([(C + V(0, -.19, .035), .022), (C + V(0, -.245, -.012), .036), (C + V(0, -.25, -.05), .034), (C + V(0, -.2, -.066), .012)], SKIN, 6), "kafa")] + [bind(put(orb(.055, SKIN, 1, 0, scale=(.5, .8, 1.25)), C + V(s * .215, .02, -.01)), "kafa") for s in (-1, 1)], "yuz")
kapak = kapaklar(1.17, .08, ("dc8c68", "f6b48e", "ffd4b0"), .95, -.365)
for s in (-1, 1):
    b(boru([(C + V(s * .035, -.215, .14), .012), (C + V(s * .09, -.21, .124), .024), (C + V(s * .16, -.16, .082), .018), (C + V(s * .225, -.13, .02), .005)], BEARD, 5), "kas") # aşağı sarkan uzun kaş
    b(boru([(C + V(s * .01, -.225, -.082), .02), (C + V(s * .06, -.232, -.1), .032), (C + V(s * .115, -.215, -.15), .026), (C + V(s * .14, -.21, -.235), .006)], BEARD, 5), "sakal") # bıyık
    b(boru([(C + V(s * .2, .02, .06), .045), (C + V(s * .215, .02, -.08), .06), (C + V(s * .19, .0, -.19), .03)], BEARD, 5), "kafa")
    # Yumurta büyüklüğünde gözlük: burnun ucunda
    b(boru([(C + V(s * .062 + math.cos(a) * .04, -.262, -.022 + math.sin(a) * .036), .0065) for a in [math.tau * k / 8 for k in range(9)]], BRASS, 3), "gozluk"); b(boru([(C + V(s * .1, -.258, -.015), .005), (C + V(s * .205, -.05, .02), .005)], BRASS, 3), "gozluk")
b(boru([(C + V(-.025, -.264, -.018), .006), (C + V(0, -.275, -.008), .006), (C + V(.025, -.264, -.018), .006)], BRASS, 3), "gozluk")
b(put(orb(.1, BEARD, 1, .008, scale=(1.7, .7, .8)), C + V(0, -.12, -.15)), "sakal")
b(boru([(V(0, -.36, 1.05), .13), (V(0, -.425, .95), .145), (V(-.01, -.45, .8), .13), (V(-.02, -.455, .66), .105), (V(-.03, -.45, .53), .075), (V(-.02, -.455, .42), .045), (V(.01, -.47, .34), .006)], BEARD, 8, .5, .006), chain(["sakal", "sakal2", "sakal3"], .1))
for x, z0, z1 in ((.07, .93, .62), (-.085, .92, .56)): b(boru([(V(x, -.455, z0), .006), (V(x * 1.05, -.475, z0 - .07), .03), (V(x * 1.15, -.5, (z0 + z1) / 2), .036), (V(x * .8, -.49, z1), .005)], BEARD, 5), chain(["sakal", "sakal2", "sakal3"], .1)) # ayrı tutamlar
b(boru([(V(-.028, -.45, .545), .084), (V(-.03, -.45, .515), .078)], BRASS, 8, .56), "sakal3") # sakal halkası: her on yılda bir
# Kavuk: sarılı beyaz tülbent, kapitone tepe, gümüş kutup yıldızı iğnesi
b(put(lathe([(.21, 0), (.262, .035), (.27, .075), (.24, .115)], WHITE, 14, .008, 6), C + V(0, .01, .105), (-.12, 0, 0)), "kavuk")
b(put(lathe([(.225, 0), (.262, .05), (.262, .11), (.2, .165), (.09, .185), (.02, .19)], Q, 14, .004), C + V(0, .03, .2), (-.12, .04, 0)), "kavuk")
b(boru([(C + V(-.24, -.08, .15), .034), (C + V(-.1, -.235, .19), .036), (C + V(.08, -.235, .225), .032), (C + V(.2, -.13, .235), .012)], WHITE, 5), "kavuk")
b(put(orb(.02, BRASS, 1, 0), C + V(0, .02, .395)), "kavuk")
def yildiz_(r, mat, n=5, kal=.35):
    bm = bmesh.new(); rim = [bm.verts.new((math.sin(math.pi * k / n) * r * (.42 if k % 2 else 1), 0, math.cos(math.pi * k / n) * r * (.42 if k % 2 else 1))) for k in range(2 * n)]; f, k_ = bm.verts.new((0, -r * kal, 0)), bm.verts.new((0, r * kal, 0))
    for k in range(2 * n): bm.faces.new((rim[k], rim[(k + 1) % (2 * n)], f)); bm.faces.new((rim[(k + 1) % (2 * n)], rim[k], k_))
    return make(bm, mat, sharp=15)
b(put(yildiz_(.042, SILVER, 4, .4), C + V(.0, -.285, .215)), "kavuk")
# ---------- Kitap: kemere zincirli, çünkü tek nüsha
def kit(o): return b(o, "kitap")
kit(put(block((.36, .25, .022), LEATHER, 0, 0, .006), K + V(0, 0, -.008)))
for s in (-1, 1): # yaprak kümeleri: sırta doğru kabarık
    bm = bmesh.new(); xs = ((.004, .018), (.05, .04), (.11, .034), (.165, .02)); top = [[bm.verts.new((K.x + s * x, K.y + y, K.z + z)) for x, z in xs] for y in (-.112, .112)]; bot = [[bm.verts.new((K.x + s * x, K.y + y, K.z + .003)) for x, z in xs] for y in (-.112, .112)]
    for q in range(3): bm.faces.new((top[0][q], top[0][q + 1], top[1][q + 1], top[1][q])); bm.faces.new((bot[0][q], bot[0][q + 1], top[0][q + 1], top[0][q])); bm.faces.new((bot[1][q], bot[1][q + 1], top[1][q + 1], top[1][q]))
    bm.faces.new((top[0][3], bot[0][3], bot[1][3], top[1][3])); o = make(bm, PAGE, sharp=50)
    if sum(p.normal.z * p.area for p in o.data.polygons) < 0: o.data.flip_normals()
    kit(o); kit(put(block((.035, .035, .03), BRASS, 0, 0, 0), K + V(s * .168, -.112, -.008))); kit(put(block((.035, .035, .03), BRASS, 0, 0, 0), K + V(s * .168, .112, -.008)))
for d, ust in ((0, -1), (.003, 1)): # çevrilen yaprak (sağ sayfada bekler): iki yüzü ayrı boyanır
    bm = bmesh.new(); f_ = [[bm.verts.new((K.x - x, K.y + y, K.z + z + d)) for x, z in ((.002, .034), (.06, .047), (.12, .040), (.162, .028))] for y in (-.108, .108)]
    for q in range(3): bm.faces.new((f_[0][q], f_[1][q], f_[1][q + 1], f_[0][q + 1]))
    o = make(bm, LEAF, sharp=80)
    if sum(p.normal.z for p in o.data.polygons) * ust < 0: o.data.flip_normals()
    b(o, "sayfa")
b(boru([(K + V(.01, -.1, .035), .008), (K + V(.02, -.14, .02), .01), (K + V(.03, -.15, -.07), .012), (K + V(.025, -.15, -.13), .003)], LEATHER, 4, .3), "kitap") # ayraç
A_, B_ = V(.17, -.28, .55), K + V(.12, -.12, -.015); n_ = 7 # zincir: baklalar tek tek
for k in range(n_):
    t = (k + .5) / n_; q = A_.lerp(B_, t) - V(0, 0, .17 * math.sin(math.pi * t)); d = V(math.cos(k * 1.57), 0, math.sin(k * 1.57) * .3); u_ = ((A_.lerp(B_, t + .02) - V(0, 0, .17 * math.sin(math.pi * (t + .02)))) - q).normalized(); v_ = u_.cross(V(1, 0, 0) if k % 2 else V(0, 1, .4)).normalized()
    b(boru([(q + u_ * math.cos(a) * .036 + v_ * math.sin(a) * .02, .009) for a in [math.tau * j / 6 for j in range(7)]], IRON, 3, cap=False), lambda co, t=t: {"zincir": 1 - t, "kitap": t} if .15 < t < .85 else {"zincir" if t < .5 else "kitap": 1.0}, ring=21)
# ---------- Asa: üç kez kırılmış, üç kez sarılmış
b(boru([(V(-.50, -.43, .01), .026), (V(-.47, -.42, .3), .03), (V(-.51, -.42, .6), .031), (V(-.46, -.44, .92), .03), (V(-.50, -.42, 1.2), .032), (V(-.55, -.4, 1.45), .034), (V(-.55, -.4, 1.68), .032), (V(-.49, -.4, 1.86), .029), (V(-.38, -.4, 1.93), .024), (V(-.29, -.4, 1.88), .016), (V(-.28, -.4, 1.81), .006)], WOOD, 7, rough=.008), "asa")
b(boru([(V(-.54, -.4, 1.5), .02), (V(-.62, -.38, 1.58), .014), (V(-.64, -.37, 1.67), .004)], WOOD, 4), "asa")
for z, x in ((.58, -.508), (1.2, -.5), (1.42, -.545)): b(boru([(V(x, -.42 + (z > 1.3) * .018, z - .03), .037), (V(x, -.42 + (z > 1.3) * .018, z + .03), .037)], LINING, 6), "asa")
b(put(lathe([(.034, 0), (.036, .05)], IRON, 7, 0), (-.5, -.43, .0)), "asa"); b(boru([(V(-.38, -.4, 1.92), .005), (Y + V(0, 0, .06), .005)], SILVER, 3), "asa")
import mathutils
NA, NB = V(.35, -.2, 1).normalized(), V(-.6, .25, .8).normalized()
def halka(n, r, mat):
    x = n.orthogonal().normalized(); y = n.cross(x); return boru([(Y + (x * math.cos(a) + y * math.sin(a)) * r, .006) for a in [math.tau * k / 12 for k in range(13)]], mat, 3, cap=False), x, y
ha, xa, ya = halka(NA, .115, BRASS); hb, xb, yb = halka(NB, .145, SILVER)
b(ha, "halka_a"); b(hb, "halka_b"); b(put(orb(.024, LEATHER, 1, 0), Y + xa * .115), "halka_a"); b(put(orb(.028, Q, 1, 0), Y + xb * .145), "halka_b"); b(put(orb(.016, BRASS, 1, 0), Y - yb * .145), "halka_b")
glow = [bind(put(yildiz_(.085, STAR, 5, .4), Y), "yildiz"), bind(put(orb(.017, MOON, 1, 0), Y - ya * .115), "halka_a")]
# ---------- Sırtta yıldız haritaları, belde durmuş kum saati
for x, z, r, l, m in ((-.06, .84, .05, .62, LEATHER), (.055, .87, .04, .5, PAGE), (0, .93, .036, .44, PAGE)):
    b(put(lathe([(r * .8, -l / 2), (r, -l / 2 + .01), (r, l / 2 - .01), (r * .8, l / 2)], m, 7, 0), (x * .6, .43 + x * .6, z), (0, 1.2, .0)), "rulo")
b(boru([(V(-.17, .44, .74), .056), (V(-.13, .44, .76), .056)], BRASS, 7), "rulo"); b(boru([(V(.2, .42, .98), .014), (V(.26, .2, .97), .014), (V(.24, -.1, .98), .014)], LEATHER, 4), "gogus"); b(boru([(V(-.22, .42, .74), .014), (V(-.33, .2, .8), .014), (V(-.29, -.1, .9), .014)], LEATHER, 4), "gogus")
b(put(lathe([(.035, 0), (.035, .012), (.026, .014), (.028, .035), (.007, .055), (.028, .075), (.026, .096), (.035, .098), (.035, .11)], BRASS, 7, 0), (-.28, -.27, .4)), "saat"); b(boru([(V(-.28, -.24, .56), .006), (V(-.28, -.27, .5), .006)], IRON, 3), "saat")

AYRI = ("kol_", "dirsek_", "el_", "asa", "kitap", "sayfa", "halka", "zincir")
if FAST: print("en cok:", sorted([(len(o.data.polygons), n) for n, o in enumerate(P)], reverse=True)[:30], sum(len(o.data.polygons) for o in P + glow + [face, kapak]))
def kume(o): n = [g.name for g in o.vertex_groups]; return "yaprak" if "sayfa" in n else "kollar" if any(x.startswith(AYRI) for x in n) else "kafalik" if any(x.startswith(("kafa", "kavuk", "kas", "gozluk", "sakal")) for x in n) else "govde"
rest = [join(v, k) for k, v in {k: [o for o in P if kume(o) == k] for k in ("govde", "kollar", "kafalik", "yaprak")}.items()] + [kapak]
pisir(rest + [face], "bilge", [face], 1.5)
body = join(rest + [face] + glow, "bilge")

# ---------- Klipler
def don(n, a): return tuple(mathutils.Quaternion(n, a).to_euler('XYZ'))
def gok(t, tur=1, ek=0.0):
    """Yıldız yavaşça döner, iki halka ters yönde yörüngede."""
    return {"yildiz": (.12 * wave(t, 1), 0, math.tau * t * tur + ek), "yildiz.p": (0, 0, .012 * wave(t, 1, .1)), "yildiz.s": 1 + .07 * wave(t, 3), "halka_a": don(NA, math.tau * t * tur + ek), "halka_b": don(NB, -math.tau * t * tur - ek)}
def tutam(t, k=1.0): return {"sakal": (.02 * wave(t, 1), 0, .02 * wave(t, 1, .1)), "sakal2": (.04 * wave(t, 1, -.12) * k, 0, .05 * wave(t, 1, -.1) * k), "sakal3": (.07 * wave(t, 1, -.24) * k, 0, .09 * wave(t, 1, -.2) * k)}
def idle(t):
    """Ağır ağır soluk alır, okurken uyuklar gibi olur, irkilip göğe bakar."""
    s = wave(t); doze = key(t, (.05, 0), (.42, 1), (.5, 1), (.55, 0)); up = key(t, (.5, 0), (.6, 1), (.8, 1), (.95, 0)); p = gok(t); p.update(tutam(t))
    p.update({"kalca.p": (.01 * s, 0, -.005 + .005 * wave(t, 2)), "gogus": (.025 * wave(t, 2, -.05) + .05 * doze - .05 * up, 0, 0), "gogus.p": (0, 0, .006 * wave(t, 2)), "kafa": (.16 * doze - .2 * up, .03 * s, .1 - .3 * up), "kapak.p": (0, -.05 * max(key(t, (.34, 0), (.40, 1), (.5, 1), (.53, 0)), max(0, 1 - abs(t - .1) / .025), max(0, 1 - abs(t - .7) / .025), max(0, 1 - abs(t - .92) / .025)), 0),
        "gozluk.p": (0, -.004 * doze, -.012 * doze), "kas": (-.05 * up, 0, 0), "kas.p": (0, 0, .012 * up), "kavuk": (.02 * doze, .015 * s, 0), "etek_on": (.015 * s, 0, 0), "etek_ark": (.025 * wave(t, 1, -.1), 0, 0), "saat": (.08 * wave(t, 2, .1), .08 * s, 0), "zincir": (.05 * wave(t, 2, .2), .05 * s, 0), "rulo": (.015 * wave(t, 2, -.1), 0, 0), "sayfa": (0, -.05 + .05 * wave(t, 3, -.25), 0)})
    uzan(p, "sol", arti(HL, (0, 0, .01 * wave(t, 2, -.1) - .02 * doze)), (0, .03 * s, 0)); uzan(p, "sag", arti(HR, (0, 0, .004 * wave(t, 2))), (.012 * s, .012 * wave(t, 1, .2), 0)); return p
def work(t):
    """Satırları mırıldanarak okur; yıldız parlayınca sayfa kendi kendine döner; başını sallar, asasını iki kez yere vurur, halkalar hızlanır."""
    p = idle(0); e = key(t, (0, 0), (.08, 1), (.9, 1), (1, 0)); mut = (key(t, (.06, 0), (.1, 1), (.26, 1), (.3, 0)) + key(t, (.44, 0), (.48, 1), (.56, 1), (.6, 0))) * wave(t, 17); line = wave(t, 5, .1) * key(t, (.05, 0), (.1, 1), (.52, 1), (.58, 0))
    turn = key(t, (.27, 0), (.42, 1)); fl = darbe(t, .26, .46); lift = key(t, (.60, 0), (.655, 1), (.685, 0)) + key(t, (.70, 0), (.745, 1), (.775, 0)); hits = darbe(t, .68, .74) + darbe(t, .77, .85); spin = key(t, (0, 0), (.6, .25), (.95, 1)) # halkalar tam tur atar
    p.update(gok(0, 1, math.tau * 2 * spin)); p.update(tutam(t))
    p.update({"kalca.p": (0, 0, -.004 + .012 * lift - .01 * hits), "gogus": (.05 * e + .02 * wave(t, 2) - .06 * key(t, (.56, 0), (.62, 1), (.85, 1), (.95, 0)), 0, .04 * line), "kafa": (.10 * e + .02 * mut - .22 * key(t, (.57, 0), (.63, 1), (.86, 1), (.96, 0)) + .06 * hits, 0, .1 + .22 * e * key(t, (.5, 1), (.62, -.9), (.85, -.9), (.95, 0)) + .09 * line), "sakal": (.05 * mut + .06 * hits, 0, .02 * mut), "sakal2": (.04 * wave(t, 2, -.1) + .08 * hits, 0, .05 * wave(t, 1)), "kapak.p": kirp(t, .05, .24, .43, .6, .9, sure=.018),
        "gozluk.p": (0, 0, .004 * mut), "kas.p": (0, 0, .014 * fl + .01 * hits), "sayfa": (0, 2.55 * turn - .05 * (1 - turn) + .1 * wave(t, 6) * fl, 0) if t < .97 else (0, 0, 0), "yildiz.s": 1 + .45 * fl + .6 * hits, "kitap": (0, .04 * wave(t, 2), 0), "saat": (.12 * hits + .05 * wave(t, 2), .06 * wave(t), 0), "zincir": (.10 * hits + .04 * wave(t, 3), .06 * wave(t), 0), "etek_on": (-.05 * hits, 0, 0), "etek_ark": (.05 * hits + .02 * wave(t), 0, 0), "rulo": (.05 * hits, 0, 0)})
    # Döngü sonunda yaprak görünmeden sağa geçer: iki sayfa da aynı resmi taşır.
    p["sayfa.s"] = 1 - .98 * key(t, (.9, 0), (.94, 1), (.96, 1), (.995, 0)); p["sayfa"] = (0, 2.55 * turn + .1 * wave(t, 6) * fl if t < .95 else -.05 + .05 * wave(0, 3, -.25), 0)
    uzan(p, "sol", arti(HL, (0, .0, .03 * e)), (0, .05 * line, 0)); uzan(p, "sag", arti(HR, (0, -.01 * lift, .10 * lift)), (-.06 * lift, 0, 0)); return p
def greet(t):
    """Başını kitaptan kaldırır, kaşları yükselir, asasını hafifçe kaldırıp selam verir; yıldız parlar."""
    v = key(t, (0, 0), (.28, 1), (.7, 1), (1, 0)); nod = darbe(t, .4, .7); j = key(t, (.2, 0), (.35, 1), (.5, -.5), (.65, .25), (1, 0)); p = idle(0); p.update(gok(0, 1, math.tau * key(t, (0, 0), (1, 1))))
    p.update({"gogus": (-.13 * v + .14 * nod, 0, .06 * v), "kafa": (-.22 * v + .34 * nod, .08 * v, .1 * (1 - v)), "kas.p": (0, 0, .022 * v), "gozluk.p": (0, 0, -.012 * v), "kapak.p": (0, -.05 * key(t, (.42, 0), (.48, 1), (.62, 1), (.68, 0)), 0), "sakal": (-.08 * j, 0, 0), "sakal2": (.18 * j, 0, .08 * j), "sakal3": (.3 * j, 0, .15 * j), "kavuk": (.05 * j, .04 * j, 0),
        "yildiz.s": 1 + .55 * nod + .15 * v, "zincir": (.2 * j, .1 * j, 0), "saat": (.3 * j, .1 * j, 0), "rulo": (.06 * j, 0, 0), "etek_on": (-.04 * v, 0, 0), "etek_ark": (.05 * j, 0, 0), "sayfa": (0, -.05 + .05 * wave(0, 3, -.25) + .3 * nod, 0)})
    uzan(p, "sol", arti(HL, (.03, .04, -.05), v), (0, .12 * v, 0)); uzan(p, "sag", arti(HR, (-.02, -.02, .11), v), (-.10 * v + .06 * nod, -.05 * v, 0)); return p
for n, sec, f in (("idle", 4.0, idle), ("work", 5.0, work), ("greet", 1.3, greet)): clip(arm, n, sec, bas(f, -.10))
export_rig(arm, body, "assets/models/MDL_034.glb", 9000 if FAST else 4500)
