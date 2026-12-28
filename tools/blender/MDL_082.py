"""MDL_082 Maden tuzakları ve geçişleri. Tek atlas: tuzak_maden.
sarkit_raf: sökülen gök buzunun asıldığı kaldırma sehpası; ocak donunca zincirdeki bloklar sarkıta döndü. Yerde ezilen lambanın izi.
sarkit: zincirden kopan buz demeti (z=0 yere saplanmış; oyunda 1,35 m yukarıda asılı durur).
makas: hattın makası; kolu hep "gelen yük"e çevrili, disk turuncu. vagon: yukarı hiç çıkmayan mektupların vagonu, +X'e gider.
asansor_kapi: vardiyanın indiği kafesin kapısı, sayacı 23'te durmuş. merdiven_buz: buzdan oyulmuş basamaklar, inenin ipi ve lambası."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from parca import *

FAST = "--hizli" in sys.argv
reset(82)
ICE = paint("buz", "123a62", "4f9cc8", "d8f6ff", scale=1.8, stroke=(2, 2, .5), crack=.5, bump=.5, edge=1.0)
DEEP = paint("buz_derin", "06182e", "1c5684", "7ccaf0", scale=1.4, crack=.8, bump=.5, edge=.9)
SNOW = paint("kar", "7c9cbc", "c4dcee", "ffffff", scale=2.2, bump=.4, edge=.4)
WOOD = paint("tahta", "14100f", "46342a", "86684e", scale=1.6, stroke=(3, .6, 1), bump=.7, edge=.8, stain="5c7c94")
WOODZ = paint("tahta_dik", "14100f", "46342a", "86684e", scale=1.6, stroke=(3, 3, .5), bump=.7, edge=.8, stain="5c7c94")
IRON = paint("demir", "0b0d14", "2b323f", "8a929c", scale=2, stain="7a4426", edge=1.0, bump=.5)
RUST = paint("pas", "1c0c08", "5a2c1a", "b0683c", scale=2.2, edge=.8, bump=.6)
STONE = paint("tas", "10161e", "3a4654", "8494a2", crack=.8, edge=.8, bump=.6)
PIT = paint("cukur", "010204", "050a12", "0e1826", edge=.03)
SACK = paint("cuval", "2c2118", "8a6c48", "d4b888", scale=3.2, stroke=(3, .6, 3), bump=.5, edge=.6, stain="6c8ca4")
PAPER = paint("kagit", "7a6444", "cfb588", "fff2d2", scale=3, edge=.5)
WARN = paint("turuncu", "5a1c04", "d86014", "ffb050", scale=3, crack=.6, edge=.8)
CHALK = paint("tebesir", "a8b4b8", "e4ece8", "ffffff", scale=6, edge=.1)
BRASS = paint("pirinc", "3a2412", "a87a30", "ffd87c", scale=2.4, stain="2e7a68", edge=1)
WAX = paint("muhur", "3a060a", "9a1e20", "e85a44", scale=3, edge=.8)
ROPE = paint("ip", "2a1e14", "7c6240", "c8a878", scale=4, stroke=(1, 1, 3), edge=.6)
OIL = paint("yag", "050406", "16120e", "3c2c1a", scale=2, edge=.2)
FIRE = lambda: light("alev", "ffa23c")
parts, lit = {}, {}
def add(name, shine=(), *o): parts[name] = join(list(o), name); lit[name] = join(list(shine), name + "_isik") if shine else None
def spike(x, y, z, l, r, mat=ICE, lean=(0, 0)): return tube([(V(x, y, z), r), (V(x + lean[0] * .4, y + lean[1] * .4, z - l * .35), r * .74), (V(x + lean[0] * .8, y + lean[1] * .8, z - l * .72), r * .36), (V(x + lean[0], y + lean[1], z - l), .006)], mat, 6, .008)
def letter(x, y, z, yaw, lean=(0, 0), s=1.0): return [put(plate([(-.1 * s, -.065 * s), (.1 * s, -.065 * s), (.1 * s, .065 * s), (-.1 * s, .065 * s)], .008, PAPER), (x, y, z), (*lean, yaw)), put(orb(.02 * s, WAX, 1, 0, scale=(1, 1, .4)), (x, y, z + .012), (*lean, yaw))]
def chain(a, b, r=.022, n=7):
    a, b = V(*a), V(*b); return [put(ring(r * 1.7, r * .55, IRON, 6, 3, (1, .6, 1)), a.lerp(b, (k + .5) / n), ((b - a).to_track_quat('Z', 'Y') @ __import__("mathutils").Euler((math.pi / 2, 0, (k % 2) * math.pi / 2)).to_quaternion()).to_euler()) for k in range(n)]

# --- Kaldırma sehpası: dört ayak karonun köşelerinde, ortası boş; oyuncu altından geçer. Yerde tebeşirle çizilmiş "altında durma".
o = []
for sx in (-1, 1):
    o += [put(block((.13, .13, 2.75), WOODZ, .012, 0, .02), (sx * .86, .78, 1.34), (.1, -sx * .05, 0)), put(block((.13, .13, 2.75), WOODZ, .012, 0, .02), (sx * .86, -.5, 1.34), (-.1, -sx * .05, 0))]
    o += [put(solid((.1, 1.15, .1), WOOD, .008, .012), (sx * .87, .14, .95)), put(stand((.3, .28, .1), STONE, .012, .02), (sx * .9, .92, .05), (0, 0, R(-.2, .2))), put(stand((.3, .28, .1), STONE, .012, .02), (sx * .9, -.64, .05), (0, 0, R(-.2, .2)))]
o += [put(block((2.05, .15, .16), WOOD, .012, 0, .02), (0, .14, 2.66)), put(solid((1.9, .09, .09), WOOD, .008, .01), (0, .62, 2.42)), put(solid((1.9, .09, .09), WOOD, .008, .01), (0, -.34, 2.42))]
for x in (-.55, 0, .55): o += [put(solid((.07, .24, .24), IRON, .004, .01), (x, .14, 2.66)), *chain((x, .14, 2.56), (x * .8, .1, 2.2), n=5)]
o += [put(lathe([(.13, -.05), (.15, 0), (.13, .05)], IRON, 9, .003), (0, .02, 2.78), (math.pi / 2, 0, 0))]
o += [put(orb(.12, SNOW, 1, .02, scale=(2.6, 1, .4)), (x, .14, 2.75)) for x in (-.6, .5)]
for k in range(8): o.append(put(spike(R(-.95, .95), .14 + R(-.05, .05), 2.6, R(.12, .3), .025), (0, 0, 0))) # Kirişte küçük sarkıtlar
crack = [[(0, 0), (.25, .2), (.42, .5), (.7, .62)], [(0, 0), (-.3, .12), (-.55, .42)], [(0, 0), (.1, -.3), (.35, -.55), (.4, -.8)], [(0, 0), (-.24, -.2), (-.5, -.24), (-.76, -.5)]]
o += [put(strip([(x, y, .012) for x, y in line], [.05, .035, .022, .008][:len(line)], PIT)) for line in crack]
o += [put(strip([(math.cos(a) * .72, math.sin(a) * .72, .01) for a in [math.tau * k / 22 + .05 for k in range(20)]], .035, CHALK)), put(strip([(-.13, .5, .012), (.13, .5, .012)], .03, CHALK)), put(strip([(0, .62, .012), (0, .4, .012)], .03, CHALK))] # Tebeşir halka: vardiya altından geçmezdi.
o += [put(blob(.2, OIL, 9, .4, .006), (-.34, -.3, .004)), put(lathe([(.075, 0), (.08, .03), (.06, .05)], BRASS, 7, .004), (-.3, -.28, .02), (.2, 1.2, .3)), put(ring(.05, .007, BRASS, 6, 3), (-.18, -.36, .015))] # Ezilen vardiyacının lambası
for k in range(7): a = R(0, 6); r = R(.2, .85); o.append(put(orb(R(.03, .07), ICE, 1, .015), (math.cos(a) * r, math.sin(a) * r, .02)))
for x in o: x.data.transform(Matrix.Diagonal((1, 1, 1.22, 1)))
add("sarkit_raf", (), *o)

# --- Kopan demet: ortada büyük blok, içinde donmuş mektup; çevresinde dört sarkıt.
o = [spike(0, 0, 1.55, 1.75, .3, DEEP, (.03, .02)), put(block((.52, .46, .3), DEEP, .04, 0, .06), (0, 0, 1.52), (.06, .1, .3))]
for x, y, l, r in ((.38, .1, 1.2, .15), (-.36, .16, 1.35, .17), (.12, -.36, 1.15, .14), (-.2, -.3, .8, .1), (.3, .36, .85, .11), (-.52, -.12, .7, .08), (.54, -.2, .6, .08)): o.append(spike(x, y, l - .08, l + .02, r, ICE, (R(-.06, .06), R(-.06, .06))))
o += [put(orb(.14, SNOW, 1, .03, scale=(1.8, 1.6, .4)), (0, 0, 1.68)), *chain((0, 0, 1.68), (.03, 0, 1.98), n=4)] + letter(0, -.262, 1.0, .1, (1.35, 0), .9)
for x in o: x.data.transform(Matrix.Diagonal((1, 1, .66, 1)))
add("sarkit", (), *o)

# --- Makas: hattın yanında; kolu gelen yüke çevrili donmuş. Disk turuncu: tehlikenin rengi.
o = [put(stand((.7, .42, .1), STONE, .014, .02), (0, 0, .05)), put(solid((.5, .3, .1), IRON, .006, .015), (0, 0, .14))]
o += [tube([(V(0, 0, .16), .035), (V(-.16, 0, .62), .03), (V(-.26, 0, 1.02), .024)], IRON, 6), put(orb(.055, BRASS, 1, 0), (-.27, 0, 1.05)), put(lathe([(.09, -.05), (.09, .05)], RUST, 9, .004), (0, 0, .17), (math.pi / 2, 0, 0))]
o += [tube([(V(.18, .06, .12), .026), (V(.18, .06, 1.35), .022)], IRON, 6), put(lathe([(.2, -.012), (.21, 0), (.2, .012)], WARN, 12, .003), (.18, .03, 1.45), (math.pi / 2, 0, 0)), *[put(solid((.03, .012, .17), CHALK, 0), (.11 + k * .055, .005, 1.45 + k * .012), (0, .25 - k * .06, 0)) for k in range(4)], put(solid((.03, .012, .3), CHALK, 0), (.19, .002, 1.46), (0, 1.15, 0))]
o += [put(solid((.9, .05, .05), IRON, .004, .008), (.1, -.36, .05), (0, 0, .05)), put(solid((.04, .5, .04), IRON, .004), (0, -.2, .07))]
o += [spike(.18 + dx, .06, 1.3, l, .02) for dx, l in ((-.03, .2), (.04, .3))] + [put(orb(.12, SNOW, 1, .02, scale=(2, 1.2, .35)), (.1, .1, .12))]
o += [put(orb(.07, SACK, 1, .012, scale=(.9, 1.4, .5)), (.42, -.12, .06), (0, 0, .5))] + [tube([(V(.42 + k * .035, -.2, .06), .016), (V(.42 + k * .05, -.3 - (k % 2) * .03, .05), .012)], SACK, 4) for k in (-1, 0, 2)] # Cemal'in eldiveni: bir parmağı boş
glowm = [put(orb(.05, FIRE(), 1, 0), (.18, -.02, 1.75))]
o += [put(lathe([(.07, 0), (.075, .02), (.05, .03)], BRASS, 6, .003), (.18, .04, 1.67)), put(lathe([(.03, .16), (.07, .19), (.01, .24)], BRASS, 6, .003), (.18, .04, 1.66))] + [tube([(V(.18 + x * .05, .04 + y * .05, 1.68), .006), (V(.18 + x * .05, .04 + y * .05, 1.85), .006)], BRASS, 3) for x, y in ((1, 0), (-1, 0), (0, 1), (0, -1))]
add("makas", glowm, *o)

# --- Kaçak vagon: +X'e gider. Taş yerine posta çuvalları; önünde hâlâ yanan lamba.
def hull(z0, z1, x0, x1, y0, y1):
    bm = bmesh.new(); lo = [bm.verts.new((sx * x0, sy * y0, z0)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]; hi = [bm.verts.new((sx * x1, sy * y1, z1)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    inn = [bm.verts.new((v.co.x * .9, v.co.y * .86, z1)) for v in hi]; dn = [bm.verts.new((v.co.x * .84, v.co.y * .8, z1 - .22)) for v in hi]
    for a, b in ((lo, hi), (hi, inn), (inn, dn)):
        for k in range(4): bm.faces.new((a[k], a[(k + 1) % 4], b[(k + 1) % 4], b[k]))
    bm.faces.new(dn); return make(bm, RUST, .012, 3)
o = [hull(.42, 1.12, .62, .86, .36, .52)]
for x in (-.42, .42):
    o += [put(solid((.1, 1.0, .1), IRON, .004), (x, 0, .24))]
    for s in (-1, 1): o += [put(lathe([(.23, -.035), (.24, .0), (.19, .035)], IRON, 11, .003), (x, s * .37, .25), (math.pi / 2 * s, 0, 0)), put(orb(.05, BRASS, 1, 0), (x, s * .42, .25))]
o += [put(solid((1.35, .12, .12), WOOD, .008, .015), (0, s * .24, .4)) for s in (-1, 1)]
for x in (-.72, 0, .72): o += [put(solid((.06, .03, .72), IRON, .004, .006), (x * .9, s * (.455), .78), (s * .22, 0, 0)) for s in (-1, 1)]
o += [put(solid((1.8, .05, .06), IRON, .004, .01), (0, s * .52, 1.12)) for s in (-1, 1)] + [put(solid((.05, 1.06, .06), IRON, .004, .01), (s * .87, 0, 1.12)) for s in (-1, 1)]
for x, y, r, yaw in ((-.42, .1, .3, .3), (.12, -.12, .32, 1.2), (.5, .14, .27, 2.2), (.02, .2, .25, .4)): o += [put(orb(r, SACK, 2, .03, 3, (1.15, .9, .72)), (x, y, 1.18), (R(-.2, .2), R(-.2, .2), yaw)), put(lathe([(.07, 0), (.045, .06), (.09, .13)], SACK, 7, .01), (x, y, 1.18 + r * .62), (R(-.4, .4), R(-.4, .4), 0)), put(ring(.055, .012, ROPE, 7, 3), (x, y, 1.18 + r * .7))]
o += letter(.12, -.4, 1.26, .5, (.5, 0)) + letter(-.3, -.3, 1.36, 2.2, (.2, .3)) + letter(.6, -.2, 1.34, 1.2, (0, .4)) + [put(solid((.3, .012, .16), PAPER, .003), (-.2, -.46, .8), (.22, 0, .04)), put(strip([(-.28, -.482, .82), (-.12, -.482, .82)], .02, OIL), (0, 0, 0), (0, 0, 0))]
o += [spike(R(-.7, .7), s * .53, 1.1, R(.12, .3), .025) for s in (-1, 1) for _ in range(5)]
o += [tube([(V(.84, 0, .9), .02), (V(1.06, 0, 1.0), .016)], IRON, 5), put(lathe([(.09, 0), (.1, .03), (.07, .05)], BRASS, 7, .003), (1.08, 0, .72)), put(lathe([(.04, .24), (.1, .28), (.02, .34)], BRASS, 7, .003), (1.08, 0, .7))] + [tube([(V(1.08 + x * .075, y * .075, .75), .008), (V(1.08 + x * .075, y * .075, .98), .008)], BRASS, 3) for x, y in ((1, 0), (-1, 0), (0, 1), (0, -1))]
add("vagon", [put(orb(.065, FIRE(), 1, 0, scale=(1, 1, 1.3)), (1.08, 0, .86))], *o)

# --- Asansör kapısı: kapalı, sayaç 23.
o = [put(block((.16, .16, 2.4), IRON, .008, 0, .015), (s * .86, .1, 1.2)) for s in (-1, 1)] + [put(block((1.95, .2, .22), IRON, .008, 0, .02), (0, .1, 2.42))]
o += [put(solid((.045, .04, 2.05), RUST, .004), (-.72 + k * .24, .08, 1.1), (0, 0, 0)) for k in range(7)] + [put(solid((1.6, .035, .05), IRON, .004), (0, .05, z)) for z in (.2, .85, 1.5, 2.1)]
for a, b in (((-.72, .3), (.0, .8)), ((.0, .8), (.72, .3)), ((-.72, 1.5), (0, 1.0)), ((0, 1.0), (.72, 1.5))): o.append(tube([(V(a[0], .06, a[1]), .016), (V(b[0], .06, b[1]), .016)], IRON, 4))
o += [put(plate([(-.86, 0), (.86, 0), (.86, 2.35), (-.86, 2.35)], .03, PIT), (0, .22, 0), (math.pi / 2, 0, 0)), put(lathe([(.24, -.03), (.26, 0), (.24, .03)], BRASS, 12, .003), (0, -.03, 2.5), (math.pi / 2, 0, 0)), put(plate([(math.cos(a) * .2, math.sin(a) * .2) for a in [math.tau * k / 10 for k in range(10)]], .01, CHALK), (0, -.055, 2.5), (math.pi / 2, 0, 0)), put(solid((.02, .012, .17), WAX, 0), (.05, -.072, 2.56), (0, .6, 0))]
o += [spike(-.8 + k * .23, .0, 2.33, R(.2, .55), .035) for k in range(8)] + [put(orb(.16, SNOW, 1, .03, scale=(2.2, 1, .4)), (x, 0, .02)) for x in (-.6, .5)]
add("asansor_kapi", (), *o)

# --- Buz merdiven: 2x2 m, arkaya iner. Kazmayla oyulmuş; kenarında ip korkuluk, dibinde lamba.
o = [put(blob(1.1, SNOW, 14, .1, .02, 1), (0, 0, -.005)), put(plate([(-.66, -.62), (.64, -.6), (.68, .7), (-.64, .72)], .01, PIT), (0, 0, .02))]
for n in range(5):
    y = -.5 + n * .26; w = 1.3 - n * .07; o.append(put(block((w, .24, .2), ICE if n < 2 else DEEP, .02, 0, .025), (0, y, .14 - n * .035), (0, R(-.02, .02), R(-.03, .03))))
    if n < 3: o.append(put(orb(.09, SNOW, 1, .02, scale=(1.8, .9, .3)), (R(-.4, .4), y - .02, .25 - n * .035)))
for s in (-1, 1): # İki yanda sökülmüş blokların duvarı
    for k in range(3): o.append(put(block((.34, .5, R(.5, .7) + k * .28), DEEP if k % 2 else ICE, .035, 0, .05), (s * .9, -.52 + k * .54, .28 + k * .14), (0, 0, R(-.12, .12))))
o += [put(block((1.7, .3, .4), ICE, .04, 0, .06), (0, .92, 1.42), (0, .04, 0)), put(plate([(-.72, 0), (.72, 0), (.72, 1.25), (-.72, 1.25)], .02, PIT), (0, .9, .02), (math.pi / 2, 0, 0))] + [spike(-.6 + k * .2, .76, 1.28, R(.15, .5), .035) for k in range(7)]
for y, z in ((-.72, .62), (-.1, .9)): o.append(tube([(V(-.7, y, 0), .03), (V(-.72, y, z), .024)], WOODZ, 5))
o += [tube([(V(-.72, -.72, .58), .016), (V(-.7, -.4, .6), .016), (V(-.72, -.1, .84), .016), (V(-.6, .4, .62), .016), (V(-.45, .8, .3), .014)], ROPE, 4)]
o += [put(lathe([(.09, 0), (.1, .03), (.07, .05)], BRASS, 7, .003), (.52, -.72, .03)), put(lathe([(.04, .24), (.1, .28), (.02, .34)], BRASS, 7, .003), (.52, -.72, .01))] + [tube([(V(.52 + x * .075, -.72 + y * .075, .06), .008), (V(.52 + x * .075, -.72 + y * .075, .29), .008)], BRASS, 3) for x, y in ((1, 0), (-1, 0), (0, 1), (0, -1))]
o += [put(strip([(0, .12, 0), (0, -.1, 0)], .035, CHALK), (0, .752, 1.44), (math.pi / 2, 0, 0)), put(strip([(-.07, -.03, 0), (0, -.11, 0), (.07, -.03, 0)], .03, CHALK), (0, .752, 1.44), (math.pi / 2, 0, 0))]
add("merdiven_buz", [put(orb(.06, FIRE(), 1, 0, scale=(1, 1, 1.3)), (.52, -.72, .16))], *o)

bake(list(parts.values()), "tuzak_maden", 512 if FAST else 1024, 4 if FAST else 20)
for name, l in lit.items():
    if l: parts[name] = join([parts[name], l], name)
    print(name, sum(len(p.vertices) - 2 for p in parts[name].data.polygons))
export(list(parts.values()), "assets/models/MDL_082.glb", 9500)
