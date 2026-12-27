"""MDL_038 Zindan yıkım parçaları. Tek atlas: kirik_zindan_*. Kırılan şey MDL_030'un kendisidir (bkz. kirik.py).
Hikâye: mahzeni lonca kurdu; tavandan düşen her taşta onların mührü, yazısı ya da ölüsü vardır. Kökler yukarıdaki mezarlıktan iner."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from kirik import *

FLOOR, SLAB, BED, STONE, MARBLE, WOOD, IRON, RUST, WAX, BONE, CLAY, CARD, CORD, SOIL, VOID = (ZINDAN[k] for k in "FLOOR SLAB BED STONE MARBLE WOOD IRON RUST WAX BONE CLAY CARD CORD SOIL VOID".split())
random.seed(38); noise.seed_set(38)
FRESH = paint("taze_tas", "434e4b", "7f8f86", "bccabb", scale=2.6, bump=.7, edge=.75) # Suyun hiç değmediği taş içi
CHALK = paint("taze_mermer", "68756d", "a6b3a3", "dbe4cf", scale=3.0, bump=.6, edge=.6)
MARROW = paint("taze_kemik", "4a3a2c", "8d7a5c", "d8caa2", scale=3.0, bump=.8, edge=.5)
MOSS = paint("yosun_kesek", "10150d", "33432a", "66743f", scale=3.2, bump=.9, edge=.3)
GLASS = paint("cam", "3b5a62", "86adb0", "dcf0e6", scale=2.0, bump=.1, edge=.9)
DUST = leke(paint("toz", "2c3432", "566360", "85938a", scale=1.8, bump=.5, edge=.25), "0f1618", "b3beae", "123034")
CR = leke(paint("catlak", "16201f", "44585a", "7b8b84", scale=1.6, bump=.5, edge=.2), "030608", "a3b0a2", "0e3a40") # sızan = su
BOY.update(MOSS=MOSS, SOIL=SOIL, CORD=WOOD, CARD=CARD, HEART=MARROW)
K = Takim("assets/models/MDL_030.glb", "zindan")
parts, UC = {}, set()
def add(name, *objs):
    o = parts[name] = tek(*objs)
    if name.startswith("iri") and name.endswith("kirik"): put(o, scale=(1, 1, min(1, .44 / max(v.co.z for v in o.data.vertices)))) # Kahraman yanından geçer: en çok 45 cm
def dus(name, *objs, olcek=1.0): add(name, *objs); UC.add(name); return put(bas(parts[name]), scale=olcek)
def dilim(o, cuts, taze, jag=.02, freq=12):
    for p, n in cuts: kes(o, p, n, taze, jag, freq, sade=True)
    return o
def kafa(p, turn, nod=0.0, s=1.0, cene=True): return move(move(skull_parts()[:2 if cene else 1], (0, 0, 0 if cene else -.07), (-nod, 0, 0)), p, (0, 0, turn), s)
def kemik(p, a, l=.4, r=.024): # Uzun kemik
    d = V((math.cos(a), math.sin(a), 0)) * l / 2; p = V(p); q = V((-d.y, d.x, 0)).normalized() * r * .8
    return [tube([(p - d, r * 1.1), (p - d * .8, r), (p + d * .8, r * .9), (p + d, r * 1.1)], BONE, 5)] + [put(orb(r * 1.4, BONE, 1, .002), p + d * s + q * t) for s in (-1, 1) for t in (-1, 1)]
def mum(x, y, h, r, z=0.0): return put(lathe([(r * 2, 0), (r * 1.2, .025), (r, h - .015), (r * 1.05, h), (r * .5, h - .015)], WAX, 7, .005, 8), (x, y, z))

# ================= Uçan ufaklar
b = put(block((.5, .5, .5), STONE, .015, 0, 0), (-.25, -.25, -.25))
dus("parca_0", dilim(b, (((-.17, 0, 0), (-1, .25, -.2)), ((0, -.16, 0), (.2, -1, -.15)), ((0, 0, -.13), (-.25, -.2, -1))), FRESH), put(lathe([(.022, .0), (.014, -.05), (.002, -.11)], MARBLE, 5, .003), (-.08, -.07, -.1))) # Köşesinde küçük sarkıt: tavandandı
b = carve(put(block((.6, .6, .3), FLOOR, .012, 0, 0), (0, 0, -.15)), BAND, (.02, 0, 0), (1.9, 0, 0), (0, .3, 0), (0, 0, 1))
dus("parca_1", dilim(b, (((.13, 0, 0), (1, .3, 0)), ((-.12, 0, 0), (-1, .5, 0)), ((0, .11, 0), (-.1, 1, -.2)), ((0, -.09, 0), (.3, -1, 0)), ((0, 0, -.05), (.15, .1, -1))), FRESH), olcek=.8) # Yer yazısından bir parça
b = carve(put(block((.6, .3, .6), SLAB, .01, 0, 0), (0, .15, 0)), LABEL, (-.075, 0, -.19), (.85, 0, 0), (0, 0, .85), (0, -1, 0))
dus("parca_2", dilim(b, (((.12, 0, 0), (1, .1, .45)), ((-.1, 0, 0), (-1, .2, .3)), ((0, 0, .1), (.2, .1, 1)), ((0, 0, -.12), (-.35, 0, -1)), ((0, .08, 0), (.1, 1, .2))), FRESH), olcek=.85) # Yazılı kapaktan tek harf
m = K.al("sutun", lambda lo, hi: .3 < lo.z < .4 and hi.z < .7 and hi.x > .55 and lo.x < -.5)
dus("parca_3", dilim(m, (((0, 0, 0), (0, 1, 0)), ((.1, -.52, 0), (1, -.4, 0)), ((-.1, -.52, 0), (-1, -.3, 0)), ((0, -.42, .5), (.1, 1, -.2))), CHALK), olcek=.8) # Sütun silmesi
b = carve(put(block((.6, .3, .6), MARBLE, .01, 0, 0), (0, .15, 0)), SEAL, (0, 0, .02), (.8, 0, 0), (0, 0, .8), (0, -1, 0))
dus("parca_4", dilim(b, (((.15, 0, 0), (1, .1, -.3)), ((-.14, 0, 0), (-1, .2, .15)), ((0, 0, .12), (-.25, .1, 1)), ((0, 0, -.1), (.35, 0, -1)), ((0, .07, 0), (.1, 1, .2))), CHALK), olcek=.8) # Mührün göbeğindeki koli
dus("parca_5", tube([(V((math.cos(a) * .1, math.sin(a) * .062, .008 * k)), .017) for k, a in enumerate((.5, 1.4, 2.4, 3.4, 4.4, 5.3))], RUST, 5), link((-.13, 0, .01), (1, 0, .2), (0, 0, 1), .13, .08, .015, RUST, 6)) # Açılmış halka, komşusu takılı
u = kemik((0, 0, 0), 0, .3); kes(u[0], (.07, 0, 0), (1, .5, .4), MARROW, .02, 20); sil(*u[3:])
dus("parca_6", u[:3], [tube([(V((.05, y, z)), .009), (V((l, y * 1.4, z)), .002)], MARROW, 3) for y, z, l in ((.012, -.008, .13), (-.012, .004, .11))])
dus("parca_7", kesek())

# ================= İri taşlar
# 0: iki kaburga taşı ve üstlerinde kalan tonoz dolgusu. Alt silmesi hiç bozulmamış, yanında taşçı işareti.
def yay(z): return K.al("kemer", lambda lo, hi: abs(lo.z - z) < .02 and lo.x < -.7 and hi.y - lo.y > .5), K.al("kemer", lambda lo, hi: lo.x < -.7 and abs(lo.z - {3.67: 3.59, 3.91: 3.79}[z]) < .02 and hi.y - lo.y < .25)
def duz(o): return put(put(o, (1.5, 0, -4.15)), rot=(0, math.radians(50), 0))
uc = lambda o, f, i=0: f(v.co[i] for v in o.data.vertices)
tas = [[yatak(duz(o), FRESH) for o in yay(z)] for z in (3.67, 3.91)]
[yatak(t[0], STONE, 2, .8, -1) for t in tas] # Alt yüz: silmenin iki yanı
if uc(tas[0][0], min) > uc(tas[1][0], min): tas.reverse()
carve(tas[0][0], LABEL, (uc(tas[0][0], min) + .22, -.36, -.02), (.4, 0, 0), (0, 0, .32), (0, -1, 0))
orta = uc(tas[0][0], max); harc = put(block((.05, .56, .5), FRESH, .015, 0, 0), (orta, -.02, (uc(tas[0][0], min, 2) + uc(tas[0][0], max, 2)) / 2)); ust_z = uc(tas[0][0], max, 2)
cift = tek(tas, harc); kes(cift, (orta + .36, 0, 0), (1, .15, .35), FRESH, .06)
dolgu = [put(block((R(.3, .42), .27, .2), STONE, .025, 0, .02), (orta + x, y, ust_z + .05), (s * .25, R(-.05, .05), R(-.1, .1))) for x, y, s in ((-.22, -.17, 1), (.12, -.18, 1), (-.02, .17, -1))]
i0 = kopya(cift); dus("iri_0", i0, [kopya(d) for d in dolgu], [branch((orta - .3, .1, ust_z), (-.3, .2, -1), .5, .02, WOOD, 4, .3, .1)[0]]); put(parts["iri_0"], rot=(-1.9, 0, 0)) # Silmesi kameraya döner
a, b = bol(cift, (orta, 0, 0), (1, 0, .05), FRESH, .03); a1, a2 = bol(a, (orta - .22, 0, 0), (.8, .5, .2), FRESH, .06)
add("iri_0_kirik", yat(b, .42, .04, (.08, -.03, .4), .08, .37, FRESH, (.25, -.1, 1)), yat(a1, -.44, .26, (math.pi / 2, .1, .9), .08, .36, FRESH, (-.2, .1, 1)), yat(a2, -.2, -.36, (-math.pi / 2, .05, -.4), .06, .36, FRESH, (.1, .25, 1)),
    yat(dolgu[0], .3, -.55, (.2, .1, .7), .03), yat(dolgu[1], -.7, -.12, (.3, 2.9, 1.4), .04), yat(dolgu[2], .08, .52, (-.2, .1, .3), .05), toz(0, 0, .8, .68, .07, DUST), moloz(7, 0, .05, .055, .78, STONE, FRESH))

# 1: tavanın göbek taşı: loncanın teslim mührü. Dört kaburganın kökü üstünde kopmuş. Kırılınca mühür üçe bölünür.
def gobek(): # Mühür -Z'ye bakar, tavandaki gibi
    g = put(lathe([(.36, -.17), (.42, -.13), (.4, -.04), (.45, .02), (.44, .15), (.38, .18)], MARBLE, 16, .006), (0, 0, 0)); carve(g, SEAL, (0, 0, -.17), (.76, 0, 0), (0, -.76, 0), (0, 0, -1)); return g
def kol(a, l): # Kaburga kökü
    b = kes(put(block((.5, .3, .26), STONE, .02, 0, .03), (.5, 0, .04)), (.36 + l, 0, 0), (1, R(-.3, .3), R(-.2, .3)), FRESH, .05); r = put(lathe([(.085, -.05), (.09, .3)], MARBLE, 6, .004), (.34, 0, -.1), (0, math.pi / 2, 0)); kes(r, (.36 + l, 0, 0), (1, .1, .1), CHALK, .03, sade=True)
    return move([b, r], (0, 0, 0), (0, 0, a))
g = gobek(); i1 = kopya(g); kollar = [kol(k * math.pi / 2 + .5, l) for k, l in enumerate((.26, .16, .3, .2))]
dus("iri_1", put([i1] + [kopya(o) for k in kollar for o in k], rot=(-2.05, 0, 0)))
put(g, rot=(math.pi, 0, 0)); kes(g, (0, 0, -.1), (0, 0, -1), FRESH, .03, sade=True); a, b = bol(g, (.03, 0, 0), (1, .28, 0), CHALK, .06); b1, b2 = bol(b, (0, -.02, 0), (-.25, 1, 0), CHALK, .05)
add("iri_1_kirik", yat(a, -.3, .02, (.04, .1, .12), .04), yat(b1, .3, -.3, (-.12, -.05, -.3), .02), yat(b2, .38, .27, (.1, -.14, .22), .02), yat(tek(kollar[0]), -.35, -.6, (.3, 0, .3), .05), yat(tek(kollar[2]), .02, .62, (1.2, 0, -.5), .05), yat(kollar[1][0], .78, -.02, (.2, .3, 1.2), .05),
    toz(.03, 0, .82, .7, .06, DUST), moloz(7, .05, 0, .05, .8, MARBLE, CHALK)); sil(kollar[1][1], *kollar[3])

# 2: mezarlığın kökü taşı yarmış; aynı taşta mahkûm zinciri. Halkası boş: tutulan kişi gitmiş.
t = yatak(duz(yay(3.67)[0]), FRESH); bas(t); kes(t, (.2, .1, .2), (1, .4, .9), FRESH, .06); kes(t, (-.25, -.2, .2), (-.9, -.7, .8), FRESH, .06); alt_z = uc(t, min, 2)
plaka = lambda: put(block((.17, .17, .03), RUST, .003, 0, 0), (.12, 0, alt_z - .01))
kokler = lambda: [branch((-.12, .05, alt_z + .1), (-.15, .1, -1), .62, .035, WOOD, 5, .25, .1)[0], branch((-.2, -.12, alt_z + .1), (-.3, -.3, -1), .45, .022, WOOD, 4, .3, .1)[0], branch((-.02, .12, alt_z + .1), (.1, .3, -1), .4, .018, WOOD, 4, .3, .1)[0], tube([(V((-.1, .05, alt_z + .08)), .034), (V((-.22, .2, .0)), .03), (V((-.14, .3, .2)), .026), (V((.02, .2, uc(t, max, 2) + .01)), .018)], WOOD, 5)]
i2 = kopya(t); dus("iri_2", i2, kokler(), plaka(), chain([(.12, 0, alt_z - .02), (.13, 0, alt_z - .4)], RUST, .13, .017), link((.13, 0, alt_z - .5), (0, 0, 1), (1, .3, 0), .19, .19, .02, RUST, 8))
a, b = bol(t, (-.03, 0, 0), (1, .3, .1), FRESH, .07); random.seed(382)
add("iri_2_kirik", yat(a, -.3, .16, (math.pi / 2, .1, .5), .07, .38, FRESH, (.15, .1, 1)), yat(b, .36, .1, (.1, -math.pi / 2, -.4), .06, .36, FRESH, (-.2, -.2, 1)), chain([(.36, -.2, .16), (.34, -.4, .035), (.05, -.6, .03), (-.12, -.52, .03)], RUST, .13, .017), link((-.24, -.5, .03), (1, .3, 0), (-.3, 1, 0), .19, .19, .02, RUST, 8), put(block((.17, .17, .03), RUST, .003, 0, 0), (.36, -.22, .1), (.9, .1, .1)),
    [branch(p, d, l, r, WOOD, 4, .3, .04)[0] for p, d, l, r in (((-.35, .2, .3), (-.8, -.6, -.3), .6, .032), ((-.2, .3, .25), (.2, 1, -.4), .45, .024), ((-.4, 0, .2), (-.3, -1, -.3), .5, .02))], toz(0, -.05, .75, .65, .06, DUST), moloz(6, 0, 0, .05, .72, STONE, FRESH), kesek_at((-.55, .3, .03), 1.2))

# 3: ölü gözü olan duvar levhası. İçinde kafatası ve sönmüş mumu; altındaki adın yarısı kopmuş.
def goz(kafali=True):
    w, h, d = .5, .42, .17 # yarım en, yarım boy, yarım derinlik
    o = [put(block((2 * w, 2 * d, .2), SLAB, .015, 0, .025), (0, 0, -h + .1)), put(block((2 * w, 2 * d, .16), STONE, .015, 0, .025), (0, 0, h - .08))] + [put(block((.18, 2 * d, 2 * h - .3), STONE, .015, 0, .02), (s * (w - .09), 0, .02)) for s in (-1, 1)]
    o += [put(block((2 * w - .3, .05, 2 * h - .3), VOID, .008, 0, 0), (0, d - .04, .02))]; carve(o[0], BAND, (.12, -d, -h + .1), (1.5, 0, 0), (0, 0, .17), (0, -1, 0)); g = tek(o)
    kes(g, (.34, 0, .25), (1, .1, .8), FRESH, .05); return kes(g, (-.4, 0, -.3), (-1, .15, -.7), FRESH, .04)
g = goz(); i3 = kopya(g); dus("iri_3", i3, kafa((-.04, -.03, -.225), .15, .15, 1.0), mum(.22, -.08, .1, .035, -.225), put(orb(.05, WAX, 1, .01, 7, (1, .7, .3)), (.22, -.1, -.22)))
a, b = bol(g, (.02, 0, 0), (1, 0, -.3), FRESH, .05); sirt = lambda o, x, y, yaw, t=0.0: yat(o, x, y, (-math.pi / 2 + t, 0, yaw), .03)
add("iri_3_kirik", sirt(a, -.34, .16, .22, .08), sirt(b, .36, .14, -.3, -.06), kafa((-.02, -.5, 0), .5, .55, 1.05, False), put(skull_parts()[1], (.26, -.62, -.01), (0, 0, 1.2)), kemik((.5, -.52, .03), .5, .34, .02), put(lathe([(.035, 0), (.035, .1), (.02, .09)], WAX, 7, .004), (-.36, -.52, .035), (1.57, 0, 1.1)),
    toz(0, -.05, .82, .68, .06, DUST), moloz(7, 0, -.1, .05, .78, STONE, FRESH))
sil(*[o for o in bpy.context.scene.objects if o.name.startswith("p") and not o.name.startswith("parca") and o not in parts.values()])

# ================= Sütun: demir çemberin hemen üstünden kırılır. Çember çatlağı yıllarca tuttu, sonunda açıldı.
s = K.al("sutun", lambda lo, hi: lo.z > .1 or hi.x > .6); egri = V((.12, -.08, 1)); ust, alt = kopya(s), s
kes(alt, (0, 0, 1.3), egri, CHALK, .09, 4.2); kes(ust, (0, 0, 1.3), -egri, CHALK, .09, 4.2)
add("sutun_alt", alt, tube([(V((0, 0, 1.12)), .035), (V((.01, 0, 1.42)), .035), (V((.06, .02, 1.5)), .03)], RUST, 6), moloz(3, .3, .5, .05, .2, MARBLE, CHALK, .4), moloz(4, .25, -.72, .055, .3, MARBLE, CHALK), toz(.1, -.66, .5, .3, .06, DUST, 13))
yat_ust = kopya(ust); dus("sutun_ust", ust); put(parts["sutun_ust"], (0, 0, -1.3 - uc(parts["sutun_ust"], min, 2) + uc(yat_ust, min, 2)))
o = parts["sutun_ust"]; put(o, ((uc(yat_ust, min) + uc(yat_ust, max)) / 2, (uc(yat_ust, min, 1) + uc(yat_ust, max, 1)) / 2, 0))
d1, d2, bas_ = tambur(yat_ust, 1.2, 1.6), tambur(yat_ust, 1.7, 2.0), tambur(yat_ust, 2.1, 3.2); sil(yat_ust); [yatak(o, MARBLE, 2, .85, y) for o, y in ((d1, 0), (d2, 0), (bas_, -1))]
d2a, d2b = bol(d2, (.04, 0, 1.85), (1, .3, .2), CHALK, .06); kes(bas_, (.45, .45, 2.7), (1, 1, .1), FRESH, .06)
add("sutun_yatik", yatir(d1, .72, .02, 1.0, .12, .05), yatir(d2a, 1.2, .16, 2.0, -.2, .05), yatir(d2b, 1.28, -.42, .4, .7, .05, .15), yatir(bas_, 2.05, .08, .72, -.25, .3, .8), tube([(V((.92, .02, .36)), .034), (V((1.06, .04, .34)), .034), (V((1.15, .08, .28)), .028)], RUST, 6),
    tube([(V((1.5 + math.cos(a) * .4, -.55 + math.sin(a) * .3, .03 + .05 * (k % 2))), .022) for k, a in enumerate((.2, 1.1, 2.0, 2.9, 3.8, 4.7))], RUST, 4), toz(1.5, 0, 1.1, .66, .06, DUST, 15), moloz(8, 1.6, -.1, .06, .85, MARBLE, CHALK))

# ================= Kitabe ikiye bölünmüş, önündeki kül küpü devrilmiş. İçinden ulaşmamış mektuplar çıkmış.
t = K.al("kitabe", lambda lo, hi: hi.z > 1.2); taban = K.al("kitabe", lambda lo, hi: lo.z < .0 and hi.z < .2 and hi.x - lo.x > .9 or lo.y > .1 and hi.z > .5 and hi.z < .7 or lo.x < -.3 and .1 < lo.z < .2 and hi.z < .3 and lo.y > -.4)
a, b = bol(t, (0, 0, .62), (.4, -.3, 1), FRESH, .06, freq=6); b1, b2 = bol(b, (-.15, 0, .95), (-1, 0, .5), FRESH, .04)
kup = K.al("vazo_1", lambda lo, hi: hi.z > .5 and hi.x - lo.x > .6 or lo.x > .2); kes(kup, (-.05, 0, .3), (-.75, -.2, .75), CLAY, .05, 7, bos=True); ic = kopya(kup); ic.data.flip_normals(); put(ic, (0, 0, -.28), (0, 0, 0)); put(ic, scale=.94); put(ic, (0, 0, .28)); kk = slot(ic, SOIL)
for p in ic.data.polygons: p.material_index = kk
def cini(x, y, r, a): o = block((r * 2, r * 1.5, .022), CLAY, .008, 0, 0); kes(o, (r * .4, r * .3, 0), (1, .8, 0), CLAY, .01, 9, sade=True); return put(o, (x, y, .03), (R(-.25, .25), R(-.25, .25), a))
mektup = [put(block((.16, .11, .008), CARD, .005, 0, 0), (x, y, z), (R(-.2, .2), R(-.2, .2), a)) for x, y, z, a in ((-.42, -.95, .06, .4), (-.24, -.9, .05, 1.5), (-.52, -1.08, .02, 2.2))]; carve(mektup[0], LABEL, (-.42, -.95, .06), (.14, .05, 0), (-.03, .08, 0), (0, 0, 1))
add("mezar_kirik", taban, a, yuzu_yukari(b1, .28, -.66, -.3, .03, .28), yuzu_yukari(b2, -.05, -.98, .5, .02, .3), move([kup, ic], (-.55, -.62, .02), (.5, .5, .2), .85), [cini(*q) for q in ((-.28, -.72, .09, .3), (-.72, -.98, .08, 2), (-.85, -.72, .07, 1), (-.2, -1.12, .06, 4))], mektup,
    toz(-.42, -.88, .4, .3, .06, DUST, 13), toz(.25, -.6, .5, .4, .04, DUST, 13), moloz(5, .15, -.6, .045, .5, SLAB, FRESH))

# ================= Mangal: direk eğilmiş, tas zincirinden kopup közünü dökmüş, dipteki yağ testisi kırılmış.
sec = lambda f: K.al("fener", f)
kaide = sec(lambda lo, hi: hi.z < .6 and hi.x - lo.x > .25 and not (lo.x > .1 and hi.y < 0) or lo.z < 0)
direk = sec(lambda lo, hi: lo.z > .25 and hi.z > 1.3 and lo.x < .1 and hi.x - lo.x > .08 or hi.z > 2.55 and hi.x - lo.x > .1 and lo.z > 2.3)
egri_direk(direk, .5, 1.0, 1.72, -1.15)
canak = sec(lambda lo, hi: lo.x > .35 and .4 < hi.x - lo.x < .5 and hi.z < 2.1); bas(canak); canak = tek(canak, put(orb(.19, VOID, 1, .01, scale=(1, 1, .28)), (0, 0, .0))); put(canak, rot=(1.05, .2, 0)); put(canak, (1.0, -2.0, -uc(canak, min, 2) - .02))
testi = sec(lambda lo, hi: lo.x > .1 and hi.y < -.1 and hi.z < .4); kes(testi, (.2, -.2, .27), (.4, -.2, 1), CLAY, .03, 14, bos=True)
koz = [put(block((R(.07, .1), .055, .05), VOID, .012, 0, 0), (x, y, .025), (R(-.4, .4), R(-.4, .4), R(0, 3))) for x, y in ((1.0, -2.12), (1.12, -2.3), (.9, -2.28), (1.22, -2.12), (.82, -2.42), (1.05, -2.42), (1.3, -2.32))]
kul = toz(1.04, -2.26, .36, .28, .03, DUST, 13, leke_=lambda c: (0, .75, 0) if c.length < .22 else (.75, 0, 0)); yag = toz(.34, -.4, .3, .22, .008, DUST, 13, leke_=lambda c: (.85, 0, .3) if c.length < .2 else (.5, 0, .2))
cam = [put(levha([(-s, -s * .5), (s * .9, -s * .7), (s * .2, s)], GLASS, GLASS, 0, .012), (x, y, .015), (R(-.25, .25), R(-.25, .25), R(0, 6))) for x, y, s in ((.36, -.3, .05), (.5, -.46, .06), (.28, -.52, .045), (.6, -.3, .04), (.14, -.44, .04))] # Sönmez ışığın adak camı
add("fener_kirik", kaide, direk, canak, testi, koz, kul, yag, cam, cini(.45, -.22, .05, 1), cini(.2, -.58, .045, 2.5), chain([(.62, -1.72, .02), (.8, -1.78, .02)], IRON, .105, .012), moloz(4, -.25, -.4, .04, .2, STONE, FRESH))

# ================= Yerdeki izler ve toz
random.seed(384); catlaklar(add, CR, FLOOR, FRESH, DUST, .8) # Zindanda yarıktan su sızar
add("toz_yigini_0", toz(0, 0, .5, .42, .1, DUST, 15, (1.0, .72, .38)), moloz(8, 0, 0, .04, .42, STONE, FRESH, .03), put(lathe([(.035, 0), (.022, .09), (.003, .2)], MARBLE, 6, .005), (-.2, .05, .1), (1.4, 0, .9)), put(lathe([(.03, 0), (.02, .06), (.012, .09)], MARBLE, 6, .005), (.22, -.18, .07), (1.5, 0, 2.2))) # Kırılan sarkıtlar
add("toz_yigini_1", toz(-.08, .04, .42, .5, .1, DUST, 15, (1.0, .72, .38)), toz(.3, -.18, .26, .2, .07, DUST, 11, (1.0, .5)), moloz(7, .05, -.05, .035, .48, STONE, FRESH, .02), kemik((-.12, -.3, .05), .4, .26, .017), branch((.0, .15, .1), (1, .3, 0), .4, .016, WOOD, 4, .4)[0])

sil(*[o for o in bpy.context.scene.objects if o not in parts.values()])
pisir(parts, UC, "kirik_zindan", 1024, 4 if FAST else 12, {"taze_tas": 1.0, "toprak": .6, "yosun_kesek": .8, "toz": .6, "koli": 1.6, "demir": .9, "pas": .9, "kemik": 1.4, "karanlik": .5})
export(list(parts.values()), "assets/models/MDL_038.glb", 12000)
