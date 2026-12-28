"""MDL_104 Konak takımı (küçük): Yosunkapı Konağı'nın kendine özgü parçaları ve 2. perdenin görev nesneleri. Tek 1024 atlas: konak.
Zemin, fener, uzak silüet orman takımından (MDL_070), tezgâh, kazan ve kasalar köy takımından (MDL_031) gelir.
Konağın yasası: on üç kişilik sofra her gün kurulur. Ön yüz -Y."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from koylu import *
from parca import *
reset(104)
TAS = paint("tas", "1c2230", "4e5664", "98a09c", moss=.55, moss_color="4a7a4c", crack=.5, edge=.8, bump=.5); SIVA = paint("siva", "4a3a30", "a48a68", "e4d0a4", scale=.9, stroke=(1, 1, .6), moss=.3, moss_color="4a7a4c", crack=.35, edge=.5, stain="6a4a34")
KIRIS = paint("kiris", "1c1210", "523424", "966a44", scale=1.6, stroke=(2, 2, .4), bump=.7, edge=.8, moss=.15); YOSUN = paint("yosun", "12281c", "33623a", "84a854", scale=1.6, bump=.9, edge=.5, stain="6a6a2c"); PADAVRA = paint("padavra", "1a1a20", "444048", "7e7468", scale=1.6, stroke=(2.4, .5, 1), bump=.7, edge=.8, moss=.5, moss_color="4a7a4c")
TAHTA = paint("tahta", "2e1a10", "805430", "c89058", scale=1.7, stroke=(.4, 2.6, 2), bump=.6, edge=.8, stain="5a3018"); ORTU = paint("ortu", "5a1c1c", "a83c34", "e88868", scale=2, stroke=(2, .6, 1), edge=.5); KIL_ = paint("canak", "3a4a58", "8aa0a4", "e4ece0", scale=2.4, edge=1.0, bump=.15); CORBA = paint("corba", "8a4a10", "d88a2c", "ffd070", scale=5, edge=.2)
DERI = paint("deri", "24140e", "6a4226", "b07c4c", scale=3, edge=.8); DEMIR = paint("demir", "12141c", "3a3e4a", "8c9098", scale=2.4, edge=1, stain="8a4a28"); MUM = paint("mum", "a08a64", "ecdcb4", "fffbe4", scale=3, edge=.4); KAGIT = paint("kagit", "9a7e50", "e8d6a4", "fff6d4", scale=2, stroke=(.6, 2, 2), stain="a87a44", edge=.7); MUHUR = paint("muhur", "56090f", "b01e22", "f2705c", scale=2.2, edge=.8)
SAPKA = paint("sapka", "34183c", "7c3c74", "d08ab0", scale=1.6, edge=.7); SAP = paint("sap", "6a6458", "c8bfa0", "f8f0d4", scale=2, stroke=(2, 2, .4), edge=.4); SU = paint("su", "0a1626", "244a68", "8cc0d0", scale=1.2, edge=.1, bump=.1); KUMAS = paint("kumas", "18243c", "3a5480", "88a4cc", scale=2, stroke=(2.2, 2.2, .5), edge=.6, moss=.45, moss_color="4a7a4c"); OYUK = paint("oyuk", "08070c", "15121a", "241e28", edge=.05); MUREKKEP = paint("murekkep", "120c10", "2a1a1a", "4a3430", edge=.1); TEN = paint("ten", "6a7a78", "a4b0a4", "d4d8c4", scale=1.6, bump=.1, edge=.2, moss=.3, moss_color="4a7a4c"); GOK = paint("pul_gok", "1c3a70", "3f6cb0", "a8ccf0", scale=2, edge=.5)
PENCERE, ALEV, NUR = light("pencere", "ffa63c"), light("alev", "ffc861"), light("nur", "5fd4ff")
parca, isik = {}, {}
def ekle(ad, objs, lit=()): parca[ad] = join(list(objs), ad); isik[ad] = join(list(lit), ad + "_i") if lit else None
def B(size, mat, pos, rot=(0, 0, 0), rough=.012, bevel=.02): return put(solid(size, mat, rough, bevel), pos, rot)
def mantar(x, y, z, r, h, egik=0, sides=9): q = V(x, y, z); t = q + V(math.sin(egik) * h, 0, h); return [boru([(q, r * .34), (q.lerp(t, .5), r * .24), (t, r * .28)], SAP, 6), put(lathe([(r * .9, -.05 * r), (r, 0), (r * .86, r * .34), (r * .5, r * .6), (.01, r * .7)], SAPKA, sides, .01), t, (0, egik, 0))]
def alev(p, s=.05): return put(orb(s, ALEV, 1, 0, scale=(.7, .7, 1.7)), p)

# --- Konak gövdesi: 7,6 m; yosunlu çatı, içeriden yanan iki pencere, bacada çorba dumanının isi. Kirişlerde on iki çentik.
o, L = [], []; W, D, H = 7.4, 3.6, 2.7
o += [B((W, D, .5), TAS, (0, 0, .22), rough=.05, bevel=.05), B((W - .3, D - .3, H), SIVA, (0, 0, .4 + H / 2), rough=.03, bevel=0)]
for x in (-3.55, -1.2, 1.25, 3.55): o.append(B((.26, .22, H + .1), KIRIS, (x, -D / 2 + .1, .4 + H / 2), (0, R(-.02, .02), 0), .03))
for z in (.55, 1.85, H + .36): o.append(B((W - .1, .2, .2), KIRIS, (0, -D / 2 + .1, z), (0, R(-.01, .01), 0), .03))
for x, a in ((-2.4, .7), (2.4, -.7)): o.append(B((.14, .12, 1.5), KIRIS, (x, -D / 2 + .13, 1.2), (0, a, 0)))
for x in (-2.38, 2.4): # Kemerli pencere: perde aralık, içeride ışık
    L.append(put(plate([(-.42, 0), (.42, 0), (.42, .62), (.25, .84), (0, .92), (-.25, .84), (-.42, .62)], .03, PENCERE), (x, -D / 2 + .04, 1.98), (math.pi / 2, 0, 0)))
    o += [B((1.04, .16, .12), KIRIS, (x, -D / 2 - .02, 1.94)), B((.07, .08, .9), KIRIS, (x, -D / 2 + .0, 2.42)), B((.8, .08, .06), KIRIS, (x, -D / 2, 2.38))]
    for s in (-1, 1): o += [B((.4, .07, .86), PADAVRA, (x + s * .68, -D / 2 - .06, 2.42), (0, 0, s * .32)), put(plate([(-.13, 0), (.1, 0), (.02, .5), (-.13, .84)], .012, ORTU), (x + s * .3, -D / 2 + .0, 2.0), (math.pi / 2, 0, 0), (-s, 1, 1))]
    for k in range(4): o += mantar(x - .36 + k * .24, -D / 2 - .1, 1.99, R(.05, .09), R(.08, .16), R(-.2, .2), 7)
for s in (-1, 1): # Çatı: iki eğim, öne taşan; padavra sıraları ve yosun yastıkları
    for n in range(4):
        t = (n + .5) / 4; o.append(B((W + .7 - n * .06, .82, .12), PADAVRA if s > 0 or n % 2 == 0 else YOSUN, (R(-.05, .05), s * (2.35 - t * 2.35), H + .52 + t * 1.75), (-s * -.64, 0, R(-.008, .008)), .05, .03))
r_ = random.Random(3)
for k in range(17): x, t = r_.uniform(-3.7, 3.7), r_.uniform(.02, .95); o.append(put(orb(r_.uniform(.28, .55), YOSUN, 1, .05, scale=(1.3, .9, .34)), (x, -(2.35 - t * 2.35), H + .6 + t * 1.75), (.64, 0, r_.uniform(0, 3))))
for k in range(13): x = -3.7 + k * .62; o.append(boru([(V(x, -2.5, H + .5), .09), (V(x + .03, -2.58, H + .3), .06), (V(x, -2.56, H + .5 - r_.uniform(.35, .75)), .008)], YOSUN, 5)) # saçaktan sarkan
o.append(boru([(V(-W / 2 - .4, 0, H + 2.34), .16), (V(0, 0, H + 2.24), .17), (V(W / 2 + .4, 0, H + 2.38), .16)], KIRIS, 6, rough=.03))
o += [B((.8, .7, 2.3), TAS, (2.5, .5, H + 2.0), (0, .03, 0), .06, .05), B((.95, .85, .16), TAS, (2.55, .5, H + 3.15), (0, .05, 0), .03), B((.5, .4, .04), OYUK, (2.56, .5, H + 3.23))]
for x, y, z, r, h, a in ((-2.9, -.7, H + 1.75, .62, .9, -.18), (-2.0, -1.2, H + 1.4, .34, .5, .2), (-3.3, -1.6, H + 1.05, .24, .3, -.3), (.7, -.4, H + 2.1, .4, .5, .1), (1.2, -1.0, H + 1.6, .2, .3, .25)): o += mantar(x, y, z, r, h, a, 12)
for a, b_ in (((-3.7, -1.9, 0), (-3.4, -1.75, 2.2)), ((3.75, -1.85, 0), (3.5, -1.75, 1.7))): o.append(boru([(V(*a), .17), (V(*a).lerp(V(*b_), .4) + V(.12, -.1, 0), .12), (V(*b_), .05), (V(*b_) + V(.3, 0, .4), .01)], KIRIS, 6, rough=.03)) # köklenen köşe
o += [B((1.5, .1, .62), TAHTA, (0, -D / 2 - .32, 3.2), (.12, 0, .02), .015), boru([(V(-.6, -D / 2 - .1, 3.62), .02), (V(-.6, -D / 2 - .32, 3.5), .02)], DEMIR, 4), boru([(V(.6, -D / 2 - .1, 3.62), .02), (V(.6, -D / 2 - .32, 3.5), .02)], DEMIR, 4)] # tabela: zarf ve kanat
o += [B((.52, .03, .34), KAGIT, (0, -D / 2 - .385, 3.2), (.12, 0, .02), 0, .0), put(lathe([(.09, 0), (.07, .03)], MUHUR, 9, .004), (0, -D / 2 - .4, 3.18), (math.pi / 2 + .12, 0, 0))] + [boru([(V(s * .3, -D / 2 - .38, 3.2 + n * .1 - .08), .035), (V(s * (.62 - n * .06), -D / 2 - .4, 3.3 + n * .08 - .1), .008)], KAGIT, 4, .4) for s in (-1, 1) for n in range(3)]
for k in range(12): o.append(B((.02, .02, .13), KAGIT, (1.17 + (k % 4) * .035 + (k // 4) * .0, -D / 2 - .02, 1.0 + (k // 4) * .18), (0, .1 if k % 4 else 0, 0), 0, 0))
ekle("konak_govde", o, L)

# --- Kapı ve eşik: yosun saçaklı sundurma, açık kapıdan sızan ışık, eşikte bir çift yedek çizme (on ikinci ulak)
o, L = [], []
o += [B((1.9, 1.3, .22), TAS, (0, -.2, .1), rough=.04, bevel=.04), B((1.6, .5, .14), TAS, (.05, -1.0, .06), (0, 0, .04), .04, .04), B((1.3, .1, 2.2), OYUK, (0, .3, 1.3)), B((.2, .24, 2.3), KIRIS, (-.72, .22, 1.3), rough=.03), B((.2, .24, 2.3), KIRIS, (.72, .22, 1.3), rough=.03), B((1.75, .3, .24), KIRIS, (0, .2, 2.5), (0, .02, 0), .03)]
L.append(put(plate([(-.55, 0), (-.05, 0), (-.05, 2.1), (-.55, 2.1)], .02, PENCERE), (0, .24, .22), (math.pi / 2, 0, 0)))
for n in range(4): o.append(B((.27, .08, 2.08), TAHTA, (.02 + n * .2 * math.cos(.5), .08 - n * .2 * math.sin(.5) + .0, 1.27), (0, 0, -.5), .008))
o += [B((.7, .05, .09), DEMIR, (.35, -.14, z), (0, 0, -.5), .003, 0) for z in (.7, 1.85)] + [put(ring(.08, .018, DEMIR, 8), (.6, -.36, 1.2), (math.pi / 2, 0, -.5))]
for s in (-1, 1): o += [boru([(V(s * 1.05, -.95, 0), .09), (V(s * 1.02, -.93, 1.3), .075), (V(s * 1.05, -.95, 2.45), .085)], KIRIS, 6, rough=.02), boru([(V(s * 1.03, -.94, 1.9), .05), (V(s * .72, -.94, 2.42), .045)], KIRIS, 5)]
o += [B((2.6, 1.75, .12), PADAVRA, (0, -.5, 2.68), (.24, 0, .01), .04)] + [put(orb(r_.uniform(.2, .4), YOSUN, 1, .04, scale=(1.3, 1, .4)), (r_.uniform(-1.1, 1.1), r_.uniform(-1.1, .2), 2.76), (.24, 0, 0)) for _ in range(9)] + [boru([(V(-1.2 + k * .3, -1.32, 2.5), .06), (V(-1.2 + k * .3, -1.35, 2.5 - r_.uniform(.2, .55)), .006)], YOSUN, 4) for k in range(9)]
for x, a in ((-1.42, .1), (-1.2, -.12)): o += [put(lathe([(.09, 0), (.1, .14), (.13, .34), (.11, .34), (.05, .2)], DERI, 8, .008), (x, -.62, .12), (.05, 0, a)), put(solid((.17, .34, .12), DERI, .01, .04), (x, -.72, .07), (0, 0, a))]
o += [B((.6, .55, .1), TAS, (-1.31, -.64, .03), rough=.03)] + mantar(1.4, -.7, 0, .2, .3, .1) + mantar(1.62, -.5, 0, .12, .18, -.1)
F = V(-1.05, -1.12, 2.05); o += [put(lathe([(.09, 0), (.1, .03), (.08, .05)], DEMIR, 6, 0), F), put(lathe([(.11, 0), (.06, .08), (.02, .12)], DEMIR, 6, 0), F + V(0, 0, .26)), boru([(F + V(0, 0, .36), .01), (F + V(0, .08, .42), .012)], DEMIR, 4)] + [boru([(F + V(math.cos(a) * .08, math.sin(a) * .08, .03), .01), (F + V(math.cos(a) * .085, math.sin(a) * .085, .27), .01)], DEMIR, 3) for a in (.8, 2.3, 3.9, 5.5)]; L.append(alev(F + V(0, 0, .14), .055))
ekle("konak_kapi", o, L)

# --- On üç kişilik sofra: 5,2 m; on iki tabak temiz, on üçüncüsü dolu ve buharlı. Kaşıklar aynı yöne bakar.
o, L = [], []; Z = .86
for k in range(3): o.append(B((5.2, .33, .08), TAHTA, (R(-.05, .05), -.34 + k * .34, Z), (0, 0, R(-.006, .006)), .012))
for x in (-2.1, 0, 2.1): o += [B((.16, .8, .1), KIRIS, (x, 0, Z - .09)), B((.13, .13, .8), KIRIS, (x, -.28, .42), (.12, 0, 0)), B((.13, .13, .8), KIRIS, (x, .28, .42), (-.12, 0, 0))]
o += [B((5.3, .42, .02), ORTU, (0, 0, Z + .05), (0, 0, .004), .006, 0)] + [put(plate([(-.21, 0), (.21, 0), (.2, -.24), (.1, -.33), (0, -.26), (-.1, -.34), (-.2, -.24)], .014, ORTU, under=True), (s * 2.66, 0, Z + .05), (math.pi / 2, 0, s * math.pi / 2)) for s in (-1, 1)]
def tabak(x, y, dolu=False): out = [put(lathe([(.07, 0), (.135, .025), (.13, .035), (.06, .012)], KIL_, 9, 0), (x, y, Z + .045)), B((.022, .15, .012), DEMIR, (x + .17, y, Z + .05), (0, 0, .08), 0, 0), put(orb(.024, DEMIR, 1, 0, scale=(1, 1.4, .5)), (x + .175, y + .085, Z + .055))]; return out + ([put(lathe([(.095, 0), (.05, .01)], CORBA, 9, 0), (x, y, Z + .072))] if dolu else [])
for k in range(6): o += tabak(-2.2 + k * .82, -.37); o += tabak(-2.0 + k * .82, .37)
o += tabak(2.42, 0, True)
for s in (-1, 1): o += [B((4.9, .32, .07), TAHTA, (0, s * .98, .47), (0, 0, s * .01), .012)] + [B((.09, .26, .44), KIRIS, (x, s * .98, .22), rough=.01) for x in (-2.0, 0, 2.0)]
for x in (-1.45, .1, 1.5): # mum ve somun
    for k, (dx, h) in enumerate(((0, .17), (.08, .1), (-.07, .13))): o.append(put(lathe([(.034, 0), (.03, h)], MUM, 6, .004), (x + dx, .02 * k, Z + .06))); L.append(alev(V(x + dx, .02 * k, Z + .1 + h), .02))
    o.append(put(lathe([(.14, 0), (.13, .012)], DEMIR, 9, 0), (x, .01, Z + .055)))
o += [put(orb(.17, CORBA, 1, .01, scale=(1.3, .85, .55)), (-.65, 0, Z + .1)), put(lathe([(.17, 0), (.24, .1), (.23, .24), (.19, .24), (.17, .18)], DEMIR, 10, .004), (.78, 0, Z + .06)), put(lathe([(.19, 0), (.1, .01)], CORBA, 9, 0), (.78, 0, Z + .27)), boru([(V(.85, 0, Z + .28), .012), (V(.98, -.06, Z + .5), .01)], TAHTA, 4)]
o += [put(lathe([(.05, 0), (.07, .1), (.045, .2), (.055, .26)], KIL_, 8, 0), (-1.0, .1, Z + .06)), put(lathe([(.045, 0), (.05, .1), (.045, .1)], KIL_, 7, 0), (1.15, .1, Z + .06))]
ekle("konak_masa_13", o, L)

# --- Yosunlu yol direği: beş yön levhası; düşen köylerinki ters asılı
o, L = [], []; o.append(boru([(V(0, 0, 0), .15), (V(.03, 0, 1.4), .12), (V(-.02, 0, 3.0), .1)], KIRIS, 7, rough=.03)); o.append(put(lathe([(.42, 0), (.36, .16), (.2, .3)], TAS, 8, .06), (0, 0, 0)))
for n, (z, a, s, ters) in enumerate(((2.75, .3, 1, 0), (2.42, -.5, -1, 0), (2.08, .9, 1, 1), (1.76, -.15, -1, 0), (1.45, .45, 1, 1))):
    w = R(.85, 1.1); p = [(0, -.12), (w * .8, -.12), (w, 0), (w * .8, .12), (0, .12)]; g = [put(plate(p, .05, TAHTA if n % 2 else PADAVRA, .01, .006), (0, 0, 0))] + [put(solid((R(.05, .1), .03, .012), KAGIT, 0), (.16 + k * .13, R(-.02, .02), .056)) for k in range(5)] + [put(orb(.02, DEMIR, 1, 0), (.06, 0, .056))]
    o += turn(turn(turn(g, (-.12, 0, 0)), rot=(math.pi / 2, 0, 0)), (0, -.13, z), (0, (.12 if not ters else 1.25), a), (s, 1, 1) if s < 0 else 1)
o += [put(orb(r, YOSUN, 1, .03, scale=(1.2, 1, .7)), p) for r, p in ((.24, (0, 0, 3.0)), (.2, (.1, -.05, .3)), (.15, (-.13, -.06, 1.1)))] + [boru([(V(x, -.1, 2.95), .05), (V(x * 1.4, -.14, 2.95 - l), .006)], YOSUN, 4) for x, l in ((-.12, .5), (.1, .7), (0, .35))] + mantar(.33, -.18, 0, .13, .2, .2)
ekle("direk_yosun", o)

# --- At yalağı: atlar mantar oldu, su duruyor. Üstünde açılmamış bir kâğıt gemi yüzer.
o = [boru([(V(-1.1, 0, .34), .4), (V(0, 0, .36), .42), (V(1.1, 0, .34), .4)], KIRIS, 8, .85, .03), B((1.9, .5, .04), SU, (0, 0, .69), rough=0, bevel=0)] + [B((2.2, .09, .1), KIRIS, (0, s * .3, .7), rough=.015) for s in (-1, 1)] + [B((.1, .64, .12), KIRIS, (s * 1.03, 0, .7), rough=.015) for s in (-1, 1)] + [put(ring(.41, .025, DEMIR, 10, 4, (1, .88, 1)), (x, 0, .35), (0, math.pi / 2, 0)) for x in (-.7, .7)] + [B((.3, .8, .16), TAS, (s * .8, 0, .06), rough=.03) for s in (-1, 1)]
o += [put(plate([(-.13, 0), (.13, 0), (.08, .07), (-.08, .07)], .012, KAGIT, under=True), (.3, -.05 + s * .035, .71), (math.pi / 2 + s * .25, 0, .3)) for s in (-1, 1)] + [put(plate([(-.05, 0), (.05, 0), (0, .14)], .01, KAGIT, under=True), (.3, -.05, .74), (math.pi / 2, 0, .3))] + [put(orb(.2, YOSUN, 1, .03, scale=(1.2, .8, .6)), (-1.0, -.25, .62))] + mantar(-1.25, -.2, 0, .16, .3, -.15) + mantar(-1.45, .02, 0, .1, .2, -.1)
ekle("at_yalagi", o)

# ================= Görev nesneleri (üç kat büyük kurulur, doku payı alsın)
def kucult(ad, k): GER[ad] = k
GER = {}
# Konuşan mektup: ağzı dudak gibi aralık, içinden mavi ışık; mühür dişlenmiş
o = [plate([(-.62, -.42), (.6, -.4), (.63, .4), (-.6, .42)], .07, KAGIT, .01, .006), put(plate([(-.6, 0), (.61, 0), (.05, -.46)], .03, KAGIT, .008, .004, under=True), (0, .4, .13), (.32, 0, 0)), put(lathe([(.12, 0), (.125, .03), (.09, .045)], MUHUR, 10, .01), (.04, -.06, .24), (.3, 0, 0))] + [put(solid((l, .025, .01), MUREKKEP, 0), (-.36 + l / 2, -.2 - n * .08, .074)) for n, l in enumerate((.42, .3, .36))]
L = [put(plate([(-.5, -.02), (-.2, .07), (.2, .08), (.5, 0), (.2, -.07), (-.2, -.08)], .012, NUR), (0, .2, .085)), put(orb(.03, NUR, 1, 0), (.3, .32, .4)), put(orb(.02, NUR, 1, 0), (-.2, .25, .5)), put(orb(.015, NUR, 1, 0), (.05, .3, .62))]
for q in o + L: put(q, (0, 0, .34), (.75, 0, 0))
o += [put(orb(.3, YOSUN, 1, .04, scale=(1.5, 1, .4)), (0, .1, .06))] + mantar(.5, .2, 0, .13, .26, .2) + mantar(-.52, .12, 0, .1, .18, -.2); ekle("mektup", o, L); kucult("mektup", .8)
# Elif'in pulu: dişli kenar, boya kalemiyle küçük ev, penceresi sarı
n = 9; kenar = [(-.42 + .84 * (k + e) / n, -.52 + (0 if e < .5 else .04)) for k in range(n) for e in (0, .5)]; kenar += [(.42 - (0 if e < .5 else .04), -.52 + 1.04 * (k + e) / 11) for k in range(11) for e in (0, .5)]; kenar += [(.42 - .84 * (k + e) / n, .52 - (0 if e < .5 else .04)) for k in range(n) for e in (0, .5)]; kenar += [(-.42 + (0 if e < .5 else .04), .52 - 1.04 * (k + e) / 11) for k in range(11) for e in (0, .5)]
o = [plate(kenar, .05, KAGIT, under=True), put(plate([(-.32, -.42), (.32, -.42), (.32, .42), (-.32, .42)], .015, GOK), (0, 0, .05)), put(plate([(-.17, -.22), (.17, -.22), (.17, .04), (-.17, .04)], .014, KAGIT), (0, 0, .064)), put(plate([(-.23, .03), (.23, .03), (0, .25)], .016, ORTU), (0, 0, .066)), put(plate([(-.32, -.42), (.32, -.42), (.32, -.2), (0, -.24), (-.32, -.18)], .014, YOSUN), (0, 0, .062)), put(plate([(.02, -.22), (.11, -.22), (.11, -.07), (.02, -.07)], .01, DERI), (0, 0, .076))]; L = [put(plate([(-.12, -.12), (-.03, -.12), (-.03, -.02), (-.12, -.02)], .012, ALEV), (0, 0, .076)), put(lathe([(.05, 0), (.04, .01)], ALEV, 8, 0), (.2, .32, .064))]
for q in o + L: put(q, (0, 0, .6), (math.pi / 2 - .35, .06, .1))
o += [put(orb(.2, TAS, 1, .04, scale=(1.5, 1, .55)), (0, .12, .04)), B((.6, .16, .16), TAS, (0, .14, .1), rough=.03)]; ekle("pul", o, L); kucult("pul", .72)
# On ikinci ulak: sırtı taşta, yosun battaniyesi, dizinde liste, elinde kısa kalem; kepi gözüne inmiş, uyur gibi
o = [B((1.5, .5, 1.15), TAS, (0, .5, .5), (-.12, 0, .04), .07, .06), put(orb(.5, YOSUN, 2, .05, scale=(1.5, 1.1, .34)), (0, -.1, .05))]
o += [kumas([(.36, .1), (.37, .3), (.33, .52), (.27, .72), (.14, .84)], KUMAS, 16, 5, .06, .02, .8), put(orb(.2, TEN, 2, 0, scale=(1, .95, 1.08)), (.04, -.1, 1.0), (.3, .12, 0)), put(lathe([(.21, 0), (.22, .03), (.25, .1), (.19, .16), (.03, .17)], KUMAS, 11, .008), (.05, -.14, 1.06), (.5, .14, 0)), put(solid((.26, .15, .025), DERI, .003, .01), (.06, -.33, 1.0), (.75, .1, 0)), put(lathe([(.18, 0), (.23, .04), (.2, .1), (.13, .12)], ORTU, 10, .012), (0, -.03, .78)), put(orb(.045, TEN, 1, 0), (.05, -.29, .96))]
for s in (-1, 1): o += [boru([(V(s * .16, -.1, .2), .13), (V(s * .24, -.5, .42), .115), (V(s * .2, -.62, .3), .1), (V(s * .19, -.72, .1), .085)], KUMAS, 7, rough=.01), put(solid((.16, .32, .13), DERI, .008, .04), (s * .19, -.82, .07), (0, 0, s * .15))]
o += [boru([(V(-.27, -.02, .72), .09), (V(-.38, -.2, .52), .085), (V(-.2, -.42, .5), .07)], KUMAS, 7, rough=.008), put(orb(.055, TEN, 1, 0), (-.17, -.46, .5)), boru([(V(.27, -.02, .72), .09), (V(.42, -.14, .46), .085), (V(.4, -.36, .24), .07)], KUMAS, 7, rough=.008), put(orb(.055, TEN, 1, 0), (.4, -.42, .2)), boru([(V(.39, -.46, .2), .01), (V(.45, -.56, .17), .01)], ORTU, 4)]
o += turn([plate([(-.15, -.2), (.15, -.2), (.15, .2), (-.15, .2)], .012, KAGIT, under=True)] + [put(solid((.17 - (k % 3) * .03, .012, .006), MUREKKEP, 0), (-.03 + (k % 3) * .01, .16 - k * .028, .014)) for k in range(12)] + [put(solid((.21, .007, .006), ORTU, 0), (-.01, .162 - k * .028, .018)) for k in range(11)], (-.02, -.5, .56), (.35, 0, .1)) # on iki isim, on biri çizik
o += [put(solid((.36, .2, .28), DERI, .01, .03), (.5, .06, .16), (.1, 0, -.3)), put(solid((.37, .21, .1), DERI, .006, .02), (.5, .04, .28), (.15, 0, -.3)), put(orb(.3, YOSUN, 1, .03, scale=(1, .8, .4)), (-.34, -.25, .22), (.3, 0, .4))] + mantar(-.62, -.3, 0, .15, .28, -.1) + mantar(-.75, -.05, 0, .1, .18, .1) + mantar(.3, .5, 1.05, .12, .16, .1); ekle("on_ikinci", o); kucult("on_ikinci", .92)
# Yol ışığı: oyuncunun bıraktığı küçük el feneri; hep yanar
F = V(.9, -.75, 0); o = [put(lathe([(.13, 0), (.14, .04), (.1, .07)], DEMIR, 8, 0), F), put(lathe([(.14, 0), (.08, .1), (.02, .15)], DEMIR, 8, 0), F + V(0, 0, .36)), boru([(F + V(-.09, 0, .4), .012), (F + V(0, 0, .62), .012), (F + V(.09, 0, .4), .012)], DEMIR, 4)] + [boru([(F + V(math.cos(a) * .11, math.sin(a) * .11, .05), .012), (F + V(math.cos(a) * .11, math.sin(a) * .11, .38), .012)], DEMIR, 4) for a in (.4, 1.6, 2.9, 4.2, 5.4)]
ekle("yol_isigi", o, [alev(F + V(0, 0, .19), .075)])

for ad, x in parca.items(): x.name = x.data.name = ad
FAST = "--hizli" in sys.argv; print("üçgen:", {a: sum(len(p.vertices) - 2 for p in x.data.polygons) for a, x in parca.items()}); bake(list(parca.values()), "konak", 512 if FAST else 1024, 6 if FAST else 24)
for ad in list(parca):
    if isik[ad]: parca[ad] = join([parca[ad], isik[ad]], ad)
    if ad in GER: shrink(parca[ad], GER[ad])
export(list(parca.values()), "assets/models/MDL_104.glb", 24000)
