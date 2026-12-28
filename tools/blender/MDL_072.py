"""MDL_072 Orman tuzakları, ışıklı mektup mantarı ve kovuğun geçişi. Tek atlas: tuzak_orman.
puf: teslim edilmeyen mektupları yutup şişmiş patlak mantar (dikiş yeri ulağın yama ipliğidir; basınca söker). puf_dip: çevresindeki kusulmuş zarflar.
kok: adres arayan kök, ayağa değeni adres sanır; z=0 tam çıkmış. kok_dip: tuttuğu son ulağın çizmesi ve üstünde yön levhası kalan deliği.
isik_mantar: gömülü mektubun içinden biten mantar; şapkasında mührün izi. mektup_kesesi: söndükten sonra kalan boş zarf.
kok_merdiven: kovuğa inen kök basamaklar, inenlerin bıraktığı kör fener. kovuk_agzi: dev gövdedeki yarık."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from parca import *
from orman import kap, sapka, MAVI, KEHRIBAR

FAST = "--hizli" in sys.argv
reset(72)
SOIL = paint("toprak", "07070c", "1e1a22", "4a3c3a", scale=2.2, bump=.9, edge=.45, stain="101c1c", moss=.35, moss_color="2c5a48")
PIT = paint("cukur", "020204", "06070c", "10131c", edge=.03)
ROOT_ = paint("kok", "120c12", "43303a", "9a7a68", scale=2.4, stroke=(4, 4, .5), bump=.9, edge=.8, moss=.25, moss_color="2f6a5c")
TIP = paint("kok_ucu", "2a141c", "8a4a4c", "e8a890", scale=3, edge=.8)
SKIN = paint("puf", "2c1424", "8a4a5c", "f0c8a8", scale=3.4, crack=.6, bump=.7, edge=.75, stain="5a2840")
SWEL = paint("puf_acik", "5a2c14", "d08a34", "ffe08a", scale=2.4, bump=.5, edge=.7)
CAP = sapka(paint("sapka", "0a1230", "24407c", "4c86b8", scale=2.6, bump=.5, edge=.7), glow=MAVI, benek=.8, benek_renk="a8e8ff", kenar=.95, damar=.5)
GILL = paint("solungac", "0a3450", "2aa8e0", "a8f4ff", scale=5, edge=.4)
STEM = paint("sap", "2c3040", "7c8ca0", "dce8ee", scale=3, stroke=(3, 3, .5), edge=.6, bump=.5)
PAPER = paint("kagit", "7a6444", "cfb588", "fff2d2", scale=3, stain="4a3420", edge=.5)
WET = paint("islak", "2a2628", "6c6050", "b8a684", scale=3, stain="1c2430", edge=.4)
INK = paint("murekkep", "05060c", "141826", "2c3450", scale=3, edge=.2)
WAX = paint("muhur", "3a060a", "9a1e20", "e85a44", scale=3, edge=.8)
WOOD = paint("tahta", "17100e", "4a3428", "8a6a4e", scale=1.6, stroke=(3, .6, 1), bump=.7, edge=.8, moss=.3)
CHALK = paint("tebesir", "a8b4b8", "e4ece8", "ffffff", scale=6, edge=.1)
HIDE = paint("deri", "0e0a0c", "3c2a24", "7c5c48", scale=2.6, bump=.5, edge=.8, stain="1c2c28")
BRASS = paint("pirinc", "3a2412", "a87a30", "ffd87c", scale=2.4, stain="2e7a68", edge=1)
YARN = paint("iplik", "5a1410", "b8342a", "ff8a68", scale=4, edge=.6)
BARK = paint("kabuk", "0c0a10", "332a34", "6e5c5c", scale=1.4, stroke=(1, 1, .3), bump=1.1, edge=.7, moss=.3, moss_color="2a5c4e")
parts = {}
def add(name, *o): parts[name] = join(list(o), name)
def letter(x, y, z=.012, yaw=None, s=1.0, mat=None, lean=(0, 0)):
    yaw = R(0, 6) if yaw is None else yaw; m = mat or (PAPER if R(0, 1) < .6 else WET)
    return [put(plate([(-.1 * s, -.065 * s), (.1 * s, -.065 * s), (.1 * s, .065 * s), (-.1 * s, .065 * s)], .008, m), (x, y, z), (*lean, yaw)), put(strip([(-.09 * s, .055 * s, .011), (0, -.005 * s, .012), (.09 * s, .055 * s, .011)], .008, INK), (x, y, z), (*lean, yaw))]
def root(points, r, mat=ROOT_, sides=5, tip=.25):
    n = len(points); return tube([(V(*p), r * (1 - (1 - tip) * k / (n - 1))) for k, p in enumerate(points)], mat, sides, .006)

# --- Patlak mantar: karonun ortasında; gövdesi dikişle tutulur, tepesindeki ağız pul ağzı gibidir.
o = [put(blob(.62, SOIL, 13, .25, .03, 1.05), (0, 0, 0)), put(blob(.4, WET, 11, .35, .036, 1), (.05, -.05, 0))]
for k in range(9):
    a = k * .7 + R(-.15, .15); r = R(.5, .8); o += letter(math.cos(a) * r, math.sin(a) * r, .03 if r < .6 else .014, s=R(.8, 1.1), mat=INK if k == 4 else None)
for k in range(7): # Tuttuğu yer: köke dönmüş zarf kenarları.
    a = k * .9; o.append(root([(math.cos(a) * .2, math.sin(a) * .2, .12), (math.cos(a) * .42, math.sin(a) * .42, .07), (math.cos(a + .2) * .66, math.sin(a + .2) * .66, .03), (math.cos(a + .1) * .84, math.sin(a + .1) * .84, -.02)], .05))
o += [put(orb(R(.03, .06), SWEL, 1, .01, scale=(1.3, 1, .5)), (R(-.7, .7), R(-.7, .7), .02)) for _ in range(9)] # Dökülen kehribar toz: tehlikenin rengi.
add("puf_dip", *o)
b = lathe([(.16, .0), (.3, .06), (.44, .2), (.5, .38), (.45, .56), (.3, .7), (.14, .77)], SKIN, 13, .03, 2.4)
o = [b, put(lathe([(.15, .74), (.19, .8), (.17, .86), (.1, .84), (.06, .76)], SWEL, 9, .012), (0, 0, 0))]
for k in range(5): # Kaburgalar arasından içindeki toz görünür.
    a = -math.pi / 2 + (k - 2) * .62; q = lambda z, r: V(math.cos(a) * r, math.sin(a) * r, z)
    o.append(tube([(q(.12, .37), .012), (q(.28, .5), .03), (q(.42, .515), .034), (q(.56, .465), .024), (q(.68, .34), .008)], SWEL, 4))
for k in range(6): # Yama ipliği: gövdeyi boydan boya diker.
    t = k / 5; a = -2.1 + t * 1.1; z = .3 + t * .34; r = .515 - abs(z - .38) * .28; p = V(math.cos(a) * r, math.sin(a) * r, z); d = V(-math.sin(a), math.cos(a), 0)
    o.append(tube([(p - d * .055 - V(0, 0, .03), .009), (p + V(math.cos(a), math.sin(a), 0) * .014, .012), (p + d * .055 + V(0, 0, .03), .009)], YARN, 3))
o += [put(lathe([(.07, 0), (.08, .02), (.05, .035)], WAX, 9, .004), (.2, -.43, .52), (1.05, 0, .45)), *letter(-.16, -.2, .72, .6, .9, PAPER, (.5, -.5))] # Mührü açılmamış son mektup ağzına sıkışmış.
o += [put(orb(R(.035, .06), SWEL, 1, .006), (math.cos(a) * .4, math.sin(a) * .4, R(.5, .62))) for a in (.4, 1.3, 2.3, 3.0, 5.6)]
add("puf", *o)

# --- Kapan kök: deliğin ağzı; içinden kök fışkırır. Çizme bağcığı köke dolanmış.
ring_ = [(math.cos(a) * r, math.sin(a) * r) for a, r in [(math.tau * k / 11, R(.36, .5)) for k in range(11)]]
o = [put(plate(ring_, .014, PIT), (0, 0, .024)), put(blob(.86, SOIL, 14, .18, .02, 1), (0, 0, 0))]
for x, y in ring_:
    o += [put(orb(R(.08, .15), SOIL, 1, .03, scale=(1.4, 1.2, .6)), (x * 1.18, y * 1.18, .04), (0, 0, R(0, 3))) for _ in range(1)]
for k in range(6):
    a = k * 1.05 + .3; o.append(root([(math.cos(a) * .3, math.sin(a) * .3, .02), (math.cos(a) * .5, math.sin(a) * .5, .12), (math.cos(a + .25) * .74, math.sin(a + .25) * .74, .05), (math.cos(a + .1) * .97, math.sin(a + .1) * .97, -.03)], .065))
o += turn([put(lathe([(.1, .0), (.09, .16), (.1, .3), (.12, .33)], HIDE, 8, .01), (0, 0, .06)), put(orb(.1, HIDE, 1, .01, scale=(.95, 1.9, .65)), (0, -.13, .06)), put(solid((.17, .36, .035), INK, .004), (0, -.1, .015)), put(solid((.03, .012, .03), BRASS, .002), (0, -.105, .24))], (-.62, -.42, .04), (.35, .5, .9)) # Ulağın çizmesi
o += [put(solid((.05, .05, .5), WOOD, .008), (.68, .44, .22), (.25, .35, 0)), put(plate([(-.26, -.08), (.16, -.08), (.27, 0), (.16, .08), (-.26, .08)], .03, WOOD, .006, under=True), (.6, .32, .46), (1.25, .3, .5)), put(strip([(-.18, 0, .032), (.12, 0, .032)], .02, CHALK), (.6, .32, .46), (1.25, .3, .5))] # Yön levhası: adresi kazınmış
add("kok_dip", *o)
o = []
for k in range(7): # Parmak gibi içe kapanan kökler
    a = k * math.tau / 7 + R(-.15, .15); h = R(.62, .98); r = R(.3, .42); q = lambda rr, z, t=0.0: (math.cos(a + t) * rr, math.sin(a + t) * rr, z)
    o.append(root([q(r * .8, -.25), q(r * 1.25, h * .3, .1), q(r * 1.3, h * .68, .25), q(r * .8, h * .96, .4), q(r * .22, h * .9, .55)], .085 if k % 2 else .065, ROOT_, 6, .3))
    e = V(*q(r * .22, h * .9, .55)); o.append(tube([(e, .03), (e + V(-math.cos(a) * .1, -math.sin(a) * .1, -.08), .004)], TIP, 4))
    if k % 2: s = V(*q(r * 1.28, h * .5, .18)); o.append(tube([(s, .025), (s + V(math.cos(a + .8) * .13, math.sin(a + .8) * .13, .12), .004)], TIP, 3))
o += [root([(.36 * math.cos(t), .36 * math.sin(t), .3 + t * .03) for t in [n * .75 for n in range(10)]], .034, ROOT_, 4, .6)] + letter(.3, -.28, .55, .4, .9, WET, (1.1, .2)) # Ortasından dolanan sarmaşık kök, saplanmış zarf
add("kok", *o)

# --- Işıklı mantar: gömülü zarfın ağzından biter. Şapkasının ortasında açılmamış mühür.
o = [put(blob(.3, SOIL, 10, .3, .05, 1.1), (0, 0, 0))] + turn([plate([(-.24, -.16), (.24, -.16), (.24, .16), (-.24, .16)], .02, PAPER), put(plate([(-.24, .16), (.24, .16), (.05, .36), (-.05, .36)], .012, PAPER, under=True), (0, .02, .0), (-.55, 0, 0)), strip([(-.17, -.08, .024), (.04, -.08, .024)], .016, INK), strip([(-.17, -.03, .024), (.1, -.03, .024)], .016, INK)], (0, -.05, .05), (.32, .06, .25))
def shroom(x, y, h, r, lean, seal=False):
    top = V(x + lean[0], y + lean[1], h); m = [tube([(V(x, y, .03), r * .28), (V(x + lean[0] * .3, y + lean[1] * .3, h * .5), r * .17), (top, r * .2)], STEM, 6, .006), put(kap(r, r * .62, CAP, 11, .05, sark=r * .22, halka=(.95, .7, .4)), top - V(0, 0, r * .05), (-lean[1] * .7, lean[0] * .7, 0)), put(lathe([(r * .86, 0), (r * .3, r * .1)], GILL, 11, 0), top - V(0, 0, r * .2), (-lean[1] * .7, lean[0] * .7, 0))]
    if seal: m.append(put(lathe([(r * .3, 0), (r * .33, r * .06), (r * .2, r * .1)], WAX, 9, .004), top + V(lean[0] * .1, lean[1] * .1 - .02, r * .5), (.12, 0, 0)))
    return m
o += shroom(0, .0, .46, .25, (.05, -.05), True) + shroom(.2, .1, .27, .13, (.08, .03)) + shroom(-.2, .04, .22, .11, (-.07, -.04)) + shroom(-.07, -.2, .13, .07, (-.02, -.05))
add("isik_mantar", *o)

# --- Kovuğa inen kök basamaklar: 2x2 m, arkaya doğru iner. En alttan mavi ışık vurur.
o = [put(blob(1.12, SOIL, 15, .08, .02, 1), (0, 0, -.005))]
hole = [(-.62, -.62), (.62, -.6), (.7, .1), (.56, .74), (-.52, .76), (-.72, .1)]
o.append(put(plate(hole, .01, PIT), (0, 0, .02)))
for n in range(5): # Basamaklar: yan yana iki kökten; her biri biraz daha karanlık.
    y = -.52 + n * .25; w = .6 - n * .05
    o.append(tube([(V(-w, y + R(-.03, .03), .16 - n * .028), .075), (V(-w * .3, y - .02, .19 - n * .032), .09), (V(w * .3, y + .02, .185 - n * .032), .085), (V(w, y + R(-.03, .03), .15 - n * .028), .07)], ROOT_ if n < 3 else BARK, 6, .01))
for s in (-1, 1): # Yanlardan sarılan, tepede birleşen iki dev kök: girişin kemeri.
    o.append(root([(s * .95, -.75, -.05), (s * .92, -.3, .4), (s * .86, .35, .95), (s * .5, .78, 1.42), (s * -.12, .85, 1.55)], .19, BARK, 7, .4)); o.append(root([(s * 1.05, .5, -.05), (s * .9, .72, .5), (s * .55, .92, 1.0), (s * .1, .95, 1.25)], .15, BARK, 6, .4))
o += [put(plate([(-.55, 0), (.55, 0), (.6, .7), (.35, 1.25), (-.35, 1.25), (-.6, .7)], .03, PIT), (0, .93, .02), (math.pi / 2, 0, 0))]
for x, y, h, r in ((-.42, .8, .3, .14), (.4, .84, .42, .16), (.22, .78, .16, .09), (-.62, .5, .2, .09)): o += shroom(x, y, h, r, (0, -.05)) # Dipten gelen ışık: aşağıda okunmayan çok mektup var.
o += turn([put(lathe([(.09, 0), (.1, .03), (.075, .05), (.075, .2), (.1, .22), (.04, .3)], BRASS, 7, .004), (0, 0, 0)), put(ring(.06, .008, BRASS, 7, 3), (0, 0, .33), (math.pi / 2, 0, 0))], (.8, -.72, .05), (.1, .2, .4)) # Önceki ulağın sönmüş feneri
o += [put(solid((.62, .05, .2), WOOD, .008, .01), (0, .72, 1.28), (-.2, .08, 0)), put(strip([(-.2, 0, 0), (-.05, 0, 0)], .03, CHALK), (0, .685, 1.29), (math.pi / 2 - .2, 0, 0)), put(strip([(.0, .05, 0), (.08, -.05, 0), (.16, .05, 0)], .025, CHALK), (0, .685, 1.29), (math.pi / 2 - .2, 0, 0))] # Tebeşir: aşağı
for k in range(4): o += letter(R(-.8, .8), R(-.95, -.7), .015)
add("kok_merdiven", *o)

# --- Kovuğun ağzı: dev gövdedeki yarık; bölgenin arka kenarında durur.
o = []
for k in range(9):
    a = math.pi * (k + .5) / 9; x = math.cos(a) * 1.5; o.append(put(block((.62, .5, R(2.2, 3.0) * (.75 + .35 * math.sin(a))), BARK, .07, 1, .06, 1.6, .25), (x, .25 + abs(x) * .12, 1.0 + math.sin(a) * .35), (R(-.06, .06), -x * .12, R(-.3, .3))))
o += [put(plate([(-.75, 0), (.75, 0), (.8, 1.2), (.45, 2.0), (-.3, 2.1), (-.8, 1.3)], .05, PIT), (0, -.03, -.02), (math.pi / 2, 0, 0))]
for s in (-1, 1): o += [root([(s * .85, -.05, -.05), (s * .8, -.16, .8), (s * .62, -.14, 1.7), (s * .1, -.12, 2.25)], .16, BARK, 6, .5), root([(s * 1.2, -.1, 0), (s * 1.5, -.4, .1), (s * 1.9, -.62, -.05)], .2, BARK, 6, .3)]
for k in range(5): o.append(tube([(V(-.5 + k * .25, -.12, 2.05), .012), (V(-.5 + k * .25, -.13, 2.05 - R(.3, .7)), .004)], GILL, 3))
for x, y, h, r in ((-.62, -.2, .34, .16), (.66, -.22, .24, .12), (.5, -.3, .14, .08)): o += shroom(x, y, h, r, (0, -.04))
add("kovuk_agzi", *o)
bake(list(parts.values()), "tuzak_orman", 512 if FAST else 1024, 4 if FAST else 20)
for o in parts.values():
    for a in ("yer", "kayma", "nur"):
        if a in o.data.attributes: o.data.attributes.remove(o.data.attributes[a])
    print(o.name, sum(len(p.vertices) - 2 for p in o.data.polygons))
export(list(parts.values()), "assets/models/MDL_072.glb", 9000)
