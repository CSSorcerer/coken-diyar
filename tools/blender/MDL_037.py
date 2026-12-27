"""MDL_037 Mezarlık yıkım parçaları. Tek atlas: kirik_mezarlik_*. Kırılan şey MDL_024'ün kendisidir (bkz. kirik.py).
Hikâye: mezarlık loncanın eski kuryelerinindir; taşların üstünde onların yazısı, dalda onların etiketi kalmış."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from kirik import *

B = mezarlik_boya(); FLOOR, STONE, MARBLE, WOOD, IRON, WAX, BONE = (B[k] for k in "FLOOR STONE MARBLE WOOD IRON WAX BONE".split())
SOIL, CARD, CORD, RUST = (ZINDAN[k] for k in "SOIL CARD CORD RUST".split())
random.seed(37); noise.seed_set(37)
FRESH = paint("taze_tas", "4f4b44", "8d8576", "c6bda9", scale=2.6, bump=.7, edge=.75) # Yüz yıldır ışık görmemiş taş içi
CHALK = paint("taze_mermer", "686a70", "a3a4a0", "dad7cb", scale=3.0, bump=.6, edge=.6)
HEART = paint("taze_agac", "6b5640", "ab906b", "dcc79c", scale=2.2, stroke=(2.2, 2.2, .35), bump=.8, edge=.5) # Dalın içi hâlâ sarı: ağaç yeni ölmüş
GLASS = paint("cam", "3b5a62", "86adb0", "dcf0e6", scale=2.0, bump=.1, edge=.9)
MOSS = paint("yosun_kesek", "0c1510", "2a4433", "5c7450", scale=3.2, bump=.9, edge=.3)
DUST = leke(paint("toz", "37362f", "625f55", "8f897a", scale=1.8, bump=.5, edge=.25), "16181c", "b5ad9a", "2a1c12")
CR = leke(paint("catlak", "23262b", "4d504f", "7e7c70", scale=1.6, bump=.5, edge=.2), "050509", "a9a190", "3a2616") # sızan = toprak
K = Takim("assets/models/MDL_024.glb", "mezarlik")
BOY.update(MOSS=MOSS, SOIL=SOIL, CORD=CORD, CARD=CARD, HEART=HEART)
parts, UC = {}, set()
def add(name, *objs):
    o = parts[name] = tek(*objs)
    if name.startswith("iri") and name.endswith("kirik"): put(o, scale=(1, 1, min(1, .44 / max(v.co.z for v in o.data.vertices)))) # Kahraman yanından geçer: en çok 45 cm
def dus(name, *objs): add(name, *objs); UC.add(name); return parts[name] # Havada dönen parça: alt yüzü de boyalı
def merkez(name): bas(parts[name]); return parts[name]

# ================= Uçan ufaklar
# 0: kemer taşının köşesi, yosunlu üst yüz. 1: yer taşından kalkan yassı pul. 2: yazılı taşın kıymığı, yarım harf.
c0 = put(block((.5, .5, .5), STONE, .015, 0, 0), (-.25, -.25, -.25)); [kes(c0, p, n, FRESH, .02, 12, sade=True) for p, n in (((-.17, 0, 0), (-1, .25, -.2)), ((0, -.16, 0), (.2, -1, -.15)), ((0, 0, -.13), (-.25, -.2, -1)))]
dus("parca_0", c0, put(orb(.05, MOSS, 1, .02, 9, (1.2, .8, .3)), (-.09, -.05, .0))); merkez("parca_0")
c1 = put(block((.6, .6, .3), FLOOR, .012, 0, 0), (0, 0, -.15)); [kes(c1, p, n, FRESH, .02, 12, sade=True) for p, n in (((.13, 0, 0), (1, .3, 0)), ((-.11, 0, 0), (-1, .5, 0)), ((0, .1, 0), (-.1, 1, -.2)), ((0, -.09, 0), (.3, -1, 0)), ((0, 0, -.05), (.15, .1, -1)))]
dus("parca_1", c1); put(merkez("parca_1"), scale=0.8)
c2 = carve(put(block((.6, .3, .6), MARBLE, .01, 0, 0), (0, .15, 0)), LABEL, (-.075, 0, -.19), (.85, 0, 0), (0, 0, .85), (0, -1, 0)); [kes(c2, p, n, FRESH, .02, 12, sade=True) for p, n in (((.12, 0, 0), (1, .1, .45)), ((-.1, 0, 0), (-1, .2, .3)), ((0, 0, .1), (.2, .1, 1)), ((0, 0, -.12), (-.35, 0, -1)), ((0, .08, 0), (.1, 1, .2)))]
dus("parca_2", c2); put(merkez("parca_2"), scale=0.85)
# 3: meleğin tüy ucu. 4: sütun başlığının silmesi (iki halkası okunur).
f = tube([(V((-.15, 0, 0)), .05), (V((-.03, .01, .02)), .058), (V((.09, 0, .02)), .042), (V((.16, -.01, -.01)), .008)], MARBLE, 6); put(f, scale=(1, 1, .5)); kes(f, (-.1, 0, 0), (-1, .3, .2), CHALK, .02, 14)
dus("parca_3", f, put(block((.2, .012, .012), MARBLE, .002, 0, 0), (.0, 0, .036), (0, .02, 0))); merkez("parca_3")
m = K.al("sutun", lambda lo, hi: .4 < lo.z < .5 and hi.z < .7); yatak(m, MARBLE, 2, .8); [kes(m, p, n, CHALK, .02, 11, sade=True) for p, n in (((0, 0, 0), (0, 1, 0)), ((.1, -.42, 0), (1, -.4, 0)), ((-.1, -.42, 0), (-1, -.3, 0)), ((0, -.29, .5), (.1, 1, -.2)))]
dus("parca_4", m); merkez("parca_4")
# 5: parmaklığın mızrak ucu, bükülmüş. 6: yarılmış dal kıymığı. 7: yosun keseği, kökleri sarkar.
dus("parca_5", tube([(V((-.13, .04, -.03)), .017), (V((-.05, 0, 0)), .02), (V((.02, 0, .01)), .018)], RUST, 5), tube([(V((.02, 0, .01)), .02), (V((.045, 0, .012)), .05), (V((.15, -.01, .03)), .004)], IRON, 4), put(block((.03, .06, .06), RUST, .004, 0, 0), (-.03, 0, .003))); merkez("parca_5")
w = tube([(V((-.12, 0, 0)), .04), (V((0, .012, .01)), .036), (V((.1, 0, .015)), .03)], WOOD, 6); kes(w, (0, 0, .004), (.12, .1, 1), HEART, .012, 14, sade=True)
sp = [tube([(V((.07, y, z)), .013), (V((l, y * 1.5, z + .008)), .002)], HEART, 3) for y, z, l in ((-.014, -.004, .17), (.014, -.008, .145), (0, -.018, .19))]
dus("parca_6", w, sp); merkez("parca_6")
dus("parca_7", kesek()); merkez("parca_7")

# ================= İri taşlar
def usta(o, c, w): return carve(o, LABEL, c, (w, 0, 0), (0, 0, w * .8), (0, -1, 0)) # Taşçının işareti
# 0: harcı hâlâ tutan iki kemer taşı. Yanı usta işaretli; üst sırtında yosun, uçta komşusundan kopan harç.
kem = [K.al("kemer", lambda lo, hi, z=z: abs(lo.z - z) < .03 and lo.x < -1, .4) for z in (6.48, 6.95)]
def ayak(o): return put(put(o, (1.25, 0, -7.25)), rot=(0, math.radians(45), 0)) # Yaydaki eğimi geri al: sıra X boyunca
kem = [yatak(ayak(o), FRESH) for o in kem]; usta(kem[0], (-.28, -.37, .02), .42)
uc = lambda o, f, i=0: f(v.co[i] for v in o.data.vertices)
if uc(kem[0], min) > uc(kem[1], min): kem.reverse()
put(kem[1], (uc(kem[0], max) - uc(kem[1], min) + .0, 0, 0)); harc = put(block((.09, .64, .72), FRESH, .015, 0, 0), (uc(kem[0], max) - .005, 0, (uc(kem[0], min, 2) + uc(kem[0], max, 2)) / 2))
cift = tek(kem, harc); kes(cift, (.5, 0, 0), (1, .12, .3), FRESH, .06); kes(cift, (-.42, .2, .3), (-.8, .5, .75), FRESH, .05); bas(cift)
def ustu(o): return max(v.co.z for v in o.data.vertices)
i0 = kopya(cift); dus("iri_0", i0, kesek_at((-.12, .08, ustu(cift) - .04), 1.6), kesek_at((.2, -.14, ustu(cift) - .05), 1.1, 1)); merkez("iri_0")
a, b = bol(cift, (.0, 0, 0), (1, 0, .05), FRESH, .03); a1, a2 = bol(a, (-.25, 0, 0), (.9, .5, .1), FRESH, .06)
add("iri_0_kirik", yat(b, .36, -.05, (.06, -.03, .35), .08, .34, FRESH, (.25, -.1, 1)), yat(a1, -.42, .3, (math.pi / 2, .1, .9), .08, .34, FRESH, (-.2, .1, 1)), yat(a2, -.24, -.36, (math.pi / 2, .05, -.3), .08, .3, FRESH, (.1, .25, 1)),
    toz(0, 0, .8, .66, .07, DUST), moloz(8, .0, .1, .06, .75, STONE, FRESH), kesek_at((.05, .32, .05), 1.3), ot((-.7, -.2, .0)))

# 1: kulenin tepe taşı. İçinden geçen demir mil koparken eğilmiş; tomurcukların biri eksik.
def tepe():
    o = lathe([(.3, -.5), (.33, -.44), (.24, -.36), (.27, -.28), (.2, -.2), (.1, .3), (.075, .42), (.13, .47), (.12, .54), (.05, .6)], STONE, 8, .012)
    for k in range(8):
        a = math.tau * k / 8 + .39; t = (k % 2) * .24 - .1; r = .2 - (t + .2) * .2
        if k in (3, 6): continue
        o = tek(o, put(lathe([(.03, -.05), (.06, .0), (.045, .06), (.012, .09)], MARBLE, 5, .006), (math.cos(a) * (r + .025), math.sin(a) * (r + .025), t), (0, .7, a)))
    return o
t = tepe(); carve(t, BAND, (0, -.27, -.4), (.55, 0, 0), (0, 0, .13), (0, -1, 0)); kes(t, (0, 0, -.42), (.35, .15, -1), FRESH, .06)
mil = lambda: tube([(V((0, 0, -.3)), .022), (V((.02, 0, -.52)), .022), (V((.09, .02, -.63)), .02), (V((.2, .03, -.66)), .016)], RUST, 5)
i1 = kopya(t); dus("iri_1", i1, mil(), kesek_at((-.17, .1, -.18), .9)); merkez("iri_1")
a, b = bol(t, (0, 0, .08), (.3, .1, 1), FRESH, .05, sade=True); a1, a2 = bol(a, (.02, 0, 0), (1, .25, 0), FRESH, .05)
add("iri_1_kirik", yat(b, .42, .2, (0, 1.5, -.5), .03), yat(a1, -.3, .16, (.2, -1.45, .3), .06, .38, FRESH, (-.1, .2, 1)), yat(a2, -.08, -.36, (0, 1.4, 2.4), .06, .4, FRESH), put(mil(), (-.62, -.5, .03), (math.pi / 2, 0, .5)),
    toz(-.05, -.05, .75, .62, .07, DUST), moloz(9, .1, -.1, .055, .75, STONE, FRESH), put(lathe([(.03, -.05), (.06, .0), (.045, .06), (.012, .09)], MARBLE, 5, .006), (.68, -.3, .05), (1.4, 0, 1)))

# 2: kalın dal. Kopan ucu sarı kıymık; üstünde ağaç mantarı ve kuryelerden kalma adres etiketi.
def dal():
    o = tube([(V((-.52, 0, 0)), .135), (V((-.25, .03, .04)), .12), (V((.05, 0, .05)), .105), (V((.35, -.05, .0)), .085), (V((.62, -.02, .06)), .06)], WOOD, 8, .015); return kes(o, (-.47, 0, 0), (-1, .1, .3), HEART, .06)
def yan(k): # Yan dallar
    return [branch((-.05, 0, .1), (.5, .5, .9), .5, .05, WOOD, 4, .25)[0], branch((.3, -.05, 0), (.6, -.9, .2), .42, .042, WOOD, 4, .25)[0], branch((.5, 0, .05), (.7, .7, -.1), .3, .032, WOOD, 3, .25)[0], tube([(V((-.25, -.1, .02)), .05), (V((-.28, -.2, .0)), .042)], WOOD, 6)][k]
def mantar(p, s=1.0, turn=0.0): return [put(lathe([(.02, -.03), (.085, .0), (.07, .022), (.01, .03)], BONE, 7, .006), (p[0], p[1], p[2] + k * .045 * s), (.15, 0, turn + k), (s * (1 - k * .25), s * .6 * (1 - k * .25), s)) for k in range(2)]
random.seed(372); dus("iri_2", dal(), kiymik((-.49, 0, .0), (-1, .1, .2), .12, 8), [yan(k) for k in range(4)], kiymik((.62, -.02, .06), (1, .05, .2), .055, 4), mantar((-.12, -.12, .06), 1.0, .2), etiket((.12, -.1, -.03), .3)); merkez("iri_2")
random.seed(373); d = dal(); a, b = bol(d, (.02, 0, 0), (1, .2, -.15), HEART, .05)
a = tek(a, kiymik((-.49, 0, 0), (-1, .1, .2), .12, 6), kiymik((.0, 0, .05), (1, 0, .1), .09, 6), mantar((-.2, -.1, .07))); b = tek(b, yan(1), kiymik((.05, 0, .05), (-1, .1, .1), .085, 5))
add("iri_2_kirik", yat(a, -.33, .12, (.3, 0, .4), .03), yat(b, .42, -.14, (-.5, .02, -.5), .02), yat(yan(0), .3, .42, (0, 1.2, .6), .01), yat(yan(2), -.45, -.42, (0, .2, 2.1), .01), put(etiket((0, 0, 0), 0), (.02, -.44, .03), (-1.45, 0, .5)),
    [put(tube([(V((-l, 0, 0)), .012), (V((l, .01, .01)), .004)], HEART if k % 2 else WOOD, 3), (R(-.6, .6), R(-.5, .5), .015), (0, 0, R(0, 6))) for k, l in enumerate((.09, .13, .07, .11, .08, .12))], toz(0, 0, .6, .42, .035, DUST, 13), moloz(4, 0, 0, .035, .6, WOOD, HEART))

# 3: ağlayan meleğin sol kanadı ve yüzünü kapatan eli. Demir mil kanadı gövdeye bağlardı.
def el(): # Parmakları bükük; serçe parmağı kopmuş, yeri taze.
    o = [tube([(V((-.3, 0, 0)), .075), (V((-.12, 0, .01)), .06), (V((.0, 0, .02)), .055)], MARBLE, 7), put(block((.17, .15, .06), MARBLE, .006, 0, .02), (.07, 0, .025), (0, -.1, 0))]
    kes(o[0], (-.27, 0, 0), (-1, .2, .3), CHALK, .03)
    for k, y in enumerate((-.055, -.018, .02)): o.append(tube([(V((.13, y, .035)), .021), (V((.22, y * 1.2, .035)), .02), (V((.275 - abs(k - 1) * .02, y * 1.25, -.01)), .015), (V((.27 - abs(k - 1) * .02, y * 1.25, -.055)), .011)], MARBLE, 5))
    return o + [put(orb(.02, CHALK, 1, .003), (.155, .057, .035)), tube([(V((.03, -.07, .02)), .024), (V((.09, -.125, .0)), .02), (V((.15, -.13, -.02)), .013)], MARBLE, 5)]
def kanat():
    w = K.al("melek", lambda lo, hi: hi.x < 0 and lo.y > .15 and hi.z < 3.6 and lo.z > 2.0)
    kes(w, (-.27, 0, 0), (1, 0, .1), CHALK, .03, 9, sade=True); kes(w, (0, 0, 3.4), (-.4, 0, 1), CHALK, .03, 9, sade=True); return w
k = kanat(); bas(k); i3 = kopya(k); hi = max(v.co.x for v in k.data.vertices)
demir = lambda: tube([(V((hi - .12, .0, .15)), .02), (V((hi + .08, -.02, .17)), .02), (V((hi + .15, -.06, .14)), .016)], RUST, 5)
dus("iri_3", i3, demir(), move(el(), (.22, -.12, -.3), (.9, -.75, .1), 1.25)); merkez("iri_3")
a, b = bol(k, (0, 0, .02), (.35, 0, 1), CHALK, .03, sade=True); b1, b2 = bol(b, (-.08, 0, 0), (1, 0, -.2), CHALK, .03, sade=True)
add("iri_3_kirik", yat(a, -.36, -.12, (-1.5, 0, .3), .02), yat(b1, .3, .34, (-1.5, 0, -.35), .02), yat(b2, .5, -.12, (-1.45, .1, .9), .02), move(el(), (.12, -.46, .07), (.15, .12, -.5), 1.15), yat(tube([(V((-.12, 0, 0)), .02), (V((.06, 0, 0)), .02), (V((.14, .06, 0)), .016)], RUST, 5), .72, .25, (0, 0, .7), 0),
    toz(.05, 0, .75, .6, .05, DUST), moloz(9, 0, .05, .045, .75, MARBLE, CHALK))

# ================= Sütun: üçüncü tamburdan kırılır. Tamburları içten bağlayan demir mil açıkta kalır.
s = tek(K.al("sutun", lambda lo, hi: hi.x - lo.x > .95 and not .4 < lo.z < 3.6, .5), K.al("sutun", lambda lo, hi: hi.x - lo.x <= .95 or .4 < lo.z < 3.6)); egri = V((.16, -.10, 1)); ust, alt = kopya(s), s
kes(alt, (0, 0, 1.3), egri, CHALK, .11, 4.2); kes(ust, (0, 0, 1.3), -egri, CHALK, .11, 4.2)
add("sutun_alt", alt, tube([(V((0, 0, 1.15)), .035), (V((.01, 0, 1.42)), .035), (V((.06, .02, 1.52)), .03)], RUST, 6), moloz(3, .42, -.35, .05, .22, MARBLE, CHALK, .46), moloz(4, .25, -.62, .055, .3, MARBLE, CHALK), moloz(3, -.6, .1, .05, .25, MARBLE, CHALK), toz(.1, -.55, .5, .32, .06, DUST, 13))
yat_ust = kopya(ust); dus("sutun_ust", put(ust, (0, 0, -1.3)), put(lathe([(.05, 0), (.05, .02)], IRON, 6, 0), (0, 0, -.02)))
d1, d2, bas_ = tambur(yat_ust, 1.2, 1.94), tambur(yat_ust, 1.95, 2.68), tambur(yat_ust, 3.29, 4.2); sil(yat_ust); [yatak(o, MARBLE, 2, .85, y) for o, y in ((d1, 0), (d2, 0), (bas_, -1))]
kes(d2, (0, 0, 2.6), (.25, .1, 1), CHALK, .07); d2a, d2b = bol(d2, (.05, 0, 2.3), (1, .3, .25), CHALK, .06)
kes(bas_, (0, 0, 3.4), (.1, .1, -1), CHALK, .05); kes(bas_, (.38, .38, 3.85), (1, 1, .1), FRESH, .05)
add("sutun_yatik", yatir(d1, .82, .02, 1.0, .1, .04), yatir(d2a, 1.45, .1, 2.0, -.12, .05), yatir(d2b, 1.55, -.42, .4, .7, .04, .15), yatir(bas_, 2.25, .1, .62, -.3, .28, .75), tube([(V((1.08, .0, .32)), .034), (V((1.24, .02, .3)), .034), (V((1.33, .06, .24)), .028)], RUST, 6),
    toz(1.6, 0, 1.1, .62, .06, DUST, 19), moloz(10, 1.75, -.1, .06, .85, MARBLE, CHALK), moloz(3, 2.5, -.4, .07, .4, STONE, FRESH))

# ================= Mezar taşı: adı ortadan ikiye bölünmüş. Birinin yaktığı mum devrilmiş.
g = K.al("mezar_1", lambda lo, hi: lo.z > .1); carve(g, TABLET, (.0, -.13, .68), (.5, 0, 0), (0, 0, .8), (0, -1, 0)); taban = K.al("mezar_1", lambda lo, hi: lo.z < .1, .5)
kes(taban, (.42, -.15, .2), (1, -.7, .9), FRESH, .04); a, b = bol(g, (0, 0, .66), (-.42, 0, 1), CHALK, .06, freq=6.0)
put(a, (0, 0, -.2)); put(a, rot=(.05, -.04, 0)); put(a, (0, 0, .2)); b1, b2 = bol(b, (.17, 0, 1.0), (1, 0, .35), CHALK, .04)
mum = [put(lathe([(.045, 0), (.045, .13), (.025, .12)], WAX, 7, .004), (-.5, -.42, .045), (1.57, 0, .6)), put(orb(.08, WAX, 1, .015, 7, (1.2, .9, .16)), (-.42, -.5, .005))]
add("mezar_kirik", taban, a, yuzu_yukari(b1, -.12, -.66, .22, .03, .06), yuzu_yukari(b2, .42, -.5, -.5, .01, -.1), kesek_at((.36, .18, .2), 1.0), kesek_at((-.42, -.12, .03), 1.2, 1), mum, toz(0, -.45, .62, .42, .05, DUST), moloz(8, .05, -.4, .045, .5, MARBLE, CHALK))

# ================= Fener: direk dipten eğilmiş, kafes kopup ezilmiş, cam saçılmış, yağ sızmış.
direk = K.al("fener", lambda lo, hi: lo.z > .05 and hi.x - lo.x > .1 and hi.z > 2.45 and lo.x < .1 and lo.z < 2.45 or lo.z > .05 and hi.z > 2.45 and lo.x < -.02); kaide = K.al("fener", lambda lo, hi: lo.z < 0, .5)
egri_direk(direk, .28, .78, 1.72, -1.15); kes(kaide, (.18, -.2, .2), (1, -1, .8), FRESH, .04)
kafes = K.al("fener", lambda lo, hi: lo.x > .4 and lo.z > 1.9 and hi.z < 2.7); bas(kafes); put(kafes, scale=(1, .8, 1)); 
for v in kafes.data.vertices: v.co.x += v.co.z * .35; v.co.z *= .92 # Ezilmiş
ex = max(direk.data.vertices, key=lambda v: v.co.x).co
cam = [put(levha([(-s, -s * .5), (s * .9, -s * .7), (s * .2, s)], GLASS, GLASS, 0, .012), (x, y, .012), (R(-.25, .25), R(-.25, .25), R(0, 6))) for x, y, s in ((.72, -1.86, .07), (.95, -2.0, .09), (1.18, -1.8, .06), (.62, -2.1, .05), (1.05, -2.22, .07), (1.3, -2.02, .05), (.85, -1.68, .05), (.5, -1.9, .04))]
yag = boya_ver(toz(.95, -1.95, .42, .32, .008, DUST, 11, (1.0, .6)), f=lambda c: (.88 if (c - V((.95, -1.95, 0))).length < .34 else .45, 0, 0))
add("fener_kirik", kaide, direk, yatir(kafes, .92, -1.98, .3, -.5, .015, .1), cam, yag, moloz(4, .25, -.28, .04, .2, STONE, FRESH), kesek_at((-.24, .16, .02), .9))

# ================= Yerdeki izler ve toz
catlaklar(add, CR, FLOOR, FRESH, DUST, .85) # Mezarlıkta yarıktan toprak ve kök çıkar
kok = [tube([(V((x, y, .003)), .006), (V((x + dx * .5, y + dy * .5, .012)), .006), (V((x + dx, y + dy, .006)), .002)], WOOD, 3) for x, y, dx, dy in ((.2, .02, .16, .09), (-.3, .1, -.12, .1), (.1, -.25, .1, -.14))]
parts["catlak_2"] = tek(parts["catlak_2"], kok)
random.seed(375)
add("toz_yigini_0", toz(0, 0, .5, .42, .1, DUST, 19, (1.0, .72, .38)), moloz(9, 0, 0, .04, .42, STONE, FRESH, .03), kesek_at((.18, .1, .08), .9), tube([(V((-.3, -.1, .05)), .012), (V((-.1, -.16, .11)), .01), (V((.12, -.24, .04)), .004)], WOOD, 4))
add("toz_yigini_1", toz(-.08, .04, .42, .5, .11, DUST, 19, (1.0, .72, .38)), toz(.3, -.18, .26, .2, .07, DUST, 11, (1.0, .5)), moloz(10, .05, -.05, .035, .48, MARBLE, CHALK, .02), put(orb(.03, BONE, 1, .003, scale=(1, .8, .7)), (.1, -.36, .03)), tube([(V((-.2, -.25, .03)), .012), (V((-.1, -.33, .02)), .01)], BONE, 4))

sil(*[o for o in bpy.context.scene.objects if o not in parts.values()])
pisir(parts, UC, "kirik_mezarlik", 1024, 4 if FAST else 12, {"taze_tas": 1.0, "toprak": .6, "yosun_kesek": .8, "toz": .6, "koli": 1.6, "demir": .9, "pas": .9})
export(list(parts.values()), "assets/models/MDL_037.glb", 12000)
