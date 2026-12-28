"""MDL_092 Dördüncü perdenin ortak yıkım parçaları: Batık Şehir, Kül Ocağı, Saat Kulesi. Tek atlas: kirik_saat_*. Kesme tezgâhı kirik.py, boyalar pirinc.py.
Hikâye: makine kendi ağırlığıyla dağılıyor. Tuğlanın içinden yanmamış mektup, saatin içinden durmuş bir dakika, mermerin içinden deniz kabuğu çıkar.
Ad kuralı: MDL_037 ile aynı adlar ocak ve kulenindir; şehrin beyaz taşı `mermer_*` adlarıyla yanındadır (gorunum.json `yikim.yerine` eşler)."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
import kirik
from kirik import kes, bol, yat, bas, tek, kopya, sil, moloz, toz, leke, kiymik, catlaklar, levha, yarik, yatir, boya_ver, etiket, BOY
import pirinc
from pirinc import *
kirik._soft.clear(); random.seed(92); noise.seed_set(92)
def koy(o, *a, **k): return [koy(x, *a, **k) for x in o] if isinstance(o, (list, tuple)) else put(o, *a, **k)
kirik.put = koy; kirik._ns["OYMA"] = OYMA # Sahne sıfırlandı: oyma resmi yenisidir

FRESH = paint("taze_tugla", "5a2c20", "a05c40", "cf9470", scale=2.6, bump=.7, edge=.7) # Yeni kopan ağız: soluk kiremit
CHALK = paint("taze_tas", "4a4650", "8a8490", "c4bcc0", scale=2.4, bump=.7, edge=.75)
MFRESH = paint("taze_mermer", "7c8a8e", "b4c2c0", "ecf2ea", scale=2.8, bump=.6, edge=.6)
HEART = paint("taze_agac", "4c3422", "93683f", "cc9c68", scale=2.2, stroke=(2.2, 2.2, .35), bump=.8, edge=.5)
SHINE = paint("taze_pirinc", "7a4a14", "d8a040", "fff0b0", scale=2.4, bump=.3, edge=1.0) # Kopan metalin parlak ağzı
DUST = leke(paint("kul_toz", "2a272c", "57525a", "8c868a", scale=1.6, bump=.5, edge=.2), "121014", "b8aca4", "7a2408")
CR = leke(paint("catlak", "17131a", "37313c", "6c6468", scale=1.6, bump=.4, edge=.2), "030204", "a89c98", "ff6414") # sızan = alttaki ateş
OIL = leke(paint("yag", "0a0807", "1e1610", "4a3420", scale=1.6, bump=.2, edge=.2), "040303", "8a5a24", "2a1c10")
BOY.update(MOSS=ASH, SOIL=COAL, CORD=CORD, CARD=CARD, HEART=HEART); kirik.LABEL = LABEL
K = kirik.Takim("assets/models/MDL_091.glb", "pirinc")
parts, UC = {}, set()
def add(name, *objs):
    o = parts[name] = tek(*objs)
    if name.startswith("iri") and name.endswith("kirik"): put(o, scale=(1, 1, min(1, .44 / max(v.co.z for v in o.data.vertices)))) # Kahraman yanından geçer
def dus(name, *objs): add(name, *objs); UC.add(name); return parts[name] # Havada dönen parça: alt yüzü de boyalı
def merkez(name): return bas(parts[name])
def kir(o, *cuts, mat=None, jag=.02): [kes(o, p, n, mat or FRESH, jag, 10, sade=True) for p, n in cuts]; return o
kul = lambda x, y, rx, ry, h: toz(x, y, rx, ry, h, DUST, 13)
def dilim(r, n, k0, k1, th, mat, ic=.62): # Kırık dişli dilimi: dişin k0..k1 arası; iki ucu parlak kopuk
    bm = bmesh.new(); st = math.tau / n; out = []
    for k in range(k0, k1):
        for f, q in ((0, .86), (.18, 1), (.46, 1), (.64, .86)): out.append(((k + f) * st, q * r))
    P = lambda a, q, z: bm.verts.new((math.cos(a) * q, math.sin(a) * q, z)); lay = [[P(a, q, z) for a, q in out] for z in (0, th)] + [[P(a, r * ic, z) for a, _ in out] for z in (th, 0)]; m = len(out)
    for i in range(4):
        for j in range(m - 1): bm.faces.new((lay[i][j], lay[i][j + 1], lay[(i + 1) % 4][j + 1], lay[(i + 1) % 4][j]))
    bm.faces.new([l[0] for l in lay][::-1]); bm.faces.new([l[-1] for l in lay]); bm.normal_update(); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = shell(bm, mat, 32); o.data.materials.append(SHINE); [setattr(p, "material_index", 1) for p in list(o.data.polygons)[-4:]]; return o

# ================= Uçan ufaklar: 0 bazalt, 1 tuğla, 2 dişli parçası, 3 yanık mektup, 4 bakır boru, 5 zincir ve perçin, 6 kıymık, 7 kor taşıyan kömür
dus("parca_0", kir(put(block((.5, .5, .4), ROCK, .015, 0, 0), (0, 0, 0)), ((.11, 0, 0), (1, .2, .4)), ((-.13, 0, 0), (-1, .4, -.3)), ((0, .1, 0), (-.2, 1, .2)), ((0, -.12, 0), (.3, -1, -.3)), ((0, 0, -.09), (0, .2, -1)), mat=CHALK)); put(merkez("parca_0"), scale=.68)
dus("parca_1", kir(put(block((.3, .15, .11), BRICK, .01, 0, .012), (0, 0, 0)), ((.06, 0, 0), (1, .35, .2)))); put(merkez("parca_1"), scale=.85)
dus("parca_2", dilim(.24, 9, 0, 3, .05, BRASS, .5)); put(merkez("parca_2"), scale=.8)
dus("parca_3", letter((0, 0, 0), (.2, .1, .3), .8, BURN), sheet_((.05, .03, .02), (-.5, .4, 1.1), .8, BURN)); merkez("parca_3")
dus("parca_4", tube([(V((-.11, 0, 0)), .045), (V((0, .01, 0)), .042), (V((.1, .03, .01)), .03)], COPPER, 7), put(lathe([(.062, -.015), (.064, .015)], BRASS, 8, 0), (-.08, 0, 0), (0, 1.57, 0))); merkez("parca_4")
dus("parca_5", link((0, 0, 0), (1, 0, 0), (0, 1, 0), .16, .11, .02, RUST, 7), link((.11, 0, 0), (1, .2, 0), (0, 0, 1), .16, .11, .02, RUST, 7), orb(.03, GOLD, 1, 0)); merkez("parca_5")
w = kir(put(block((.36, .09, .08), TX, .004, 0, 0), (0, 0, 0)), ((0, 0, .015), (.1, .15, 1)), ((.13, 0, 0), (1, .1, .1)), mat=HEART); dus("parca_6", w, kiymik((.12, 0, -.01), (1, .1, .15), .05, 5)); merkez("parca_6")
dus("parca_7", put(orb(.085, CHAR, 1, .03, 9, (1.15, 1, .75))), pebble((.08, .05, -.03), .04, EMBER), pebble((-.06, -.05, -.04), .035, COAL)); merkez("parca_7")

# ================= İri parçalar ve yerdeki kırıkları
def baca(): # 0: baca köşesi: tuğla örgü, pirinç bilezik; içinde sıkışıp kalmış bir demet mektup
    o = put(block((.86, .74, .7), BRICK, .02, 1, .03), (0, 0, 0)); kir(o, ((.32, 0, 0), (1, .4, .35)), ((-.34, .1, 0), (-1, .7, .3)), ((0, 0, -.24), (.25, -.2, -1)), jag=.05); return o
random.seed(920); dus("iri_0", baca(), put(block((.6, .79, .1), BRASS, .003, 0, .015), (-.02, 0, .16)), letter((.1, -.2, .36), (.2, .1, .5), 1.0, BURN), rivet((.1, -.4, .16), .03), rivet((-.14, -.4, .16), .03)); merkez("iri_0")
random.seed(920); a1, a2 = bol(baca(), (.02, 0, 0), (1, .25, .1), FRESH, .05); a11, a12 = bol(a1, (-.05, 0, -.02), (.1, .9, .4), FRESH, .05)
add("iri_0_kirik", yat(a2, .4, .05, (.1, .2, .5), .05, .4, FRESH, (.2, -.1, 1)), yat(a11, -.32, -.32, (1.4, .1, .3), .05, .34, FRESH), yat(a12, -.25, .38, (.2, .1, 1.1), .06, .36, FRESH, (-.2, .1, 1)), heap(.08, -.5, .16, .13, .08, 4, PAPER, .5), kul(0, 0, .85, .7, .06), moloz(11, 0, .05, .055, .8, BRICK, FRESH))
def cark(): return tek(dilim(.62, 13, 0, 9, .11, BRASS, .72), put(block((.5, .09, .08), BRASS, 0, 0, .01), (.2, .12, .055), (0, 0, .5)), put(block((.46, .09, .08), BRASS, 0, 0, .01), (-.1, .22, .055), (0, 0, 2.1)), lathe([(.13, 0), (.13, .13), (.08, .15)], GOLD, 9, 0))
dus("iri_1", koy(cark(), rot=(.4, .3, 0)), link((.1, -.1, .3), (0, 0, 1), (1, 0, 0), .24, .15, .03, RUST, 7)); merkez("iri_1") # 1: tavandaki dişli, zinciriyle
add("iri_1_kirik", yat(cark(), -.12, .1, (.12, -.08, .4), .02), yat(dilim(.62, 13, 0, 3, .11, BRASS, .72), .5, -.38, (-.1, .1, 1.9), .02), [link((x, y, .03), (math.cos(t), math.sin(t), 0), (-math.sin(t), math.cos(t), .4), .2, .13, .026, RUST, 6) for x, y, t in ((.55, .2, .3), (.7, .28, .7), (.8, .42, 1.2))], boya_ver(toz(-.3, -.42, .34, .24, .008, OIL, 11, (1.0, .6)), f=lambda c: (.6, 0, 0)), kul(0, 0, .75, .6, .05), moloz(7, 0, -.05, .05, .75, ROCK, CHALK))
def kiris(): o = put(block((1.3, .24, .22), TX, .012, 2, .02), (0, 0, 0)); kes(o, (.58, 0, 0), (1, .3, .1), HEART, .06); kes(o, (-.56, 0, 0), (-1, .2, .2), HEART, .06); return o
cember = lambda x: put(block((.09, .275, .255), IRON, .002, 0, .012), (x, 0, 0)) # 2: tavan kirişi; altında asılı bir kuş kafesi kadar küçük saat
random.seed(922); dus("iri_2", kiris(), cember(.15), cember(-.3), clock((-.05, -.14, -.02), .12), kiymik((.56, 0, 0), (1, .1, 0), .1, 7), kiymik((-.54, 0, 0), (-1, 0, .1), .1, 7), etiket((.35, -.15, -.02), .2)); merkez("iri_2")
random.seed(922); a, b = bol(kiris(), (.0, 0, 0), (1, .25, -.2), HEART, .05); a = tek(a, kiymik((-.02, 0, 0), (1, 0, .1), .1, 6)); b = tek(b, cember(.2), kiymik((.03, 0, 0), (-1, 0, .1), .1, 6))
add("iri_2_kirik", yat(a, -.36, .14, (.2, 0, .35), .02), yat(b, .4, -.12, (-.3, 0, -.45), .02), clock((.02, -.42, .05), .12, (.15, .1, .5)), kul(0, 0, .65, .48, .045), moloz(5, 0, 0, .045, .6, ROCK, CHALK))
def kazan(): # 3: patlamış kazan sacı: perçinli, içe kıvrık
    bm = bmesh.new(); g = [[bm.verts.new((math.sin(u * 1.1) * .62, v * .8, .32 - math.cos(u * 1.1) * .62 + .05 * noise.noise(V((u * 2, v * 3, 1))))) for v in (-.5, -.2, .15, .5)] for u in (-.9, -.45, 0, .45, .9)]
    for a_, b_ in zip(g, g[1:]):
        for k in range(3): bm.faces.new((a_[k], b_[k], b_[k + 1], a_[k + 1]))
    r = bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=.05); bm.normal_update(); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); return [shell(bm, IRON, 30)] + [rivet((math.sin(u * 1.1) * .62, y, .32 - math.cos(u * 1.1) * .62 - .02), .03) for u in (-.7, 0, .7) for y in (-.32, .32)]
dus("iri_3", kazan(), pipe([(0, .1, -.3), (.05, .1, -.5), (.2, .1, -.6)], .07, None, (0,)), pebble((.1, 0, .0), .1, COAL)); merkez("iri_3")
add("iri_3_kirik", yat(tek(kazan()), -.1, .08, (.1, .15, .5), .04), yat(tek(pipe([(-.2, 0, 0), (.1, 0, 0), (.25, .1, .06)], .07, None, (0,))), .5, -.35, (0, .1, .7), .0), coals(6, .0, -.1, .03, .5), kul(0, 0, .78, .62, .055), moloz(8, 0, -.1, .05, .75, BRICK, FRESH))

# ================= Baca sütunu: takımın kendi modelinden kesilir; içi boş, isli; yatanın karnından mektup dökülür
S = K.al("sutun"); egri = V((.14, -.10, 1)); alt, ust = kopya(S), kopya(S); sil(S)
kes(alt, (0, 0, 1.3), egri, FRESH, .10, 4.0); kes(ust, (0, 0, 1.3), -egri, FRESH, .10, 4.0)
add("sutun_alt", alt, put(block((.4, .4, .03), DIP, 0, 0, 0), (0, 0, 1.33), (.1, -.14, 0)), sheet_((.05, .02, 1.37), (.2, .1, .5), 1.2, BURN), moloz(6, .5, -.45, .05, .3, BRICK, FRESH), kul(.1, -.6, .55, .35, .07))
dus("sutun_ust", put(ust, (0, 0, -1.3)))
def govde(l, w): o = brickbox(0, 0, 0, l, w, w, None, .02, 1); kes(o, (0, 0, .05), (.2, .15, -1), FRESH, .08); kes(o, (0, 0, l - .06), (-.2, .1, 1), FRESH, .08); return o
add("sutun_yatik", yatir(govde(1.0, .78), 1.35, 0, .12, .05, .1), yatir(govde(.7, .74), 2.2, .16, .5, -.25, .16), put(block((.1, .88, .88), BRASS, .002, 0, .015), (1.0, 0, .34), (.12, 0, .05)), put(block((.16, 1.06, 1.06), STONE, .02, 0, .03), (2.7, .05, .36), (.15, .2, -.1)),
    heap(1.8, -.55, .36, .2, .12, 8, PAPER, .4), pipe([(.9, -.62, .06), (1.5, -.7, .06), (1.8, -.8, .1)], .06, None, (0, 1)), clock((2.3, -.62, .06), .26, (.2, .1, .5)), kul(1.7, 0, 1.25, .75, .07), moloz(12, 1.8, 0, .06, 1.0, BRICK, FRESH))
# Şehrin sütunu: yivli mermer; dibinde yosun değil deniz hayvanı var, içinden kum akar
def yivli(z0, z1, r=.4, n=20):
    bm = bmesh.new(); rs = []
    for z in [z0 + (z1 - z0) * k / 3 for k in range(4)]: rs.append([bm.verts.new((math.cos(math.tau * k / n) * r * (1 - .03 * z) * (1 if k % 2 else .93), math.sin(math.tau * k / n) * r * (1 - .03 * z) * (1 if k % 2 else .93), z)) for k in range(n)])
    for a_, b_ in zip(rs, rs[1:]):
        for k in range(n): bm.faces.new((a_[k], a_[(k + 1) % n], b_[(k + 1) % n], b_[k]))
    bm.faces.new(rs[-1]); bm.faces.new(rs[0][::-1]); return shell(bm, MARBLE, 24)
midye = lambda x, y, z, s=1.0: [put(lathe([(.05, 0), (.035, .04), (.018, .045), (.012, .02)], ENAMEL, 6, .004), (x + R(-.05, .05), y + R(-.05, .05), z + R(-.05, .05)), (R(-.4, .4), R(-.4, .4), 0), s * R(.7, 1.2)) for _ in range(3)]
taban = lambda: [put(block((1.24, 1.24, .2), MARBLE, .02, 1, .03), (0, 0, .08)), lathe([(.56, .18), (.58, .26), (.5, .33), (.44, .38)], MARBLE, 16, .004)]
m1 = yivli(.3, 1.6); kes(m1, (0, 0, 1.3), egri, MFRESH, .10, 4.0)
add("mermer_alt", taban(), m1, midye(.42, -.4, .24), midye(-.46, -.42, .22, 1.2), moloz(6, .5, -.5, .06, .3, MARBLE, MFRESH), kul(.1, -.62, .5, .3, .06))
m2 = yivli(1.0, 2.62); kes(m2, (0, 0, 1.3), -egri, MFRESH, .10, 4.0)
dus("mermer_ust", koy([m2, lathe([(.4, 2.55), (.46, 2.62), (.5, 2.7), (.42, 2.74)], MARBLE, 14, .004), put(block((1.1, 1.1, .16), MARBLE, .02, 0, .03), (0, 0, 2.8))], (0, 0, -1.3)))
def tamb(l, r): o = yivli(0, l, r, 16); kes(o, (0, 0, .05), (.2, .15, -1), MFRESH, .07); kes(o, (0, 0, l - .06), (-.2, .1, 1), MFRESH, .07); return o
add("mermer_yatik", yatir(tamb(.95, .4), 1.3, 0, .12, .05, .1), yatir(tamb(.75, .39), 2.15, .16, .5, -.25, .12), put(block((.17, 1.08, 1.08), MARBLE, .02, 0, .03), (2.72, .05, .4), (.15, .2, -.1)), midye(1.4, -.3, .3), midye(2.0, -.2, .4), kul(1.7, 0, 1.2, .75, .07), moloz(12, 1.8, 0, .06, 1.0, MARBLE, MFRESH))

# ================= Küçük köşe: ortadan çatlamış gişe camı ve levhası; numara fişleri saçılmış
lev = carve(put(block((.44, .04, .3), BRASS, .004, 0, .006), (0, 0, 0)), IADE, (0, -.021, 0), (.4, 0, 0), (0, 0, .28), (0, -1, 0)); l1, l2 = bol(lev, (.03, 0, 0), (1, 0, .35), SHINE, .02)
bs = put(block((.7, .46, .14), ROCK, .025, 1, .03), (0, .05, .05)); kes(bs, (.24, -.05, .08), (1, -.5, .5), CHALK, .04)
add("mezar_kirik", bs, yat(l1, -.18, .1, (-1.35, 0, .3), -.12), yat(l2, .42, -.34, (-1.5, 0, -.6), 0), [sheet_((R(-.5, .5), R(-.6, -.3), .015), (0, 0, R(0, 6)), .55) for _ in range(7)], letter((.2, -.55, .015), (0, 0, .5)), gear(.12, 7, .04, BRASS, .5, 0, .4, .2, (-.42, -.3, .01)), kul(0, -.2, .66, .5, .045), moloz(6, 0, -.1, .045, .6, ROCK, CHALK))

# ================= Fener: demir direk bükülmüş, kaidesinde kalan gaz hattı hâlâ üfler
F = K.al("fener"); dip = kopya(F); kes(dip, (0, 0, .42), (.2, -.35, 1), SHINE, .03); sil(F); D = V((.42, -.9, 0)).normalized()
P = lambda t, s=0.0, z=.08: V((D.x * t - D.y * s, D.y * t + D.x * s, z))
cam = [put(levha([(-s, -s * .5), (s * .9, -s * .7), (s * .2, s)], ENAMEL, ENAMEL, 0, .012), P(t, u, .015), (R(-.25, .25), R(-.25, .25), R(0, 6))) for t, u, s in ((2.0, -.75, .07), (2.35, -.8, .08), (2.45, -.55, .06), (1.9, -.45, .05), (2.6, -.7, .06))]
q = P(2.2, -.6, 0); lamba = [lathe([(.05, -.24), (.15, -.2), (.16, -.16), (.13, -.14)], BRASS, 8, 0), lathe([(.17, .2), (.18, .22), (.1, .33), (.04, .42)], COPPER, 8, 0)] + [tube([(V((math.cos(a_) * .13, math.sin(a_) * .13, -.15)), .012), (V((math.cos(a_) * .165, math.sin(a_) * .165, .21)), .012)], IRON, 3) for a_ in (0, 1.57, 3.14, 4.71)]
add("fener_kirik", dip, tube([(P(.35, 0, .3), .05), (P(1.0, .05, .12), .05), (P(1.7, 0, .06), .046), (P(2.4, -.05, .05), .042)], IRON, 7), tube([(P(2.3, 0, .06), .03), (P(2.35, -.3, .08), .028), (P(2.25, -.5, .1), .024)], BRASS, 6), koy(lamba, P(2.2, -.6, .14), (1.45, .1, -.5)), clock(tuple(P(.95, .25, .04)), .1, (.1, .2, .8)), cam,
    boya_ver(toz(q.x, q.y, .42, .34, .008, OIL, 11, (1.0, .6)), f=lambda c: (.85 if (c - q).length < .33 else .4, 0, 0)), kul(-.1, .1, .45, .4, .05), coals(3, .2, -.2, .02, .3))

# ================= Yerdeki izler: ocakta ve kulede yarıktan alttaki ateşin ışığı vurur
catlaklar(add, CR, ROCK, CHALK, DUST, .9)
random.seed(925)
add("toz_yigini_0", toz(0, 0, .5, .42, .11, DUST, 19, (1.0, .72, .38)), moloz(5, 0, 0, .045, .42, BRICK, FRESH, .03), moloz(4, 0, 0, .045, .42, ROCK, CHALK, .03), sheet_((.15, -.12, .11), (.3, .1, .5), .8, BURN))
add("toz_yigini_1", toz(-.08, .04, .42, .5, .12, DUST, 19, (1.0, .72, .38)), toz(.3, -.18, .26, .2, .07, DUST, 11, (1.0, .5)), moloz(8, .05, -.05, .04, .48, ROCK, CHALK, .02), gear(.09, 6, .03, BRASS, .5, 0, .4, .22, (.1, -.2, .1), (.3, .2, 0)))

# ================= Temanın kendi ufakları: şehrin mermeri, kadranın camı, kırılan çark, patlayan boru, düşen ibre
dus("mermer_parca_0", kir(yivli(0, .4, .3, 12), ((.02, 0, .2), (-1, .2, .1)), ((.0, .02, .2), (0, -1, .1)), ((0, 0, .26), (.1, .2, 1)), ((0, 0, .08), (0, .2, -1)), mat=MFRESH)); put(merkez("mermer_parca_0"), scale=.8)
dus("mermer_parca_1", kir(put(block((.5, .4, .2), MARBLE, .01, 0, .02), (0, 0, 0)), ((.1, 0, 0), (1, .4, .2)), ((-.12, 0, 0), (-1, .3, .1)), ((0, .1, 0), (.2, 1, 0)), mat=MFRESH), midye(0, 0, .08, .8)); put(merkez("mermer_parca_1"), scale=.75)
for n_, poly in enumerate(([(-.14, -.06), (.12, -.09), (.05, .13)], [(-.08, -.1), (.1, -.05), (.08, .07), (-.12, .1)])): dus(f"cam_parca_{n_}", put(levha(poly, GLASS, GLASS, 1, .02), scale=(1, 1, 1))); merkez(f"cam_parca_{n_}")
add("disli_parca_0", yat(dilim(.72, 14, 0, 6, .12, BRASS, .7), -.1, 0, (.12, .1, .3), .02), yat(dilim(.72, 14, 0, 3, .12, BRASS, .7), .45, -.4, (-.15, .1, 2.2), .02), kul(0, 0, .6, .45, .04), moloz(5, 0, 0, .045, .6, ROCK, CHALK))
add("disli_parca_1", gear(.3, 9, .07, IRON, .6, 4, .3, .2, (0, 0, .02), (.15, .1, 0)), yat(dilim(.4, 10, 0, 4, .07, COPPER, .6), .3, -.28, (.1, 0, 1.2), .01), rivet((-.3, -.3, .02), .035), rivet((-.2, .34, .02), .03))
add("boru_kirik", put(block((.6, .6, .12), IRON, .005, 0, .02), (0, 0, .05)), tube([(V((0, 0, .1)), .15), (V((0, 0, .4)), .15), (V((.02, -.02, .62)), .17), (V((.05, -.04, .78)), .24)], COPPER, 10), lathe([(.13, .6), (.12, .58)], VOID, 9, 0), put(lathe([(.225, -.03), (.23, 0), (.225, .03)], BRASS, 10, 0), (0, 0, .3)), yat(tek(pipe([(-.55, 0, 0), (0, 0, 0), (.45, .08, 0)], .15, COPPER, (1,), 9)), .85, -.35, (.3, 0, -.5), .02), wheel((.2, -.55, .05), .16, (.1, .1, 0)), kul(.3, -.2, .6, .4, .04))
add("ibre_kirik", yat(kir(put(block((1.1, .16, .05), BRASS, .002, 0, .01), (0, 0, 0)), ((.5, 0, 0), (1, .5, 0)), mat=SHINE), -.3, 0, (.05, .03, .2), 0), yat(tek(put(lathe([(.2, 0), (.2, .05), (.12, .07)], GOLD, 12, 0), (0, 0, 0))), -.95, -.16, (.1, 0, 0), 0), yat(kir(put(block((.7, .13, .05), BRASS, .002, 0, .01), (0, 0, 0)), ((-.3, 0, 0), (-1, .5, 0)), mat=SHINE), .55, -.3, (-.05, .1, -.6), 0), moloz(5, 0, 0, .05, .6, ROCK, CHALK))

sil(*[o for o in bpy.context.scene.objects if o not in parts.values()])
kirik.pisir(parts, UC, "kirik_saat", 1024, 4 if FAST else 10, {"kagit": 1.6, "kagit_yanik": 1.5, "pirinc": 1.1, "kul_toz": .6, "kul": .7, "demir": .9, "pas": .9, "dip": .4, "karanlik": .3})
export(list(parts.values()), "assets/models/MDL_092.glb", 16000)
