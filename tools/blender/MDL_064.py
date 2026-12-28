"""MDL_064 Kurye'nin yetenek eşyaları. Tek atlas: yetenek. Hepsi oyunda MultiMesh ile çizilir.
koli · kirilgan (patlayan koli) · iade (damgalı, savrulan koli) · kus + kanat (posta güvercini; kanat +X yönünde, dibi 0) · nobet (nöbetçi fener) · tabela (yol kapalı) · yon (sapma levhası)."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from parca import *

FAST = "--hizli" in sys.argv
reset(64)
CARD = paint("karton", "4e3420", "a07444", "e6bf86", scale=2.4, stroke=(.6, 3, 3), stain="5a2418", edge=.9)
ROPE = paint("ip", "3a2c1e", "8c7048", "d2b684", scale=5, edge=.6, bump=.6)
PAPER = paint("kagit", "8a7048", "dcc79a", "fff6da", scale=3, edge=.5)
RED = paint("kirmizi", "3a0a0c", "a02420", "f0705a", scale=3, crack=.3, edge=.7)
INK = paint("murekkep", "05060c", "14141f", "2c2c3c", scale=3, edge=.2)
SEAL = paint("muhur", "2a0508", "8a1c22", "e05a4c", scale=5, edge=.9)
FEATHER = paint("tuy", "3c4252", "98a2b4", "eef2f6", scale=3, stroke=(3, .8, 3), bump=.5, edge=.7, stain="4a5a80")
DARKF = paint("koyu_tuy", "14161f", "3c4252", "7e889c", scale=4, stroke=(3, .8, 3), edge=.6)
BEAK = paint("gaga", "4a2c10", "c07a30", "ffcf7a", scale=5, edge=.7)
IRON = paint("demir", "101117", "393d49", "94969e", scale=2.6, stain="8a4a28", edge=1.0, bump=.5)
WOOD = paint("tahta", "1e1410", "5e4230", "a8805a", scale=1.8, stroke=(2.4, 2.4, .4), bump=.6, edge=.85)
BRASS = paint("pirinc", "3a2412", "b08034", "ffdc84", scale=3, edge=1)
WHITE = paint("beyaz", "6a665c", "c8c2ae", "f6f0da", scale=2, crack=.5, stain="6a4a30", edge=.7)
parts, lit = {}, {}
def add(name, shine=(), *objs): parts[name] = join(list(objs), name); lit[name] = join(list(shine), name + "_isik") if shine else None
def box_(w, d, h, z=0.0):
    o = [put(solid((w, d, h), CARD, .008, .016), (0, 0, z + h / 2)), put(solid((w * 1.02, .03, h * 1.02), ROPE, .002), (0, d * .12, z + h / 2)), put(solid((.03, d * 1.02, h * 1.02), ROPE, .002), (-w * .1, 0, z + h / 2)), put(solid((w * .5, d * .05, .008), INK, 0), (w * .22, -d * .3, z + h + .003))]
    return o + [put(orb(.035, ROPE, 1, .006, scale=(1.5, .8, .7)), (-w * .1, d * .12, z + h + .02)), put(plate([(-.09, -.06), (.09, -.06), (.09, .06), (-.09, .06)], .008, PAPER), (w * .2, d * .3, z + h + .002), (0, 0, .15))]
add("koli", (), *box_(.46, .38, .32, -.16))
o = box_(.52, .46, .36) # Kırılgan: yanlarında uyarı şeridi ve kadeh işareti, tepesinde kısa fitil.
for s in (-1, 1): o += [put(solid((.54, .008, .07), RED, 0), (0, s * .232, .28)), put(plate([(-.05, 0), (.05, 0), (.035, .05), (.01, .06), (.01, .1), (.035, .115), (-.035, .115), (-.01, .1), (-.01, .06), (-.035, .05)], .004, RED), (.1, s * .235, .17), (s * math.pi / 2, 0, 0))]
o += [tube([(V(-.12, .02, .36), .02), (V(-.14, .0, .43), .018), (V(-.1, -.03, .5), .014)], ROPE, 5), put(plate([(-.07, -.07), (.07, -.07), (.07, .07), (-.07, .07)], .006, RED), (.13, -.02, .362), (0, 0, .3))]
add("kirilgan", [put(orb(.03, light("kor", "ffb24a"), 1, 0), (-.1, -.03, .51))], *o)
o = [put(solid((.36, .3, .26), CARD, .012, .02), (0, 0, 0)), put(solid((.37, .03, .27), ROPE, .002), (0, .05, 0)), put(solid((.03, .31, .27), ROPE, .002), (.06, 0, 0))]
for f in ((0, 0, .134, 0), (0, 0, -.134, math.pi)): o += [put(ring(.085, .012, RED, 10, 3, (1, 1, .4)), (f[0], f[1], f[2]), (f[3], 0, .3)), put(solid((.2, .045, .006), RED, 0), (f[0], f[1], f[2]), (0, 0, .35))] # "Göndericiye iade" damgası
add("iade", (), *o)
# Güvercin: göğsünde lonca kayışı, bacağında mektup tüpü.
o = [put(orb(.11, FEATHER, 2, .004, scale=(.8, 1.45, .82)), (0, 0, 0)), put(orb(.062, DARKF, 2, .002), (0, -.16, .065)), tube([(V(0, -.21, .065), .02), (V(0, -.255, .05), .003)], BEAK, 4), put(plate([(-.03, .0), (.03, 0), (.07, .17), (.025, .19), (0, .175), (-.025, .19), (-.07, .17)], .014, DARKF, under=True), (0, .12, .01), (.12, 0, 0)), put(ring(.088, .013, RED, 9, 3), (0, -.05, .0), (1.35, 0, 0)), put(lathe([(.02, 0), (.02, .07)], BRASS, 6, 0), (.03, .02, -.1), (1.5, 0, 0)), put(orb(.018, PAPER, 1, 0), (.03, -.055, -.095))]
for s in (-1, 1): o.append(put(orb(.011, light("goz", "ffe6a0"), 1, 0), (s * .05, -.185, .08))) if False else o.append(put(orb(.012, INK, 1, 0), (s * .052, -.185, .08)))
add("kus", (), *o)
pts = [(0, -.07), (.12, -.1), (.24, -.075), (.36, .0), (.42, .1), (.34, .085), (.31, .13), (.24, .1), (.2, .15), (.13, .1), (.07, .12), (0, .06)]
o = [plate(pts, .012, FEATHER, under=True), put(plate([(x * .55, y * .75) for x, y in pts], .01, DARKF), (0, -.015, .012))]
add("kanat", (), *o)
# Nöbetçi fener: yola dikilen kısa direk, kafesinde bekçi ateşi.
o = [put(lathe([(.17, 0), (.15, .05), (.06, .08)], IRON, 8, .004), (0, 0, 0)), tube([(V(0, 0, .06), .032), (V(0, 0, .95), .026)], WOOD, 6), put(ring(.045, .014, ROPE, 7, 3), (0, 0, .72)), put(lathe([(.1, 0), (.125, .03), (.12, .05)], IRON, 8, 0), (0, 0, .95)), put(lathe([(.15, 0), (.12, .05), (.05, .11), (.015, .15)], IRON, 8, .003), (0, 0, 1.27)), put(ring(.035, .009, IRON, 7, 3), (0, 0, 1.45), (math.pi / 2, 0, 0))]
for k in range(6): a = math.tau * k / 6; o.append(tube([(V(math.cos(a) * .11, math.sin(a) * .11, .98), .009), (V(math.cos(a) * .125, math.sin(a) * .125, 1.13), .009), (V(math.cos(a) * .115, math.sin(a) * .115, 1.28), .009)], IRON, 3))
for k in range(3): a = math.tau * k / 3 + .5; o.append(tube([(V(0, 0, .3), .018), (V(math.cos(a) * .2, math.sin(a) * .2, .02), .016)], WOOD, 4))
add("nobet", [put(orb(.07, light("bekci_ates", "ffe08a"), 1, 0, scale=(1, 1, 1.4)), (0, 0, 1.11))], *o)
# Yol kapalı: çapraz ayaklı bariyer, kırmızı beyaz şerit, asılı küçük çan.
o = []
for s in (-1, 1):
    for t in (-1, 1): o.append(put(solid((.06, .06, .82), WOOD, .006, .01), (s * .42, t * .13, .38), (t * .32, 0, 0)))
for z in (.62, .36):
    o.append(put(solid((1.06, .05, .16), WHITE, .006, .01), (0, -.035, z), (0, R(-.03, .03), 0)))
    for k in range(4): o.append(put(plate([(-.075, -.078), (.035, -.078), (.105, .078), (-.005, .078)], .008, RED), (-.4 + k * .27, -.062, z), (math.pi / 2, 0, 0)))
o += [put(plate([(0, -.2), (.2, 0), (0, .2), (-.2, 0)], .025, RED, .006), (0, -.07, .9), (math.pi / 2, 0, 0)), put(plate([(-.03, -.03), (.03, -.03), (.045, .11), (-.045, .11)], .008, WHITE), (0, -.095, .88), (math.pi / 2, 0, 0)), put(solid((.055, .01, .05), WHITE, 0), (0, -.098, .8)), put(lathe([(.05, 0), (.04, .03), (.03, .06), (.01, .08)], BRASS, 7, 0), (.42, -.1, .18)), tube([(V(.42, -.1, .26), .006), (V(.42, -.08, .4), .006)], ROPE, 3)]
add("tabela", (), *o)
# Sapma levhası: kahramanın az önce durduğu yerde kalır, oku gittiği yönü gösterir (-Y).
o = [tube([(V(0, 0, 0), .04), (V(.01, .01, .62), .034), (V(0, 0, 1.12), .03)], WOOD, 6, .004), put(plate([(-.12, .2), (.12, .2), (.12, -.2), (0, -.36), (-.12, -.2)], .04, WHITE, .008, under=True), (0, -.04, .92), (0, .0, 0)), put(plate([(-.03, .13), (.03, .13), (.03, -.1), (.075, -.1), (0, -.24), (-.075, -.1), (-.03, -.1)], .008, RED), (0, -.04, .96)), put(blob(.16, WOOD, 8, .3, .05), (0, 0, 0))]
add("yon", (), *o)
bake(list(parts.values()), "yetenek", 512, 4 if FAST else 20)
for name, l in lit.items():
    if l: parts[name] = join([parts[name], l], name)
    print(name, sum(len(p.vertices) - 2 for p in parts[name].data.polygons))
export(list(parts.values()), "assets/models/MDL_064.glb", 4600)
