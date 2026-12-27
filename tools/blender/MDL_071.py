"""MDL_071 Mantar Ormanı yıkım parçaları. Tek atlas: kirik_orman_*. Kırılan şey MDL_070'in kendisidir (bkz. kirik.py).
Hikâye: orman taş gibi kırılmaz, et gibi yarılır. İçi soluktur, suyu ışır; her yarada sindirmeye çalıştığı mektup görünür."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from kirik import *
import kirik
from orman import *

_eski = set(sanat._mats); oyma_ekle(kirik._ns["OYMA"]); B = boyalar(crypt); globals().update(B)
random.seed(71); noise.seed_set(71)
FRESH = isikli(paint("taze_et", "8a7a78", "cbbca6", "f0e4c8", scale=2.6, stroke=(2, 2, .4), bump=.7, edge=.5)) # Mantarın lifli içi
HEART = paint("taze_kok", "4e3a34", "94785c", "cfb68c", scale=2.2, stroke=(2.2, 2.2, .35), bump=.8, edge=.5)
CLOD = isikli(paint("taze_toprak", "0c0a10", "2a222a", "4e424a", scale=2.6, bump=.9, edge=.3))
MOSS = paint("yosun_kesek", "0a1a16", "1f4c3e", "4f8a68", scale=3.2, bump=.9, edge=.3)
DUST = leke(paint("toz", "141118", "272126", "443a40", scale=1.8, bump=.6, edge=.25), "0c0a10", "5a4e52", MAVI)
CR = leke(paint("catlak", "100d14", "2a242c", "4c424a", scale=1.6, bump=.5, edge=.2), "040308", "6e6468", MAVI) # Yarıktan ağın ışığı sızar
K = Takim("assets/models/MDL_070.glb", "orman")
BOY.update(MOSS=MOSS, SOIL=CLOD, CORD=KOK, CARD=KAGIT, HEART=HEART)
parts, UC = {}, set()
def add(name, *objs):
    o = parts[name] = tek(*objs)
    if name.startswith("iri") and name.endswith("kirik"): put(o, scale=(1, 1, min(1, .44 / max(v.co.z for v in o.data.vertices)))) # Kahraman yanından geçer: en çok 45 cm
def dus(name, *objs): add(name, *objs); UC.add(name); return parts[name]
def merkez(name): bas(parts[name]); return parts[name]
def zarf(p, turn, s=1.0, rx=0.0, ry=0.0):
    """İki yüzü de görünen kâğıt."""
    out = []
    for f in (False, True):
        bm = bmesh.new(); vs = [[bm.verts.new((x, y, .012 * (1 - abs(x) * 12) - .006 * f)) for x in (-.13, 0, .13)] for y in (-.085, .085)]
        for k in range(2): bm.faces.new((vs[0][k], vs[0][k + 1], vs[1][k + 1], vs[1][k]))
        if f: bmesh.ops.reverse_faces(bm, faces=bm.faces)
        out.append(carve(kabuk(bm, KAGIT, 60), ZARF, (0, 0, 0), (.27, 0, 0), (0, .18, 0), (0, 0, -1 if f else 1)))
    return move(move(out, (0, 0, 0), (rx, ry, 0)), p, (0, 0, turn), s)
def isilti(p, r): return put(orb(r, NUR, 1, r * .1), p)
def lif(p, d, r, n=6, mat=None): # Yırtılan mantar lifi
    d = V(d).normalized(); q = d.to_track_quat('Z', 'Y'); p = V(p); return [tube([(p + q @ V((math.cos(a) * r, math.sin(a) * r, 0)) - d * .05, r * .32), (p + q @ V((math.cos(a) * r * 1.1, math.sin(a) * r * 1.1, 0)) + d * R(.08, .2), .003)], mat or FRESH, 3) for a in [math.tau * k / n + R(-.2, .2) for k in range(n)]]
def kokcuk(pts, r): return tube([(V(p), r * (1 - .7 * k / (len(pts) - 1))) for k, p in enumerate(pts)], KOK, 4)

# ================= Uçan ufaklar
def dilim(r, h, mat, a0, a1): # Şapkadan kopan dilim: solungacı da üstü de görünür
    o = kap(r, h, mat, 12, .05, halka=(.9, .5)); kes(o, (0, 0, 0), (-math.sin(a0), math.cos(a0), 0), FRESH, .012, 12, sade=True); return kes(o, (0, 0, 0), (math.sin(a1), -math.cos(a1), 0), FRESH, .012, 12, sade=True)
dus("parca_0", dilim(.26, .12, MOR, .9, -.1)); merkez("parca_0") # 0: mor şapka dilimi
dus("parca_1", dilim(.2, .14, MAVIS, 1.0, -.1)); merkez("parca_1") # 1: ışıklı şapka dilimi
dus("parca_2", zarf((0, 0, 0), 0, .95), put(orb(.03, CLOD, 1, .01), (.08, .03, .01))) # 2: havada savrulan mektup
s = tube([(V((-.13, 0, 0)), .05), (V((0, .01, .01)), .045), (V((.12, 0, 0)), .038)], SAP, 6); kes(s, (-.1, 0, 0), (-1, .3, .2), FRESH, .02, 14); kes(s, (.09, 0, 0), (1, .2, -.3), FRESH, .02, 14)
dus("parca_3", s, lif((.08, 0, 0), (1, .1, 0), .026, 4)); merkez("parca_3") # 3: sap parçası
dus("parca_4", raf(.14, PASLI, 5)); merkez("parca_4") # 4: raf mantarı
dus("parca_5", kokcuk([(-.17, .03, -.02), (-.06, -.02, .02), (.05, .02, .01), (.17, -.03, .04)], .03), kokcuk([(-.02, 0, .02), (.05, .07, .03), (.09, .12, 0)], .016), put(orb(.025, HEART, 1, .004), (-.17, .03, -.02))); merkez("parca_5") # 5: kopuk kök
c = put(block((.4, .4, .3), TAS, .015, 0, 0), (0, 0, 0)); [kes(c, p, n, TAS, .02, 12, sade=True) for p, n in (((.09, 0, 0), (1, .3, .1)), ((-.08, 0, 0), (-1, .4, -.2)), ((0, .09, 0), (.1, 1, .2)), ((0, -.08, 0), (.2, -1, 0)), ((0, 0, -.05), (.1, .2, -1)), ((0, 0, .06), (-.2, .1, 1)))]
dus("parca_6", c); merkez("parca_6") # 6: eski yolun taşı
dus("parca_7", kesek(), isilti((.05, -.04, .03), .022)); merkez("parca_7") # 7: içinde ışık kalmış topak

# ================= İriler
def topak(): # 0: setten kopan kök yumruğu: içinde ezilmiş koli
    o = [orb(.42, TOPRAK, 2, .1, 3, (1.15, .85, .85))]
    o += [kokcuk([(-.5, -.1, .1), (-.2, -.36, .22), (.15, -.38, .1), (.45, -.2, -.1), (.55, .0, -.25)], .07), kokcuk([(-.35, .2, .3), (0, .05, .42), (.3, -.05, .34), (.48, -.1, .1)], .06), kokcuk([(.1, -.38, .1), (.12, -.42, -.15), (.02, -.4, -.4)], .045)]
    return o
i = topak(); koli = move(move([carve(put(block((.32, .26, .2), KOLI, .008, 0, .02)), PARCEL, (0, -.13, 0), (.28, 0, 0), (0, 0, .2), (0, -1, 0))], rot=(.2, .3, .3)), (-.12, -.3, -.12))
dus("iri_0", i, koli, put(raf(.17, PASLI), (.3, -.27, .2), (0, 0, .4)), isilti((-.3, -.3, .0), .035), isilti((.05, -.36, -.22), .03)); merkez("iri_0")
g = topak()[0]; a, b = bol(g, (0, 0, 0), (1, .2, .1), CLOD, .08); a1, a2 = bol(a, (0, .02, 0), (.2, 1, 0), CLOD, .07)
kl = put(block((.32, .26, .16), KOLI, .008, 0, .02), (.05, -.42, .07), (.1, .05, .5)); carve(kl, PARCEL, (.05, -.42, .15), (.28, .1, 0), (-.1, .2, 0), (0, 0, 1))
add("iri_0_kirik", nur([yat(b, .38, .1, (.2, 0, .4), .08, .36, CLOD), yat(a1, -.36, .26, (.3, 0, 1.2), .08, .32, CLOD), yat(a2, -.42, -.24, (0, .2, .3), .08, .28, CLOD), toz(0, 0, .82, .66, .07, DUST), kl], (.05, -.3, .1), .5, MAVI, .5), zarf((-.08, -.12, .12), .4, 1, .2), zarf((.12, -.18, .1), -.5, 1, -.15), kokcuk([(-.7, .05, .02), (-.4, .0, .2), (0, .12, .3), (.4, -.1, .22), (.72, -.3, .02)], .055), kokcuk([(.2, .6, .02), (.1, .3, .16), (.25, .0, .26)], .04), moloz(6, .0, .1, .06, .75, TOPRAK, CLOD), isilti((.0, -.05, .1), .035), isilti((.22, -.04, .12), .025), ot((-.6, .3, .02)))
# 1: tavandan düşen koca şapka
def sap_(z=0.0): s = tube([(V((0, 0, -.42 + z)), .11), (V((.02, 0, -.2 + z)), .095), (V((0, 0, .06 + z)), .1)], SAP2, 8); return kes(s, (0, 0, -.36 + z), (.3, .1, -1), FRESH, .04)
dus("iri_1", kap(.52, .4, MOR, 14, .06, sark=.08, halka=(.95, .75, .4), ic=.2), sap_(), lif((0, 0, -.38), (.1, 0, -1), .07, 6)); merkez("iri_1")
k = kap(.52, .4, MOR, 14, .06, sark=.08, halka=(.95, .75, .4), ic=.2); a, b = bol(k, (0, 0, 0), (1, .25, 0), FRESH, .05); b1, b2 = bol(b, (.1, .02, 0), (.1, 1, 0), FRESH, .04)
add("iri_1_kirik", yat(a, -.3, .1, (2.5, .25, .4), .02), yat(b1, .42, -.22, (.2, -.2, .5), .02), yat(b2, .3, .38, (.3, .5, 2.2), .02), yat(sap_(), -.05, -.48, (.3, 1.5, .5), .03), lif((-.4, -.6, .1), (-1, -.5, .2), .06, 5), toz(0, 0, .7, .56, .035, DUST), moloz(5, 0, 0, .045, .7, SAP2, FRESH), isilti((.05, .0, .05), .04), isilti((.14, .1, .04), .025))
# 2: ölü ağacın dalı: raflar hâlâ üstünde, ucunda ip
def dal():
    o = tube([(V((-.52, 0, 0)), .135), (V((-.25, .03, .04)), .12), (V((.05, 0, .05)), .105), (V((.35, -.05, .0)), .085), (V((.62, -.02, .06)), .06)], KABUK, 8, .015); return kes(o, (-.47, 0, 0), (-1, .1, .3), HEART, .06)
def yan(k): return [branch((-.05, 0, .1), (.5, .5, .9), .5, .05, KABUK, 4, .25)[0], branch((.3, -.05, 0), (.6, -.9, .2), .42, .042, KABUK, 4, .25)[0], branch((.5, 0, .05), (.7, .7, -.1), .3, .032, KABUK, 3, .25)[0]][k]
def raflar(l): return [put(raf(r, PASLI), (x, y, z), (0, 0, t)) for x, y, z, r, t in l]
random.seed(712); dus("iri_2", dal(), kiymik((-.49, 0, .0), (-1, .1, .2), .12, 7), [yan(q) for q in range(3)], kiymik((.62, -.02, .06), (1, .05, .2), .055, 4), raflar([(-.3, -.1, .04, .17, 0), (-.08, -.09, .1, .14, .2), (.14, -.08, .02, .12, -.1)])); merkez("iri_2")
random.seed(713); d = dal(); a, b = bol(d, (.02, 0, 0), (1, .2, -.15), HEART, .05); a = tek(a, kiymik((-.49, 0, 0), (-1, .1, .2), .12, 6), kiymik((.0, 0, .05), (1, 0, .1), .09, 5), raflar([(-.28, -.1, .05, .16, 0)])); b = tek(b, yan(1), kiymik((.05, 0, .05), (-1, .1, .1), .085, 5))
add("iri_2_kirik", yat(a, -.33, .12, (.3, 0, .4), .03), yat(b, .42, -.14, (-.5, .02, -.5), .02), yat(yan(0), .3, .42, (0, 1.2, .6), .01), yat(yan(2), -.45, -.42, (0, .2, 2.1), .01), put(raf(.15, PASLI), (.02, -.4, .05), (.2, 0, .6)), put(raf(.11, PASLI), (.5, .22, .04), (2.9, 0, 1.6)), [put(tube([(V((-l, 0, 0)), .012), (V((l, .01, .01)), .004)], HEART if q % 2 else KABUK, 3), (R(-.6, .6), R(-.5, .5), .015), (0, 0, R(0, 6))) for q, l in enumerate((.09, .13, .07, .11, .08, .12))], zarf((-.08, .42, .03), .7), toz(0, 0, .6, .42, .035, DUST, 13), moloz(4, 0, 0, .035, .6, KABUK, HEART))
# 3: devin tülünden kopan solungaçlı lob
def lob(): o = kap(.75, .5, MAVIS, 16, .06, sark=.2, halka=(.95, .75, .45), ic=.2, derin=.5); kes(o, (.18, 0, 0), (-1, .1, .1), FRESH, .06); return bas(o)
l = lob(); dus("iri_3", l, [put(tube([(V((0, 0, .06)), .014), (V((0, 0, -R(.12, .26))), .006)], NUR, 3), (.18, y, -.3)) for y in (-.45, -.2, .1, .35)]); merkez("iri_3")
a, b = bol(lob(), (0, 0, 0), (.1, 1, 0), FRESH, .05); b1, b2 = bol(b, (.02, 0, 0), (1, 0, -.2), FRESH, .04)
add("iri_3_kirik", yat(a, -.12, -.24, (2.6, .2, .2), .02), yat(b1, .1, .4, (.3, .2, -.4), .02), yat(b2, .58, .1, (2.2, .1, .8), .02), toz(.05, 0, .75, .6, .04, DUST), moloz(6, 0, .05, .045, .75, SAP, FRESH), isilti((-.5, .3, .04), .035), isilti((.42, -.4, .04), .03), isilti((-.02, .1, .05), .045), nur([toz(.1, .05, .4, .3, .05, DUST, 11, (1.0, .5))], (.1, .05, 0), .5, MAVI, 1.0))

# ================= Dev sap: 1.3 m'den yırtılarak kopar; içindeki sokak levhası ortaya çıkar.
s = K.al("sutun"); egri = V((.14, -.10, 1)); ust, alt = kopya(s), s
kes(alt, (0, 0, 1.3), egri, FRESH, .1, 4.2); kes(ust, (0, 0, 1.3), -egri, FRESH, .1, 4.2)
yeni = [isilti((.05, -.05, 1.36), .05), isilti((-.09, .06, 1.38), .04), isilti((.11, .1, 1.35), .03)]
add("sutun_alt", alt, lif((0, 0, 1.3), (.05, 0, 1), .2, 9), yeni, moloz(4, .3, -.6, .05, .3, SAP2, FRESH), toz(.1, -.55, .5, .32, .05, DUST, 13), zarf((.42, -.5, .06), .5))
yat_ust = kopya(ust); dus("sutun_ust", put(ust, (0, 0, -1.3)), lif((0, 0, .02), (0, 0, -1), .2, 7))
govde = lathe([(.27, 1.3), (.26, 1.75), (.27, 2.2)], SAP2, 11, .02, 3); kes(govde, (0, 0, 1.36), -egri, FRESH, .08, 4.2); kes(govde, (0, 0, 2.12), (.2, .1, 1), FRESH, .07)
sil(yat_ust); K1 = kap(1.0, .6, MOR, 16, .05, sark=.16, halka=(.96, .8, .5, .2), ic=.24); k1, k2 = bol(K1, (.25, 0, 0), (1, .2, 0), FRESH, .07)
add("sutun_yatik", yatir(govde, .9, .02, 1.0, .1, .04), yat(k1, 1.85, .12, (2.95, .1, .5), .05), yat(k2, 2.55, -.55, (.5, .3, -.4), .03), lif((1.3, .06, .25), (1, .1, .1), .18, 7), lif((.52, .0, .25), (-1, 0, .1), .18, 6), raflar([(.8, -.2, .2, .17, .2)]), carve(put(block((.6, .2, .05), TAHTA, .006, 0, .01), (1.3, -.72, .05), (.1, .05, .5)), OK, (1.3, -.72, .08), (.44, .24, 0), (-.09, .17, 0), (0, 0, 1)), zarf((.7, .5, .04), .8), zarf((1.05, .56, .04), -.4),
    toz(1.6, 0, 1.1, .62, .05, DUST, 19), moloz(8, 1.6, -.1, .055, .85, SAP2, FRESH), [isilti((R(1.2, 2.4), R(-.5, .5), .05), R(.025, .05)) for _ in range(5)])

# ================= Ezilmiş posta kutusu: içindekiler dört yana saçılmış; bir kısmı hâlâ ışır.
direk = tube([(V((0, 0, -.05)), .09), (V((.02, 0, .3)), .08), (V((0, 0, .56)), .078)], TAHTA, 8, .01); kes(direk, (0, 0, .42), (.3, .2, 1), HEART, .06)
def yan_(w, h, cell=None):
    b = block((w, .025, h), PAS, .012, 1, 0); return carve(b, cell, (0, 0, 0), (w * .92, 0, 0), (0, 0, h * .92), (0, -1, 0)) if cell is not None else b
add("mezar_kirik", direk, kiymik((0, 0, .42), (0, 0, 1), .08, 6), yuzu_yukari(yan_(.56, .46, YARIK), .1, -.5, .25, .01, .12), yuzu_yukari(yan_(.42, .42), -.46, -.2, -.6, .01, -.15), yat(yan_(.4, .4), .5, .12, (1.1, .1, .8), .02), put(block((.5, .4, .05), TAHTA, .01, 0, 0), (-.25, .3, .12), (.35, .2, .4)),
    [zarf((x, y, .03 + z), t, 1, rx) for x, y, z, t, rx in ((-.1, -.32, .02, .3, .1), (.36, -.22, .03, -.6, -.1), (-.4, -.55, 0, 1.0, 0), (.15, .28, .02, 2.0, .1), (-.02, -.75, 0, .2, 0), (.55, -.5, 0, -1.0, .1), (.05, -.1, .06, .9, .2))], nur([toz(0, -.25, .75, .6, .05, DUST)], (0, -.25, 0), .7, MAVI, .7), put(kap(.2, .12, MAVIS, 10, .08, isirik=1.0, halka=(.85, .4)), (.32, .42, .06), (2.6, .2, 0)), kokcuk([(-.12, .02, .3), (-.3, -.1, .12), (-.55, -.05, .02)], .03), moloz(4, 0, -.2, .04, .5, TOPRAK, CLOD), isilti((.12, -.2, .06), .035), isilti((-.2, -.05, .06), .03))

# ================= Orman feneri: direk dipten yatmış, korlar saçılmış.
direk = tube([(V((0, 0, 0)), .1), (V((0, 0, .5)), .1), (V((.02, 0, 1.5)), .088), (V((0, 0, 2.5)), .08)], TAHTA, 8, .01); kol = [put(block((.8, .07, .08), TAHTA, .01, 0, 0), (.3, 0, 2.5), (0, -.27, 0))]
d = tek(direk, kol, carve(put(block((.24, .15, .3), PAS, .006, 0, .02), (.0, -.17, 1.02)), YARIK, (0, -.25, 1.02), (.22, 0, 0), (0, 0, .27), (0, -1, 0))); egri_direk(d, .1, .6, 1.5, -1.15)
kaf = tek(put(lathe([(.21, 0), (.17, .07), (.07, .15), (.03, .2)], PAS, 6, .006), (0, 0, .2)), put(lathe([(.13, 0), (.18, .03), (.18, .06), (.15, .07)], PAS, 6, .004), (0, 0, -.18)), [tube([(V((math.cos(a) * .165, math.sin(a) * .165, -.13)), .013), (V((math.cos(a) * .2, math.sin(a) * .2, .04)), .013), (V((math.cos(a) * .17, math.sin(a) * .17, .22)), .013)], DEMIR, 3) for a in [math.tau * q / 6 + .5 for q in range(5)]])
add("fener_kirik", d, kiymik((.0, 0, .1), (0, 0, 1), .08, 5), [kokcuk([(math.cos(a) * .1, math.sin(a) * .1, .22), (math.cos(a) * .22, math.sin(a) * .22, .1), (math.cos(a) * .42, math.sin(a) * .42, -.02)], .05) for a in (.6, 2.2, 3.6, 5.6)], yatir(kaf, 1.0, -1.98, .3, -.5, .015, .1), boya_ver(toz(1.05, -2.0, .4, .3, .01, DUST, 11, (1.0, .6)), f=lambda c: (.8, 0, 0)), [put(orb(R(.02, .035), KOR, 1, .006), (x, y, .025)) for x, y in ((.8, -2.2), (1.05, -2.3), (1.25, -2.05), (.72, -1.9), (1.32, -1.85), (.95, -1.98), (1.1, -2.12))], zarf((.5, -.75, .02), .5), zarf((.25, -.95, .02), -.5), moloz(4, .2, -.25, .04, .22, TOPRAK, CLOD))

# ================= İzler: yarıktan ağın mavi ışığı sızar, zamanla sönmez.
catlaklar(add, CR, TOPRAK, CLOD, DUST, .9)
kc = [tube([(V((x, y, .003)), .006), (V((x + dx * .5, y + dy * .5, .014)), .006), (V((x + dx, y + dy, .006)), .002)], KOK, 3) for x, y, dx, dy in ((.2, .02, .16, .09), (-.3, .1, -.12, .1), (.1, -.25, .1, -.14))]
parts["catlak_2"] = tek(parts["catlak_2"], kc)
random.seed(715)
def spor(n, r): return [put(orb(R(.01, .02), NUR, 1, .002), (R(-r, r), R(-r, r) * .8, R(.03, .08))) for _ in range(n)]
add("toz_yigini_0", nur([toz(0, 0, .5, .42, .1, DUST, 17, (1.0, .72, .38))], (.05, 0, .1), .35, MAVI, .6), moloz(6, 0, 0, .04, .42, TOPRAK, CLOD, .03), kesek_at((.18, .1, .08), .9), spor(5, .28))
add("toz_yigini_1", toz(-.08, .04, .42, .5, .1, DUST, 17, (1.0, .72, .38)), toz(.3, -.18, .26, .2, .07, DUST, 11, (1.0, .5)), moloz(5, .05, -.05, .035, .48, SAP, FRESH, .02), zarf((.05, -.3, .05), .4, .8, .15), spor(4, .25), kokcuk([(-.35, .1, .02), (-.15, .16, .12), (.1, .2, .03)], .018))

sil(*[o for o in bpy.context.scene.objects if o not in parts.values()])
pisir(parts, UC, "kirik_orman", 1024, 3 if FAST else 10, {"taze_et": 1.0, "taze_toprak": .6, "yosun_kesek": .8, "toz": .6, "o_kagit": 1.5, "o_nur": .35, "o_kor": .35, "o_pas": 1.1, "o_topak": .7})
for o in parts.values():
    for a in ("yer", "nur", "leke", "oyma", "yon", "kayma"):
        if a in o.data.attributes: o.data.attributes.remove(o.data.attributes[a])
export(list(parts.values()), "assets/models/MDL_071.glb", 12000)
