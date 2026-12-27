"""MDL_081 Buz Madeni yıkım parçaları. Tek atlas: kirik_maden_*. Kesme tezgâhı kirik.py, boya ve resimler MDL_080'in baş bölümü.
Hikâye: ocak bir anda dondu, şimdi yavaş yavaş dağılıyor. Kopan her buzun içinden o günün bir parçası çıkar: miğfer, mektup, kayış."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
import kirik
_src = (kirik.HERE / "MDL_080.py").read_text().split("\n# ================= Zemin:")[0]
exec(compile(_src, "MDL_080.py", "exec"), globals()) # Boyalar, resimler, lamba, miğfer, kristal
from kirik import kes, bol, yat, bas, tek, kopya, sil, moloz, toz, leke, kiymik, catlaklar, levha, yarik, yatir, boya_ver, etiket, BOY, slot
kirik._soft.clear(); random.seed(81); noise.seed_set(81)
def koy(o, *a, **k): return [koy(x, *a, **k) for x in o] if isinstance(o, (list, tuple)) else put(o, *a, **k)
kirik.put = koy; kirik._ns["OYMA"] = OYMA # Sahne sıfırlandı: oyma resmi yenisidir

FRESH = paint("taze_buz", "1e557a", "4688a8", "88bccf", scale=1.6, bump=.5, edge=.9) # Yeni kırılmış ağız: soluk, parlak
CHALK = paint("taze_kaya", "39404e", "6e7888", "a8b2bc", scale=2.4, bump=.7, edge=.75)
HEART = paint("taze_agac", "4c3a28", "93734e", "ccaa78", scale=2.2, stroke=(2.2, 2.2, .35), bump=.8, edge=.5) # Kütüğün içi hâlâ kuru
GLASS = paint("cam", "4a5a50", "a0a890", "f0ecc8", scale=2.0, bump=.1, edge=.9)
DUST = leke(paint("kar_toz", "3c5474", "7690ae", "a8c0d2", scale=1.5, bump=.5, edge=.2), "142440", "cfe2ec", "2a1c10")
CR = leke(paint("catlak", "10284a", "1f4f7c", "5a9cc0", scale=1.6, bump=.4, edge=.2), "010614", "bfe6f2", "2fa8e0") # sızan = alttan vuran gök buzu ışığı
OIL = leke(paint("yag", "15100c", "30241a", "5a4630", scale=1.6, bump=.2, edge=.2), "0a0706", "8a6a3a", "2a1c10")
BOY.update(MOSS=SNOW, SOIL=ROCK, CORD=CORD, CARD=CARD, HEART=HEART); kirik.LABEL = LABEL
K = kirik.Takim("assets/models/MDL_080.glb", "maden")
parts, UC = {}, set()
def add(name, *objs):
    o = parts[name] = tek(*objs)
    if name.startswith("iri") and name.endswith("kirik"): put(o, scale=(1, 1, min(1, .44 / max(v.co.z for v in o.data.vertices)))) # Kahraman yanından geçer
def dus(name, *objs): add(name, *objs); UC.add(name); return parts[name]
def merkez(name): return bas(parts[name])
def kir(o, *cuts, mat=None, jag=.02): [kes(o, p, n, mat or FRESH, jag, 10, sade=True) for p, n in cuts]; return o
kar = lambda x, y, rx, ry, h: toz(x, y, rx, ry, h, DUST, 13)

# ================= Uçan ufaklar: 0-2 buz, 3 sarkıt ucu, 4 kaya, 5 demir, 6 kıymık, 7 kar topağı
dus("parca_0", kir(put(block((.5, .5, .4), ICE, .01, 0, 0), (0, 0, 0)), ((.13, 0, 0), (1, .3, .3)), ((-.12, 0, 0), (-1, .5, -.2)), ((0, .11, 0), (.2, 1, .3)), ((0, -.1, 0), (-.3, -1, .2)), ((0, 0, -.08), (.2, .1, -1)))); put(merkez("parca_0"), scale=.68)
dus("parca_1", kir(put(block((.6, .5, .3), FROZE, .008, 0, 0), (0, 0, 0)), ((.17, 0, 0), (1, .8, .1)), ((-.15, 0, 0), (-1, .6, 0)), ((0, -.09, 0), (.2, -1, 0)), ((0, 0, .025), (.1, .1, 1)), ((0, 0, -.03), (0, .2, -1)))); put(merkez("parca_1"), scale=.68)
dus("parca_2", crystal((0, 0, -.15), (0, 0, 1), .33, .07, FROZE, 6), crystal((.03, .02, -.12), (.5, .3, 1), .2, .045, ICE, 5)); merkez("parca_2")
dus("parca_3", kir(icicle((0, 0, .18), .38, .075, FROZE), ((0, 0, .14), (.3, .1, 1)))); koy(merkez("parca_3"), rot=(0, 1.2, 0))
dus("parca_4", kir(put(block((.5, .5, .4), ROCK, .015, 0, 0), (0, 0, 0)), ((.11, 0, 0), (1, .2, .4)), ((-.13, 0, 0), (-1, .4, -.3)), ((0, .1, 0), (-.2, 1, .2)), ((0, -.12, 0), (.3, -1, -.3)), ((0, 0, -.09), (0, .2, -1)), mat=CHALK)); put(merkez("parca_4"), scale=.68)
dus("parca_5", link((0, 0, 0), (1, 0, 0), (0, 1, 0), .2, .13, .02, RUST, 7), link((.14, 0, 0), (1, .2, 0), (0, 0, 1), .2, .13, .02, RUST, 7), tube([(V((-.07, 0, 0)), .02), (V((-.17, .03, .02)), .017), (V((-.21, .07, .03)), .008)], RUST, 5)); merkez("parca_5")
w = kir(put(block((.36, .09, .08), TX, .004, 0, 0), (0, 0, 0)), ((0, 0, .015), (.1, .15, 1)), ((.13, 0, 0), (1, .1, .1)), mat=HEART); dus("parca_6", w, kiymik((.12, 0, -.01), (1, .1, .15), .05, 5), rivet((-.12, -.047, -.01), .014)); merkez("parca_6")
dus("parca_7", put(orb(.1, SNOW, 1, .03, 9, (1.15, 1, .75))), put(orb(.055, SNOW, 1, .015, 9), (.09, .05, -.03)), pebble((-.06, -.05, -.05), .035, ICE)); merkez("parca_7")

# ================= İri parçalar (tavandan düşer) ve yerdeki kırıkları
def blok(): # 0: içinde miğfer kalmış buz kütlesi
    o = put(block((.86, .72, .66), SHOW, .03, 1, .06), (0, 0, 0)); kir(o, ((.32, 0, 0), (1, .4, .35)), ((-.34, .1, 0), (-1, .7, .3)), ((0, 0, -.22), (.25, -.2, -1)), jag=.04)
    return picture(o, IS_KAZMA, (.12, -.36, -.02), (1.05, 0, 0), (0, 0, 1.05), (0, -1, 0))
random.seed(810); i0 = blok(); dus("iri_0", i0, [icicle((x, y, -.2), l, .05) for x, y, l in ((-.15, .1, .3), (.12, -.1, .24), (.0, .2, .2))], put(orb(.26, SNOW, 1, .02, 4, (1.2, 1, .22)), (-.05, .03, .33))); merkez("iri_0")
random.seed(810); b = blok(); a1, a2 = bol(b, (.02, 0, 0), (1, .25, .1), FRESH, .05); a11, a12 = bol(a1, (-.05, 0, -.02), (.1, .9, .4), FRESH, .05)
add("iri_0_kirik", yat(a2, .4, .05, (.1, .2, .5), .05, .4, FRESH, (.2, -.1, 1)), yat(a11, -.32, -.32, (1.4, .1, .3), .05, .34, FRESH), yat(a12, -.25, .38, (.2, .1, 1.1), .06, .36, FRESH, (-.2, .1, 1)), helmet((.08, -.5, .02), (.25, .3, .6), .95), kar(0, 0, .85, .7, .06), moloz(11, 0, .05, .055, .8, FROZE, FRESH))
def salkim(): return [kir(chunk(0, 0, .5, (.62, .52, .26), ROCK, (.05, .04, .3)), ((0, 0, .56), (.1, .05, 1)), mat=CHALK), *[icicle((x, y, .42), l, r, ICE if k % 2 else FROZE) for k, (x, y, l, r) in enumerate(((0, 0, .95, .14), (.18, .08, .7, .1), (-.18, .06, .75, .11), (.05, -.17, .55, .09), (-.12, -.14, .42, .07)))]]
random.seed(811); dus("iri_1", salkim()); merkez("iri_1") # 1: tavan taşına asılı sarkıt salkımı
random.seed(811)
def koz(l, r, a, x, y, m): o = sanat.lathe([(r, 0), (r * .66, l * .45), (.006, l)], m, 6, .006); kes(o, (0, 0, .03), (.2, .1, -1), FRESH, .02, sade=True); return yat(o, x, y, (0, 1.5, a), .015)
add("iri_1_kirik", yat(salkim()[0], -.1, .12, (.2, -.1, .4), .05), koz(.7, .13, .3, .5, -.25, ICE), koz(.5, .1, 2.6, -.5, -.25, FROZE), koz(.42, .1, -1.1, .1, -.5, FROZE), koz(.4, .08, 1.4, .45, .35, ICE), kar(0, -.05, .78, .66, .06), moloz(9, .05, -.05, .05, .75, FROZE, FRESH))
def kiris(): # 2: tavan kirişi; demir çemberi üstünde, asılı etiketi sallanır
    o = put(block((1.3, .24, .22), TX, .012, 2, .02), (0, 0, 0)); kes(o, (.58, 0, 0), (1, .3, .1), HEART, .06); kes(o, (-.56, 0, 0), (-1, .2, .2), HEART, .06); return o
random.seed(812); cember = lambda x: put(block((.09, .275, .255), RUST, .002, 0, .012), (x, 0, 0))
dus("iri_2", kiris(), cember(.15), kiymik((.56, 0, 0), (1, .1, 0), .1, 7), kiymik((-.54, 0, 0), (-1, 0, .1), .1, 7), icicles((-.4, -.08, -.1), (.45, -.08, -.1), 5, .26, .03), etiket((-.25, -.15, -.02), .2), put(orb(.2, SNOW, 1, .015, 4, (1.6, .5, .2)), (-.1, 0, .115))); merkez("iri_2")
k = kiris(); a, b = bol(k, (.0, 0, 0), (1, .25, -.2), HEART, .05); a = tek(a, kiymik((-.02, 0, 0), (1, 0, .1), .1, 6)); b = tek(b, cember(.2), kiymik((.03, 0, 0), (-1, 0, .1), .1, 6))
add("iri_2_kirik", yat(a, -.36, .14, (.2, 0, .35), .02), yat(b, .4, -.12, (-.3, 0, -.45), .02), koy(etiket((0, 0, 0), 0), (.0, -.42, .03), (-1.45, 0, .5)), kar(0, 0, .65, .48, .045), moloz(5, 0, 0, .045, .6, FROZE, FRESH), [put(tube([(V((-l, 0, 0)), .012), (V((l, .01, .01)), .004)], HEART if j % 2 else TX, 3), (R(-.6, .6), R(-.45, .45), .02), (0, 0, R(0, 6))) for j, l in enumerate((.09, .13, .07, .11, .12))])
def damarli(): # 3: devrilen buz işinin parçası: kaya kabuğu, içinde parlak gök buzu
    o = kir(chunk(0, 0, 0, (.8, .66, .6), ROCK, (.1, .2, .3)), ((0, -.12, 0), (.15, -1, .3)), mat=ICE); return o
random.seed(814); dus("iri_3", damarli(), cluster((.05, -.14, -.05), 1, .1, .05, .1, FROZE), crystal((.1, -.1, .0), (.3, -1, .25), .34, .09, FROZE), crystal((-.12, -.08, .05), (-.3, -1, .4), .28, .08, FROZE), crystal((.0, -.1, -.14), (0, -1, -.1), .22, .06, ICE, 5)); merkez("iri_3")
random.seed(814); a, b = bol(damarli(), (0, 0, .0), (.9, .1, .3), CHALK, .05)
add("iri_3_kirik", yat(a, -.34, .1, (-.6, .1, .2), .05, .4, CHALK), yat(b, .4, .02, (-.5, -.2, -.5), .05, .36, CHALK), koz(.4, .1, -.6, -.05, -.42, FROZE), koz(.32, .09, 2.2, .3, .42, FROZE), kar(0, 0, .78, .62, .055), moloz(7, 0, 0, .055, .75, ROCK, CHALK), moloz(6, 0, -.1, .05, .7, FROZE, FRESH))

# ================= Destek direkleri: demir çember patlar, dört kütük kaburga gibi ayrılır. Takımın kendi modelinden kesilir.
S = K.al("sutun"); egri = V((.14, -.10, 1)); alt, ust = kopya(S), kopya(S); sil(S)
kes(alt, (0, 0, 1.3), egri, HEART, .13, 4.0); kes(ust, (0, 0, 1.3), -egri, HEART, .13, 4.0)
YER = ((-.2, -.17), (.19, -.2), (.21, .18), (-.18, .2))
add("sutun_alt", alt, [kiymik((x, y, 1.3 - x * .14 + y * .1), (R(-.2, .2), R(-.2, .2), 1), .13, 5) for x, y in YER], moloz(5, .45, -.4, .05, .3, FROZE, FRESH), kar(.1, -.55, .55, .35, .07))
yan = kopya(ust); dus("sutun_ust", put(ust, (0, 0, -1.3)))
def kutuk(l, r): o = sanat.lathe([(r * .98, 0), (r, l * .3), (r * .96, l * .7), (r * .94, l)], TZ, 8, .018, 2.0); kes(o, (0, 0, .05), (.2, .1, -1), HEART, .08); return tek(o, kiymik((0, 0, .06), (0, .1, -1), r * .8, 5))
sil(yan)
add("sutun_yatik", yatir(kutuk(1.35, .17), 1.5, -.3, .4, .06, .03), yatir(kutuk(1.25, .18), 1.55, .22, 1.4, -.1, .03), yatir(kutuk(1.2, .165), 1.62, -.06, 2.4, .02, -.24), yatir(kutuk(.9, .16), 1.3, .62, 2.0, .5, .02),
    put(block((.17, 1.15, .4), TY, .02, 1, .02), (2.45, .05, .19), (.05, .12, -.18)), put(block((1.1, .4, .16), TX, .02, 1, .02), (2.3, -.62, .1), (.08, -.1, -.5)), put(lathe([(.42, 0), (.435, .012), (.435, .08), (.42, .09)], RUST, 10, .004), (1.35, -.62, .05), (.12, .16, 0)), kar(1.6, 0, 1.15, .7, .07), moloz(12, 1.8, -.05, .055, .9, FROZE, FRESH), helmet((.75, .5, .0), (.1, .2, 1.1), .9))

# ================= Küçük köşe: anma levhası ikiye bölünmüş, mumlar kar içinde sönmüş; kask yuvarlanmış
lev = carve(put(block((.36, .035, .28), PX, .004, 0, .006), (0, 0, 0)), TABLET, (0, -.018, 0), (.33, 0, 0), (0, 0, .25), (0, -1, 0)); l1, l2 = bol(lev, (.03, 0, 0), (1, 0, .35), HEART, .03)
bs = put(block((.8, .5, .14), ROCK, .025, 1, .03), (0, .05, .05)); kes(bs, (.26, -.05, .08), (1, -.5, .5), CHALK, .04)
mum = lambda x, y, a, l=.14: put(lathe([(.045, 0), (.045, l), (.025, l - .01)], WAX, 7, .004), (x, y, .045), (1.57, 0, a))
add("mezar_kirik", bs, yat(l1, -.18, .1, (-1.35, 0, .3), -.12), yat(l2, .42, -.36, (-1.5, 0, -.6), 0), helmet((-.42, -.38, .06), (.9, .5, .4), 1.05, False), helmet((.08, .06, .12), (0, 0, .2), 1.1, False), mum(.12, -.42, .7, .2), mum(-.12, -.32, 2.2, .1), mum(.55, .05, 1.2, .12), [spill((x, y, .01), .07) for x, y in ((.16, -.3), (-.02, -.44))], letter((.2, -.6, .015), (0, 0, .5)), kar(0, -.25, .7, .52, .05), moloz(7, .1, -.3, .045, .55, ROCK, CHALK), moloz(4, -.1, -.3, .04, .5, FROZE, FRESH))

# ================= Fener: direk dibinden kopmuş; lambanın camı saçılmış, yağı kara akmış
dip = beam((0, 0, 0), (.0, 0, .62), .15, None, "T", .01, 1); kes(dip, (0, 0, .42), (.2, -.35, 1), HEART, .09); D = V((.42, -.9, 0)).normalized() # Düştüğü yön
P = lambda t, s=0.0, z=.08: V((D.x * t - D.y * s, D.y * t + D.x * s, z))
post = beam(P(.35, 0, .34), P(2.35, 0, .09), .15, None, "T", .01, 2); ll, fl = lamp((0, 0, 0), 1.2); sil(fl); ll = koy(ll, P(2.2, -.52, .12), (1.45, .1, -.5))
for v in [v for o in ll for v in o.data.vertices]: v.co.z = max(.0, v.co.z * .86) # Ezilmiş
cam = [put(levha([(-s, -s * .5), (s * .9, -s * .7), (s * .2, s)], GLASS, GLASS, 0, .012), P(t, u, .015), (R(-.25, .25), R(-.25, .25), R(0, 6))) for t, u, s in ((2.0, -.75, .07), (2.35, -.8, .08), (2.45, -.55, .06), (1.9, -.45, .05), (2.6, -.7, .06), (2.15, -.95, .05))]
q = P(2.2, -.6, 0); yag = boya_ver(toz(q.x, q.y, .42, .34, .008, OIL, 11, (1.0, .6)), f=lambda c: (.85 if (c - q).length < .33 else .4, 0, 0))
add("fener_kirik", put(block((.6, .6, .18), ROCK, .025, 1, .03), (0, 0, .06)), dip, kiymik((0, 0, .42), (D.x * .3, D.y * .3, 1), .1, 7), post, kiymik(P(.38, 0, .33), tuple(-D + V((0, 0, .3))), .09, 6), beam(P(2.3, .2, .08), P(2.28, -.62, .07), .1, .1), ll, cam, yag, carve(put(block((.34, .03, .22), PX, .003, 0, .006), (0, 0, 0), (-1.45, 0, .4)), LABEL, (0, 0, .015), (.3, 0, 0), (0, .2, 0), (0, 0, 1)), kar(-.1, .1, .42, .36, .1), moloz(6, 1.2 * D.x, 1.2 * D.y, .04, .5, FROZE, FRESH))

# ================= Yerdeki izler ve kar
catlaklar(add, CR, ICE, FRESH, DUST, .9) # Buz çatlar, yarıktan gök buzunun ışığı vurur
random.seed(815)
add("toz_yigini_0", toz(0, 0, .5, .42, .11, DUST, 19, (1.0, .72, .38)), moloz(8, 0, 0, .045, .42, FROZE, FRESH, .03), put(tube([(V((-.12, 0, 0)), .012), (V((.12, .01, .02)), .004)], TX, 3), (.15, -.15, .08), (0, 0, .5)))
add("toz_yigini_1", toz(-.08, .04, .42, .5, .12, DUST, 19, (1.0, .72, .38)), toz(.3, -.18, .26, .2, .07, DUST, 11, (1.0, .5)), moloz(5, .05, -.05, .04, .45, ROCK, CHALK, .02), moloz(5, .05, -.05, .04, .48, FROZE, FRESH, .02), letter((-.1, -.12, .115), (.25, .1, .6), .8))

sil(*[o for o in bpy.context.scene.objects if o not in parts.values()])
kirik.pisir(parts, UC, "kirik_maden", 1024, 4 if FAST else 10, {"deri": 1.2, "kagit": 1.6, "pirinc": 1.2, "ten": 1.4, "kar_toz": .6, "kar": .7, "koli": 1.6, "demir": .9, "pas": .9, "mum": 1.2})
export(list(parts.values()), "assets/models/MDL_081.glb", 12000)
