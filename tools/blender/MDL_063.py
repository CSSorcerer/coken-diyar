"""MDL_063 1. bölümün iki yeni tuzağı. Tek atlas: tuzak_mezar.
mezar: sahibini bekleyen açık mezar (kazan ulak loncasının mezarcısıdır, taşında isim yok); eller: içindekiler (z=0 tam çıkmış).
kutu: teslim edilmeyen mektupların atıldığı demir posta kutusu, ağzı -Y'ye bakar; kapak: menteşesi üstte, açılınca içi yanar."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from parca import *

FAST = "--hizli" in sys.argv
reset(63)
SOIL = paint("toprak", "0b0807", "2f211a", "6a4e38", scale=2.2, bump=.9, edge=.5, stain="1a2018", moss=.2)
PIT = paint("cukur", "020204", "07070b", "120f12", edge=.03)
STONE = paint("tas", "1e222b", "565e6a", "a4a69c", moss=.45, moss_color="3a6152", crack=.8, stain="6d5a4c", edge=.85, bump=.5)
WOOD = paint("tahta", "17100e", "4a3428", "8a6a4e", scale=1.6, stroke=(3, .6, 1), bump=.7, edge=.8, moss=.15)
SKIN = paint("deri", "10181a", "42545a", "9aaaa0", scale=2.6, crack=.35, bump=.6, edge=.8, stain="4a2c3c")
NAIL = paint("tirnak", "2a2018", "94805c", "eadfc0", scale=3, edge=.8)
IRON = paint("demir", "0d0e14", "2f333f", "82848e", scale=2, stain="8a4a28", edge=1.0, bump=.5)
RED = paint("boya", "1c0608", "6a1a1c", "b8483a", scale=2, stroke=(1, 1, .4), crack=.7, stain="1a1012", edge=.9)
BRASS = paint("pirinc", "3a2412", "a87a30", "ffd87c", scale=2.4, stain="2e7a68", edge=1)
PAPER = paint("kagit", "7a6444", "cfb588", "fff2d2", scale=3, stain="4a2410", edge=.5)
CHAR = paint("is", "060508", "17131a", "3c302e", scale=2, edge=.3, bump=.6)
CHALK = paint("tebesir", "a8b4b8", "e4ece8", "ffffff", scale=6, edge=.1)
CLOTH = paint("bez", "1c0a0c", "5a1c20", "a04a40", scale=2.6, stroke=(3, 3, .6), edge=.6, bump=.5)
parts, lit = {}, {}
def add(name, shine=(), *objs, at=None): parts[name] = join(list(objs), name); lit[name] = (join(list(shine), name + "_isik") if shine else None, at)

# --- Açık mezar: karonun ortasında, kenarına toprak yığılmış karanlık çukur.
hole = [(-.46, -.72), (.02, -.78), (.44, -.7), (.5, -.2), (.47, .3), (.42, .7), (-.04, .76), (-.45, .68), (-.5, .2), (-.48, -.3)]
o = [put(plate(hole, .012, PIT), (0, 0, .03))]
for n, (x, y) in enumerate(hole): # Kabarmış kenar: toprak parçaları çukura doğru eğik.
    a, b = hole[n], hole[(n + 1) % len(hole)]
    for t in (.0, .3, .62, .85):
        px, py = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t; s = 1.12
        o.append(put(orb(R(.06, .17), SOIL, 1, .035, scale=(1.4, 1.2, .5)), (px * s * R(.98, 1.1), py * s * R(.98, 1.08), .03), (0, 0, R(0, 3))))
for k in range(8): o.append(put(orb(R(.03, .06), SOIL, 1, .012), (R(-.8, .8), R(-.85, .85), .02)))
o += [put(blob(.42, SOIL, 11, .25, .16, .7), (.72, -.05, 0), (0, 0, 1.4)), put(blob(.24, SOIL, 9, .3, .26, .9), (.74, .02, 0), (0, 0, .4))] # Kazılan toprağın yığını
o += [tube([(V(.78, .1, .1), .02), (V(.66, .16, .5), .019), (V(.55, .21, .86), .018)], WOOD, 5), put(plate([(-.09, 0), (.09, 0), (.1, .16), (.05, .25), (-.05, .25), (-.1, .16)], .014, IRON, under=True), (.81, .085, .02), (1.9, 0, .4))] # Yarım kalan işin küreği
o += [put(stand((.52, .1, .5), STONE, .014, .03), (-.02, .92, .25), (-.1, .04, .03)), put(stand((.34, .1, .16), STONE, .014, .03), (-.05, .925, .56), (-.1, .14, .03))] # Taş: üstünde yalnız posta borusu, isim yeri boş.
o += [put(ring(.06, .012, BRASS, 8, 3), (-.02, .845, .42), (1.47, 0, 0)), put(solid((.3, .008, .05), CHALK, 0), (-.02, .858, .24), (-.1, 0, .04))]
for x in (-.3, .16): o.append(put(solid((.56, .1, .03), WOOD, .008, .01), (x, -.62 + x * .1, .055), (R(-.1, .1), R(-.1, .1), .35 + x))) # Kırılmış tabut kapağı
o += [put(plate([(-.07, -.05), (.07, -.05), (.07, .05), (-.07, .05)], .006, PAPER), (-.7, -.3, .012), (0, 0, .5)), put(plate([(-.07, -.05), (.07, -.05), (.06, .05), (-.07, .04)], .006, PAPER), (-.74, .24, .012), (0, 0, -.8))]
add("mezar", (), *o)
o = []
def hand(x, y, h, yaw, lean, sleeve):
    m = [tube([(V(0, 0, 0), .075), (V(0, .01, h * .45), .06), (V(0, -.01, h * .74), .045), (V(0, -.02, h * .82), .05)], SKIN, 7, .006), put(orb(.062, SKIN, 1, .008, scale=(1.15, .6, 1)), (0, -.02, h * .88))]
    for k in range(4):
        q = (k - 1.5); m += [tube([(V(q * .032, -.02, h * .92), .02), (V(q * .05, -.05, h * 1.05), .018), (V(q * .055, -.13, h * 1.1), .014)], SKIN, 4), tube([(V(q * .055, -.12, h * 1.1), .015), (V(q * .057, -.19, h * 1.03), .002)], NAIL, 3)]
    m.append(tube([(V(.06, -.02, h * .84), .018), (V(.11, -.07, h * .92), .015), (V(.1, -.13, h * .95), .003)], SKIN, 4))
    if sleeve: m += [put(lathe([(.09, 0), (.08, h * .2), (.1, h * .36)], CLOTH, 8, .012, jag=.05), (0, 0, 0)), put(orb(.018, BRASS, 1, 0), (.08, -.04, h * .25))]
    return turn(m, (x, y, 0), (lean, 0, yaw))
for k, (x, y, h, yaw, lean) in enumerate(((-.22, -.4, .72, -.4, .2), (.24, -.32, .9, .5, .25), (-.02, -.02, 1.05, .1, .1), (-.28, .32, .66, -1.9, .3), (.26, .38, .8, 2.3, .28), (.02, .56, .56, 3.0, .35))): o += hand(x, y, h, yaw, lean, k in (1, 2, 4))
add("eller", (), *o)

# --- Ölü mektup kutusu: loncanın kırmızı boyası kabarmış, içi hâlâ yanıyor.
o = [put(stand((.62, .52, .16), STONE, .016, .03), (0, .3, .08), (0, 0, .04)), put(block((.46, .38, .82), RED, .01, 1, .03), (0, .32, .57)), put(lathe([(.27, 0), (.28, .05), (.22, .14), (.1, .2), (.03, .24)], RED, 10, .006), (0, .32, .97)), put(orb(.045, BRASS, 1, 0), (0, .32, 1.24))]
o += [put(solid((.36, .03, .22), CHAR, .004), (0, .128, .74)), put(solid((.4, .02, .05), BRASS, .003, .008), (0, .118, .6)), put(solid((.5, .42, .05), IRON, .006, .012), (0, .32, .2)), put(solid((.5, .42, .05), IRON, .006, .012), (0, .32, .94))]
for s in (-1, 1): o += [put(solid((.045, .03, .28), IRON, .004, .008), (s * .205, .12, .74)), put(solid((.04, .42, .74), IRON, .004, .008), (s * .238, .32, .57))]
o += [put(ring(.075, .014, BRASS, 9, 4), (0, .115, .42), (math.pi / 2, 0, 0)), tube([(V(.06, .11, .46), .012), (V(.13, .1, .5), .03)], BRASS, 6)] # Lonca arması: posta borusu
o += turn([plate([(-.12, -.09), (.12, -.09), (.12, .08), (-.1, .09)], .006, PAPER)] + [put(solid((w, .01, .004), CHAR, 0), (0, y, .008)) for w, y in ((.16, .04), (.18, .0), (.1, -.04))], (.253, .32, .52), (0, math.pi / 2, 0)) # Yanına yapıştırılmış "toplanmayacaktır" ilanı
for k in range(9): # Önüne saçılmış, uçları yanık mektuplar.
    a = R(-1.2, 1.2); d = R(.15, .8); o.append(put(plate([(-.075, -.05), (.075, -.05), (.07, .05), (-.075, .045)], .006, PAPER if k % 3 else CHAR), (math.sin(a) * d * .8, -d + .1, .01 + k * .002), (0, 0, R(0, 6))))
for x, y, r in ((-.1, -.35, .2), (.2, -.7, .13), (-.25, -.8, .1)): o.append(put(blob(r, CHAR, 9, .4, .006, 1.2), (x, y, 0), (0, 0, R(0, 3))))
for x in (-.3, .3): o.append(put(strip([(x * .5, .02, .01), (x * .9, -.45, .01), (x, -.9, .01)], [.05, .035, .01], CHAR), (0, 0, 0)))
glow = [put(solid((.3, .012, .15), light("koz", "ff7a2e"), 0), (0, .108, .745)), put(solid((.2, .012, .07), light("koz2", "ffd060"), 0), (0, .1, .72))]
add("kutu", glow, *o)
o = [put(solid((.37, .025, .2), RED, .004, .01), (0, .085, .755)), put(solid((.38, .034, .03), IRON, .003, .006), (0, .085, .85)), put(solid((.2, .02, .03), BRASS, .002, .005), (0, .066, .69)), put(solid((.24, .006, .035), CHALK, 0), (0, .07, .775))]
add("kapak", (), *o, at=(0, .09, .85))
bake(list(parts.values()), "tuzak_mezar", 512 if FAST else 1024, 4 if FAST else 20)
for name, (l, at) in lit.items():
    if l: parts[name] = join([parts[name], l], name)
    if at: pivot(parts[name], at)
export(list(parts.values()), "assets/models/MDL_063.glb", 5600)
