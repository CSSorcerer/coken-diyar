"""MDL_117 Buzdolabı Şövalyesi'nin yetenek eşyaları (atlas: kiler). Ön yüz -Y; hepsi tek çizimlik küçük parçalar (skills/view_larder.gd).
buz_kupu (SKL_143) · konserve (161, etiketi yarı soyuk) · kavanoz (164) · sofra (166: kareli örtü, sıcak tabak, iki bardak, mum) · tabak (160, 167: kapağı ayrı) · kapak_t (tabağın kapağı)
kupa (163, kenarı kırık mavi süt kupası) · sarkit (144, 147: yerden biten buz) · kapi (150, 154, 156: savrulan soğuk kapının hayali) · kiymik (146: kırılan buz)."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from parca import *

FAST = "--hizli" in sys.argv
reset(117)
ICE = paint("buz", "3a6e9c", "9ccff0", "f6fdff", scale=3, crack=.5, edge=1.0, bump=.4)
TIN = paint("teneke", "39404e", "8e98a8", "eef2f6", scale=4, stroke=(1, 1, 3), stain="6a3a20", edge=1.0)
LABEL = paint("etiket", "7a1f18", "b8432c", "f2d8a0", scale=4, edge=.5)
GLASS = paint("cam", "16302a", "3f7a5c", "b8f0c0", scale=3, edge=1.0)
JAM = paint("recel", "2a0c30", "6a2a70", "c070b0", scale=4, edge=.7)
CLOTH = paint("ortu", "9a8a72", "e0d4ba", "fffaf0", scale=3, stroke=(3, 3, 1), edge=.5)
CHECK = paint("kare", "5e1210", "b02a20", "e8604a", scale=3, edge=.4)
CHINA = paint("porselen", "6a7488", "c4ccd8", "ffffff", scale=3, crack=.3, edge=.9)
BLUE = paint("mavi", "1c3060", "3f68b0", "a8c8f4", scale=4, crack=.4, edge=1.0)
FOOD = paint("yemek", "4a220c", "b06a24", "ffd080", scale=6, edge=.8, bump=.7)
GREEN = paint("yesil", "1c3a1c", "4a8038", "a8d870", scale=6, edge=.7)
BRASS = paint("pirinc", "33200e", "8a6428", "e8b858", scale=3, edge=1.0)
ENAMEL = paint("emaye", "666460", "b2b0a4", "e8e8de", scale=2, crack=.4, edge=.9, moss=.3, moss_color="cfe4f4")
IRON = paint("demir", "0c0e18", "2c3142", "76809a", scale=3, edge=.95)
WAX = paint("mum", "a08a60", "e8dcb0", "fffbe8", scale=4, edge=.6)
FLAME, STEAM, COLD = light("alev", "ffc85a"), light("sicak", "ffdf9a"), light("soguk", "bfe8ff")
P, L = {}, {}

P["buz_kupu"] = join([block((.24, .24, .24), ICE, .008, 0, .03)], "buz_kupu")
P["kiymik"] = join([put(lathe([(.09, 0), (.05, .16), (.004, .3)], ICE, 4, .015), (0, 0, -.1), (.2, .1, 0))], "kiymik")
def spike(x, y, h, r, tilt): return put(lathe([(r, 0), (r * .8, h * .3), (r * .42, h * .72), (.004, h)], ICE, 5, .014, 5), (x, y, 0), tilt)
P["sarkit"] = join([spike(0, 0, .62, .1, (.1, .05, 0)), spike(.13, .05, .38, .07, (-.1, .3, 0)), spike(-.11, .06, .3, .06, (-.15, -.35, 0)), spike(.02, -.12, .26, .06, (.4, 0, 0))], "sarkit")
P["konserve"] = join([lathe([(.1, 0), (.108, .012), (.1, .024), (.1, .23), (.108, .242), (.1, .254)], TIN, 10, .001), put(lathe([(.103, 0), (.104, .13)], LABEL, 10, .001), (0, 0, .06)), put(lathe([(.09, 0), (.08, .008)], TIN, 9, 0), (0, 0, .252)), put(ring(.03, .006, TIN, 6, 3), (.03, 0, .268)), put(orb(.03, TIN, 1, .01, scale=(.4, 1, 1)), (.1, 0, .2))], "konserve")
P["kavanoz"] = join([lathe([(.1, 0), (.125, .03), (.125, .2), (.095, .245), (.085, .26)], GLASS, 10, .002), put(lathe([(.128, 0), (.129, .1)], JAM, 10, .003), (0, 0, .035)), put(lathe([(.1, 0), (.1, .035), (.09, .045)], CHECK, 10, .004), (0, 0, .255)), put(ring(.098, .009, BRASS, 8, 3), (0, 0, .262)), put(solid((.13, .01, .075), WAX, 0), (0, -.128, .13))], "kavanoz")
P["tabak"] = join([lathe([(.09, 0), (.17, .012), (.24, .035), (.235, .042), (.16, .024)], CHINA, 12, .001), put(orb(.1, FOOD, 1, .02, scale=(1.1, .8, .55)), (-.03, .02, .06)), put(orb(.055, FOOD, 1, .01), (.08, .05, .06)), put(orb(.05, GREEN, 1, .02, scale=(1.4, 1, .7)), (.05, -.07, .05)), put(orb(.035, GREEN, 1, .01), (.1, -.03, .05))], "tabak")
P["kapak_t"] = join([lathe([(.2, 0), (.205, .015), (.19, .09), (.13, .16), (.05, .19)], BRASS, 12, .001), put(lathe([(.018, 0), (.014, .03), (.032, .05), (.02, .075)], BRASS, 7, 0), (0, 0, .188))], "kapak_t")
P["kupa"] = join([lathe([(.1, 0), (.115, .02), (.12, .23), (.128, .24), (.11, .235)], BLUE, 11, .001, jag=.02), put(lathe([(.105, 0), (.1, .006)], CHINA, 10, 0), (0, 0, .205)), put(ring(.065, .016, BLUE, 8, 4), (.17, 0, .12), (math.pi / 2, 0, 0))], "kupa")
# Sofra: yere serilen kareli örtü; ev sahibi yok ama iki kişilik.
o = []
for i in range(6):
    for j in range(5):
        w = .3; x, y = (i - 2.5) * w, (j - 2) * w; edge = i in (0, 5) or j in (0, 4)
        o.append(put(plate([(-w / 2, -w / 2), (w / 2, -w / 2), (w / 2, w / 2), (-w / 2, w / 2)], .02 if not edge else .012, CHECK if (i + j) % 2 else CLOTH, 0), (x, y, 0 if not edge else -.004)))
def at(n, x, y, k=1.0, turn_=0): q = P[n].copy(); q.data = P[n].data.copy(); bpy.context.scene.collection.objects.link(q); return put(q, (x, y, .02), (0, 0, turn_), k)
o += [at("tabak", -.42, -.1, 1.15), at("tabak", .42, -.1, 1.15, 1.2), at("kapak_t", .42, -.1, 1.1), at("kupa", -.16, .24, .8, 1), at("kupa", .2, .26, .8, 2.4)]
o += [put(lathe([(.09, 0), (.1, .015), (.03, .03), (.03, .06)], BRASS, 8, 0), (0, -.02, .02)), put(lathe([(.032, 0), (.028, .2)], WAX, 7, .003), (0, -.02, .07))]
P["sofra"] = join(o, "sofra")
L["sofra"] = join([put(lathe([(.012, 0), (.03, .04), (.004, .13)], FLAME, 6, 0), (0, -.02, .28))], "sofra_i")
# Kapı: gövdedekinin eşi, daha iri; soğuktan yarı saydam çizilir.
o = [put(block((.9, .12, 1.15), ENAMEL, .004, 0, .05), (.45, 0, .62)), put(plate([(-.28, -.4), (.28, -.4), (.28, .4), (-.28, .4)], .03, ENAMEL, .012), (.45, -.055, .62), (math.pi / 2, 0, 0)), put(ring(.17, .016, IRON, 10, 3), (.45, -.09, .72), (math.pi / 2, 0, 0)), tube([(V(.8, -.09, .5), .02), (V(.8, -.12, .62), .03), (V(.8, -.09, .76), .02)], TIN, 5)]
for z in (.3, .95): o += [tube([(V(-.01, 0, z - .07), .04), (V(-.01, 0, z + .07), .04)], IRON, 6), put(solid((.34, .02, .05), IRON, 0), (.17, -.068, z))]
P["kapi"] = join(o, "kapi")
BIG = {"buz_kupu": 1.6, "konserve": 1.8, "kavanoz": 1.6, "kupa": 1.5, "tabak": 1.5, "kapak_t": 1.3, "kiymik": 1.4, "sofra": .8, "kapi": .8}
for n, k in BIG.items(): shrink(P[n], k)
bake(list(P.values()), "kiler", 256 if FAST else 512, 6 if FAST else 32)
for n, k in BIG.items(): shrink(P[n], 1 / k)
for n, x in L.items(): P[n] = join([P[n], x], n)
for n, x in P.items(): print(n, sum(len(p.vertices) - 2 for p in x.data.polygons), end=" ")
export(list(P.values()), "assets/models/MDL_117.glb", 3000)
