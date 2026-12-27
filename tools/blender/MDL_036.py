"""MDL_036 Tuzaklar ve merdiven. Tek atlas: tuzak. Hareketli parçalar eski ölçülerle uyumlu:
diken 0 = tam çıkmış, alev tabanı z=0, çanın dönme noktası (0, 0, 2.9) ve kiriş Y boyunca."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from parca import *

FAST = "--hizli" in sys.argv
reset(36)
PLATE = paint("plaka", "1c1512", "5f4632", "a8825a", scale=1.6, crack=.45, stain="7a3018", edge=.95, bump=.5)
FRAME = paint("cerceve", "12131a", "343742", "82828a", scale=2.0, stain="8a3a1c", edge=.95, bump=.5)
STEEL = paint("celik", "3a3e4a", "98a2ac", "f2f6f4", scale=2.4, stroke=(2, 2, .4), edge=1.0, bump=.25)
GORE = paint("kan", "140707", "36130f", "642a1c", scale=2.6, edge=.45, bump=.2)
HOLLOW = paint("oyuk", "040308", "09080e", "13101a", edge=.03)
LEATHER = paint("deri", "2c1a12", "76502f", "c0925e", scale=3, edge=.8)
PARCEL = paint("koli", "5e4126", "a87c49", "e0ba80", scale=2.4, stroke=(.6, 3, 3), stain="5a2418", edge=.8)
PAPER = paint("kagit", "8a7048", "d8c090", "fff2cc", scale=3, stain="7a3a20", edge=.6)
ROPE = paint("ip", "3a2c1e", "8c7048", "d2b684", scale=5, edge=.6, bump=.6)
CHAR = paint("komur", "060508", "17131a", "4a3a38", scale=1.5, crack=.8, stain="5a2412", edge=.6, bump=.7)
SCORCH = paint("yanik", "161216", "4a4042", "94806c", scale=1.3, crack=.6, stain="6a2a12", edge=.7, bump=.6)
BONE = paint("kemik", "2a2018", "a08c6c", "eadfc0", scale=2.6, stain="1c1210", edge=.8)
WOOD = paint("agac", "17100e", "4a3428", "866650", scale=1.3, stroke=(1.7, 1.7, .3), bump=.7, edge=.75, moss=.12, moss_color="3a5a48")
BURN = paint("ip_yanigi", "0a0708", "1e1412", "4a3024", scale=3, edge=.3)
IRON = paint("demir", "0d0e14", "2b2e3a", "787a86", scale=2.4, stain="8a4a28", edge=1.0, bump=.5)
BELL = paint("tunc", "3a2412", "b27e34", "ffd87c", scale=1.3, stroke=(1, 1, .5), stain="2e7a68", moss=.3, moss_color="4aa088", edge=1.0, bump=.35)
CLOTH = paint("bez", "3e2c26", "8e745a", "d0bc94", scale=2.6, stroke=(3, 3, .6), stain="5a1c18", edge=.6, bump=.5)
STONE = paint("tas", "1e222b", "5a626c", "a8a89c", moss=.35, moss_color="3a6152", crack=.8, stain="6d5a4c", edge=.8, bump=.5)
DIM = [paint("basamak_%d" % n, *c, crack=.7, edge=e, bump=.5) for n, (c, e) in enumerate(((("333a46", "7c868e", "c4c6ba"), .9), (("262d42", "5f6980", "9aa4b2"), .8), (("12162a", "2c3450", "56607c"), .65), (("090b18", "161a30", "2c3450"), .5), (("05060e", "0b0d1a", "161a2c"), .3)))]
CHALK = paint("tebesir", "a8b4b8", "e4ece8", "ffffff", scale=6, edge=.1)
WAX = paint("mum", "8a7450", "d2bd90", "f8ecca", scale=2, edge=.4)
FIRE = light("alev", "ffc46a")
parts, lit = {}, {}
def add(name, shine=(), *objs, at=None): parts[name] = join(list(objs), name); lit[name] = (join(list(shine), name + "_isik") if shine else None, at)

def skull(s=1.0):
    return [put(orb(.15 * s, BONE, 2, .008, 4, (.88, 1.1, .92)), (0, .03 * s, .14 * s)), put(solid((.15 * s, .1 * s, .09 * s), BONE, .004, .015 * s), (0, -.1 * s, .05 * s))] + \
           [put(orb(.036 * s, HOLLOW, 1, 0, scale=(1, .5, 1.1)), (x * .055 * s, -.118 * s, .135 * s)) for x in (-1, 1)] + [put(orb(.016 * s, HOLLOW, 1, 0, scale=(1, .6, 1.4)), (0, -.13 * s, .09 * s))]
def bone(a, b, r=.02, mat=None):
    a, b = Vector(a), Vector(b); d = (b - a)
    return tube([(a, r * 1.7), (a + d * .12, r), (b - d * .12, r), (b, r * 1.8)], mat or BONE, 4)

# --- Dikenli plaka. Delikler gerçek; dikenler içinden çıkar.
GRID = [(x * .5, y * .5) for x in (-1, 0, 1) for y in (-1, 0, 1)]; TOP = .07
def cell(cx, cy):
    """0.5 m kare, ortasında sekizgen delik: çökük, aşınmış ağız."""
    bm = bmesh.new(); h, r = .243, .118; rows = []
    sq = [(h, 0), (h, h), (0, h), (-h, h), (-h, 0), (-h, -h), (0, -h), (h, -h)]; tilt = (R(-.02, .02), R(-.02, .02))
    lift = lambda x, y, z: (cx + x, cy + y, z + x * tilt[0] + y * tilt[1])
    out = [bm.verts.new(lift(x, y, TOP - .05)) for x, y in sq]; top = [bm.verts.new(lift(x * .95, y * .95, TOP)) for x, y in sq]
    rim = [bm.verts.new(lift(math.cos(a) * r * 1.16, math.sin(a) * r * 1.16, TOP)) for a in [math.tau * k / 8 for k in range(8)]]
    lip = [bm.verts.new(lift(math.cos(a) * r, math.sin(a) * r, TOP - .012)) for a in [math.tau * k / 8 for k in range(8)]]
    for a, b in ((out, top), (top, rim), (rim, lip)):
        for k in range(8): bm.faces.new((a[k], a[(k + 1) % 8], b[(k + 1) % 8], b[k]))
    o = make(bm, PLATE, .003, 5, sharp=25)
    if sum(f.normal.z * f.area for f in o.data.polygons) < 0: o.data.flip_normals()
    return o
o = [put(solid((1.54, 1.54, .02), HOLLOW, 0), (0, 0, .025))] + [cell(*p) for p in GRID]
for s in (-1, 1): # Çerçeve: dört demir kol, birinin perçini kopmuş.
    o += [put(solid((1.74, .105, .085), FRAME, .008, .018), (0, s * .81, .042), (0, 0, R(-.008, .008))), put(solid((.105, 1.54, .08), FRAME, .008, .018), (s * .81, 0, .04), (0, 0, R(-.008, .008)))]
    for t in (-.81, -.27, .27, .81):
        if (s, t) != (1, .27): o.append(put(lathe([(.03, 0), (.018, .018)], IRON, 6, 0), (t, s * .81, .084)))
# Kurban: sürüklenmiş kan izi, tek çizme, yarılmış koli, dağılmış mektup.
o += [put(blob(.2, GORE, 10, .3, .008, 1.2), (.24, -.26, TOP - .001), (0, 0, .6)), put(blob(.13, GORE, 9, .4, .008), (-.26, .24, TOP)), put(blob(.07, GORE, 7, .4, .008), (.5, .26, TOP)),
      put(plate([(-.1, 0), (.02, -.03), (.1, .02), (.09, .3), (.03, .52), (-.02, .44), (-.05, .55), (-.09, .28)], .008, GORE, .003), (.36, -.42, .078), (0, 0, 3.5))]
boot = [tube([(V(0, .0, .3), .075), (V(0, .0, .17), .062), (V(0, -.01, .08), .066), (V(0, -.09, .055), .058), (V(0, -.19, .045), .05), (V(0, -.25, .04), .022)], LEATHER, 7), put(plate([(-.055, .08), (.055, .08), (.045, 0), (.062, -.16), (.03, -.27), (-.03, -.27), (-.06, -.16), (-.045, 0)], .025, BURN, under=True), (0, 0, -.012)),
        put(lathe([(.068, 0), (.07, .012)], HOLLOW, 7, 0), (0, 0, .292)), put(ring(.079, .014, LEATHER, 7), (0, 0, .28)), put(solid((.14, .02, .025), ROPE, 0), (0, -.045, .115), (.5, 0, .1))]
o += turn(boot, (.76, -.58, .085), (-.06, .12, -.75), 1.25)
box_ = [put(solid((.3, .24, .03), PARCEL, .008), (0, 0, .015)), put(solid((.3, .025, .17), PARCEL, .012), (0, .115, .09)), put(solid((.025, .24, .15), PARCEL, .012), (-.145, 0, .08), (0, -.2, 0)), put(solid((.025, .22, .12), PARCEL, .015), (.17, 0, .05), (0, .9, 0)),
        put(solid((.28, .16, .015), PARCEL, .012), (.02, .21, .13), (-.75, 0, .1)), put(solid((.02, .02, .2), ROPE, 0), (.05, .13, .09)), put(plate([(-.08, -.05), (.08, -.06), (.07, .06), (-.08, .05)], .008, PAPER), (-.03, -.02, .035), (.1, 0, .4)), put(plate([(-.08, -.05), (.08, -.05), (.08, .06), (-.07, .06)], .008, PAPER), (.12, -.2, .01), (0, 0, -.5))]
o += turn(box_, (-.62, .64, .083), (0, 0, .3), 1.1)
for pts in ([(-.1, .035, 0), (.1, -.035, 0)], [(-.09, -.045, 0), (.1, .04, 0)], [(.17, -.035, 0), (.17, .035, 0)]): # Geçen ulağın tebeşir uyarısı.
    o.append(put(strip(pts, .024, CHALK), (-.5, -.81, .089)))
add("plaka", (), *o)
o = []
for n, (x, y) in enumerate(GRID): # Uç çelik, dip paslı kan; biri kırık, biri bükük, birinde kumaş kalmış.
    h, lean = .8 - (n * 5 % 4) * .015, (R(-.02, .02), R(-.02, .02)); r = .088
    p = lambda t: V(x + lean[0] * t, y + lean[1] * t, h * t)
    if n == 7: o.append(tube([(p(0), r), (p(.25), r * .8), (p(.62), r * .5)], FRAME, 5)); o.append(put(orb(.045, STEEL, 1, .012), p(.62))); continue
    tip = p(1) + (V(.05, -.03, -.03) if n == 3 else V(0, 0, 0)); dirt = GORE if n in (0, 4, 6) else FRAME
    o += [tube([(p(0), r), (p(.1), r), (p(.45), r * .68)], dirt, 5), tube([(p(.44), r * .7), (p(.75), r * .36), (tip, .003)], STEEL, 5)]
    for s in (-1, 1): o.append(tube([(p(.5) + V(s * .03, 0, 0), .02), (p(.42) + V(s * .1, 0, .0), .002)], STEEL, 3)) # Geri kanca: giren çıkmaz.
o += [put(cloth([(.06, 0), (.1, .03), (.07, .07)], 4, .4, CLOTH, 7), (0, -.5, .33)), tube([(V(.04, -.52, .37), .04), (V(.15, -.57, .32), .055), (V(.2, -.62, .18), .008)], CLOTH, 4)]
add("diken", (), *o)

# --- Alev çatlağı: kabuk yukarı kabarmış; kaçamayanın kemikleri kenarda.
path = [(-.9, .02, .02), (-.66, -.17, .075), (-.34, .15, .1), (0, -.13, .115), (.32, .17, .1), (.64, -.14, .08), (.9, .05, .02)]
o, shine = [], []
o.append(put(blob(.86, CHAR, 16, .1, .012, 1.04), (0, 0, 0)))
mid, out = {}, {}
for side in (-1, 1): # İçte kömürleşmiş, çatlağa doğru kabarmış levhalar; dışta isli taş. Köşeler ortak, araları ince.
    for n, (x, y, w) in enumerate(path):
        far = .92 * math.sqrt(max(0, 1 - (x / 1.02) ** 2)) + .06
        mid[side, n] = (x * 1.0 + R(-.05, .05), side * min(far * .8, abs(y + side * w) * .6 + far * R(.42, .58))); out[side, n] = (x * .96 + R(-.06, .06), side * far * R(.9, 1.02))
    def crust(c, mat, tilt, z):
        mx, my = sum(p[0] for p in c) / len(c), sum(p[1] for p in c) / len(c)
        o.append(put(plate([((x - mx) * .955, (y - my) * .955) for x, y in c], R(.04, .06), mat, .016, .01), (mx, my, z), (side * -tilt, R(-.05, .05), 0)))
    for n in range(6):
        (x0, y0, w0), (x1, y1, w1) = path[n], path[n + 1]; near = [(x0, y0 + side * w0), (x1, y1 + side * w1)]
        crust([near[0], near[1], mid[side, n + 1], mid[side, n]], CHAR if n % 3 else SCORCH, R(.1, .2), .045)
        if n in (0, 5): crust([mid[side, n], mid[side, n + 1], out[side, n + (n == 0)]], SCORCH, .05, .015)
        else:
            t = R(.35, .65); m = [mid[side, n][k] * t + mid[side, n + 1][k] * (1 - t) for k in (0, 1)]
            if n % 2: crust([mid[side, n], mid[side, n + 1], out[side, n + 1], out[side, n]], SCORCH, R(-.02, .08), R(.0, .025))
            else: crust([mid[side, n], m, out[side, n]], SCORCH, R(-.02, .08), R(.0, .02)); crust([m, mid[side, n + 1], out[side, n + 1], out[side, n]], SCORCH, R(-.02, .06), R(.0, .02))
for w, z, c in ((1.9, .016, "8a1a04"), (1.15, .024, "ff5a14"), (.42, .032, "ffd060")):
    shine.append(strip([(x, y, z) for x, y, _ in path], [p[2] * w for p in path], light("kor" + c, c)))
for a, l, x, y in ((1.9, .4, -.36, .22), (-1.4, .42, .02, -.22), (1.2, .36, .36, .26), (-2.0, .3, -.66, -.26), (-1.1, .34, .64, -.22)): # Kılcal kollar.
    pts = [V(x + math.cos(a + s) * l * t, y + math.sin(a + s) * l * t, z) for t, s, z in ((0, 0, .105), (.35, .3, .1), (.65, -.15, .09), (1, .1, .07))]
    shine.append(strip(pts, [.03, .024, .018, .004], light("korff5a14", "ff5a14")))
o += turn(skull(1.15), (-.5, -.56, .07), (.15, .25, .5)) # Yüzü ateşe dönük değil: sürünerek uzaklaşıyordu.
spine = [V(-.36 + k * .085, -.46 + k * .035 + (k % 2) * .008, .1) for k in range(5)]
o += [put(orb(.03, BONE, 1, 0), p) for p in spine]
for k, p in enumerate(spine[:4]):
    for s in (-1, 1): d = V(.35, s, 0).normalized(); o.append(tube([(p, .013), (p + d * .09 + V(0, 0, .07 - k * .006), .014), (p + d * .17 + V(0, 0, .03), .007)], BONE if (k + s) % 3 else CHAR, 4))
o += [bone((-.36, -.62, .09), (-.58, -.8, .07), .017), bone((-.58, -.8, .07), (-.8, -.78, .06), .014)] + [bone((-.81, -.78, .055), (-.9, -.8 + k * .035, .03), .007) for k in (-1, 0, 1)]
o += [bone((.3, -.5, .07), (.58, -.62, .06), .02, CHAR), bone((.36, -.62, .06), (.14, -.8, .05), .02)]
o += turn([put(lathe([(.09, 0), (.1, .03), (.075, .05)], IRON, 6, 0), (0, 0, 0)), put(lathe([(.1, 0), (.06, .06), (.015, .09)], IRON, 6, 0), (.03, 0, .2), (0, .3, 0))] + [tube([(V(math.cos(a) * .07, math.sin(a) * .07, .04), .009), (V(math.cos(a) * .09 + .02, math.sin(a) * .09, .12), .009), (V(math.cos(a) * .07 + .03, math.sin(a) * .07, .21), .009)], IRON, 3) for a in (0, 1.6, 3.1, 4.7)], (.62, .62, .13), (1.3, 0, .7), 1.1) # Yağı çatlağı besleyen fener.
o += [put(blob(.16, HOLLOW, 9, .4, .006, 1.4), (.5, .5, .092), (0, 0, .8))]
add("catlak", shine, *o)
def tongue(x, y, h, w, c, seed, twist=.13):
    pts = [(0, .75), (.14, 1.0), (.32, .82), (.62, .5), (1, .0)]
    return tube([(V(x + math.sin(t * 2.9 + seed) * twist * t * h, y + math.cos(t * 2.6 + seed * 1.7) * twist * t * h, t * h), max(w * r, .003)) for t, r in pts], light("alev" + c, c), 4)
o = []
for n, (x, y, w) in enumerate(path[1:-1]): # Uçta koyu, dipte ak: kısa ve geniş iç katman her yönden görünür.
    h = (1.0, 1.24, 1.35, 1.12, .9)[n]
    o += [tongue(x, y, h, .125, "d8300a", n * 1.3), tongue(x + .02, y, h * .66, .145, "ff7a1a", n * 1.3 + .5), tongue(x, y, h * .36, .165, "ffd050", n * 1.3 + 1.1)]
for n, ((x0, y0, _), (x1, y1, _)) in enumerate(zip(path, path[1:])):
    h = (.4, .62, .7, .74, .6, .36)[n]; o += [tongue((x0 + x1) / 2, (y0 + y1) / 2, h, .08, "ff7a1a" if n % 2 else "d8300a", n * 2.1 + .7), tongue((x0 + x1) / 2 + .03, (y0 + y1) / 2, h * .5, .095, "ffd050", n * 1.9)][:1 if n in (0, 5) else 2]
for n in range(6):
    p, r = V(R(-.7, .7), R(-.25, .25), R(.85, 1.36)), R(.016, .026); o.append(tube([(p, .002), (p + V(.01, 0, r * 1.4), r), (p + V(.03, 0, r * 4), .002)], light("alevffd050", "ffd050"), 3))
for x in o: # Hiçbir köşe yerin altına inmesin: kod boyu z=0'dan uzatır.
    for v in x.data.vertices: v.co.z = max(v.co.z, 0)
join(o, "alev")

# --- Çan darağacı: kiriş Y boyunca, çan X yönünde sallanır.
o = [put(block((.2, 2.62, .21), WOOD, .014, 2, .025), (0, 0, 2.95), (.012, 0, 0))]
for s in (-1, 1):
    o += [put(block((.2, .2, 1.5), WOOD, .014, 1, .025, taper=.04), (0, s * 1.15, .85)), put(block((.185, .19, 1.3), WOOD, .014, 0, .025), (R(-.012, .012), s * 1.15, 2.2), (0, 0, R(-.05, .05)))]
    o += [put(stand((.62, .44, .17), STONE, .02, .03), (0, s * 1.15, .085), (0, 0, R(-.06, .06))), put(stand((.4, .34, .12), STONE, .014, .025), (.01, s * 1.15, .22), (0, 0, R(-.15, .15)))]
    o += [put(solid((.12, .1, .72), WOOD, .01, .015), (0, s * .9, 2.66), (s * -.8, 0, 0)), put(solid((.225, .225, .05), IRON, .004, .008), (0, s * 1.15, 2.72)), put(solid((.225, .04, .32), IRON, .004), (0, s * 1.25, 2.9))]
    for x in (-1, 1): o.append(put(solid((.09, .1, .6), WOOD, .01, .012), (x * .2, s * 1.15, .42), (0, x * -.55, 0)))
o += [put(ring(.135, .024, ROPE, 7, 3, (1, 1, 1.3)), (0, -1.15, z), (R(-.1, .1), R(-.1, .1), 0)) for z in (1.36, 1.43, 1.5, 1.57)] + [tube([(V(.1, -1.27, 1.42), .02), (V(.13, -1.32, 1.3), .02), (V(.1, -1.31, 1.14), .008)], ROPE, 4)] # Çatlayan direk iple sarılmış.
for y in (-.21, .21): o += [put(solid((.25, .07, .26), IRON, .004, .01), (0, y, 2.95)), put(lathe([(.03, 0), (.02, .02)], IRON, 6, 0), (.125, y, 2.98), (0, math.pi / 2, 0)), put(lathe([(.03, 0), (.02, .02)], IRON, 6, 0), (-.125, y, 2.98), (0, -math.pi / 2, 0))]
for y, w in ((.56, .05), (.67, .035), (-.6, .06)): o.append(put(solid((.214, w, .222), BURN, .003), (0, y, 2.952))) # Eski iplerin yaktığı oyuklar.
for y, l in ((.56, .42), (-.6, .26)): # Kesilmiş iki ip: asılan çan değildi.
    o.append(put(ring(.142, .02, ROPE, 8, 4, (1, 1, 1.0)), (0, y, 2.95), (math.pi / 2, 0, 0))); o.append(tube([(V(.02, y, 2.84), .02), (V(.03, y + .01, 2.84 - l * .6), .021), (V(.01, y, 2.84 - l), .027), (V(.02, y, 2.8 - l), .012)], ROPE, 5))
o += turn([plate([(-.13, -.17), (.05, -.18), (.13, -.1), (.13, .18), (-.12, .17)], .008, PAPER)] + [put(solid((w, .012, .004), BURN, 0), (x, y, .01)) for w, x, y in ((.16, 0, .11), (.2, 0, .05), (.17, -.015, 0), (.19, 0, -.05))] + [put(orb(.014, IRON, 1, 0), (0, .15, .012))], (.0, -1.262, 1.86), (1.5, 0, .06)) # Direğe çivili kayıp ulak ilanı.
for n in range(7): o.append(put(solid((.012, .012, .1), PAPER, 0), (-.103, -1.21 + n * .02, 1.9), (.5 if n in (4,) else 0, 0, 0)))
add("can_direk", (), *o)
o = [put(ring(.15, .028, IRON, 8, 4), (0, 0, 2.93), (math.pi / 2, 0, 0))]
z = 2.74
for k in range(8): o.append(put(ring(.06, .018, IRON, 6, 3, (1, 1.62, 1)), (0, 0, z), (math.pi / 2, 0, 0) if k % 2 else (math.pi / 2, 0, math.pi / 2))); z -= .152
o += [put(ring(.085, .032, BELL, 7, 4), (0, 0, 1.47), (math.pi / 2, 0, 0)), put(ring(.07, .026, BELL, 7, 4), (0, 0, 1.46), (math.pi / 2, 0, math.pi / 2))]
prof = [(.44, .585), (.475, .6), (.47, .66), (.41, .74), (.36, .82), (.365, .84), (.335, .87), (.29, 1.0), (.262, 1.15), (.268, 1.17), (.24, 1.2), (.19, 1.3), (.09, 1.38)]
b = lathe(prof, BELL, 14, .004)
for v in b.data.vertices: # Ağızdan kopan parça ve ezik.
    a = math.atan2(v.co.y, v.co.x)
    if abs(a + 1.35) < .3 and v.co.z < .63: v.co.z += .085; v.co.x *= .97; v.co.y *= .97
    if abs(a - 2.4) < .5 and v.co.z < .8: v.co.x *= .93; v.co.y *= .93
o += [b, put(lathe([(.41, 0), (.4, .006)], HOLLOW, 12, 0), (0, 0, .578))]
def hug(points, w): # Çanın yüzüne yapışan çatlak: (açı, z).
    def rad(z):
        for (r0, z0), (r1, z1) in zip(prof, prof[1:]):
            if z0 <= z <= z1: return r0 + (r1 - r0) * (z - z0) / max(z1 - z0, 1e-4)
        return .3
    bm = bmesh.new(); rows = []
    for n, (a, z) in enumerate(points):
        rr_ = rad(z) + .007; h = w * (1 - n / (len(points) - .6)) / rr_
        rows.append([bm.verts.new((math.cos(a + s * h) * rr_, math.sin(a + s * h) * rr_, z)) for s in (-1, 1)])
    for p, q in zip(rows, rows[1:]): bm.faces.new((p[0], p[1], q[1], q[0]))
    m = make(bm, HOLLOW)
    for f in m.data.polygons:
        if f.normal.dot(V(f.center.x, f.center.y, 0)) < 0: m.data.flip_normals(); break
    return m
o += [hug([(-1.38, .66), (-1.3, .75), (-1.46, .85), (-1.34, .95), (-1.5, 1.05), (-1.4, 1.17)], .034), hug([(-1.4, .86), (-1.12, .92), (-1.0, 1.02)], .018), hug([(1.9, .6), (2.0, .72), (1.86, .83), (2.0, .96)], .026)]
for k in range(8): # Yazı kuşağı: her bölüm bir posta yolu; biri kazınmış.
    a = math.tau * k / 8 + .3
    if k != 5: o.append(put(plate([(-.035, 0), (0, -.045), (.035, 0), (0, .045)], .012, BELL), (math.cos(a) * .318, math.sin(a) * .318, .93), (math.pi / 2 - .3, 0, a + math.pi / 2)))
o += [tube([(V(0, 0, .75), .025), (V(.01, 0, .56), .025)], IRON, 5), put(orb(.125, CLOTH, 2, .018, 6, (1, 1, 1.05)), (.01, 0, .53)), put(ring(.115, .02, ROPE, 8, 3), (.01, 0, .575)), 
      tube([(V(.02, -.1, .5), .03), (V(.05, -.16, .42), .045), (V(.03, -.18, .32), .01)], CLOTH, 4)] # Tokmak bezle sarılı: ölüler uyanmasın diye.
add("can", (), *o, at=(0, 0, 2.9))

# --- Merdiven: ön -Y yüksek, arkaya doğru karanlığa iner.
o, shine = [put(solid((1.6, 1.74, .03), HOLLOW, 0), (0, .09, .015))], []
for n in range(5): # Her basamak kırık: iki ya da üç parça, kopan köşe.
    y, z, w, m = -.7 + n * .3, .235 - n * .046, .66 - n * .035, DIM[n]; cut = (-.18, .22, -.05, .28, 0)[n]; d = .148
    chip = (.1, .02, .16, .05, .02)[n]
    a = [(-w, -d), (cut - .015, -d + R(0, .03)), (cut + R(-.05, .02), d), (-w, d)]; b = [(cut + .02, -d + R(0, .02)), (w - chip * 1.4, -d), (w - chip * .5, -d + chip), (w, -d + chip * 1.3), (w, d), (cut + .04, d)]
    for k, q in enumerate((a, b)): o.append(put(plate(q, .07, m, .018, .006), (0, y, z - .07 - k * .008), (R(-.03, .03), R(-.03, .03) + (.06 if n == 2 and k else 0), 0)))
    o.append(put(solid((w * 2 - .06, .05, z - .02), DIM[min(n + (n > 0), 4)], .004), (0, y - d + (.03 if n == 0 else .05), (z - .03) / 2)))
for s in (-1, 1): # Yan duvarlar: sıra sıra taş, sağdaki yıkık.
    y = -.88
    for k, l in enumerate((.42, .5, .4, .46) if s < 0 else (.5, .38, .48, .42)):
        h = (.34, .5, .58, .62)[k] if s < 0 else (.44, .3, .54, .62)[k]
        o.append(put(stand((.21, l - .015, h * .55), STONE, .012, .025), (s * .775, y + l / 2, h * .275), (0, 0, R(-.03, .03)))); o.append(put(stand((.25, l - .02, h * .45), STONE, .014, .028), (s * .78, y + l / 2 + R(-.01, .01), h * .775), (R(-.03, .03), R(-.03, .03), R(-.05, .05)))); y += l
o += [put(stand((.2, .17, .15), STONE, .02, .03), p, r) for p, r in (((.68, -.86, .3), (.4, .3, .5)), ((.42, -.3, .24), (.3, .5, .9)), ((-.86, -1.0, .06), (0, .2, .3)))]
for s in (-1, 1): # Kapı kemeri.
    z = .5
    for k, h in enumerate((.3, .27, .24)): o.append(put(stand((R(.24, .29), R(.27, .31), h - .012), STONE, .014, .028), (s * .72 + R(-.012, .012), .8, z + h / 2), (0, 0, R(-.05, .05)))); z += h
    o.append(put(solid((.34, .36, .09), DIM[0], .01, .02), (s * .72, .8, z + .045)))
for k in range(7):
    a = math.pi * (k + .5) / 7; top = k == 3
    if k == 5: continue # Düşen kemer taşı aşağıda, basamağın üstünde yatıyor.
    o.append(put(stand((.25 if not top else .27, .3 if not top else .38, .27 if not top else .36), STONE if not top else DIM[0], .014, .028), (math.cos(a) * .66, .8, 1.38 + math.sin(a) * .4), (0, math.pi / 2 - a, 0)))
arch = [(-.6, 0), (.6, 0), (.6, 1.4)] + [(math.cos(a) * .58, 1.4 + math.sin(a) * .34) for a in [math.pi * k / 8 for k in range(9)]] + [(-.6, 1.4)]
o.append(put(plate(arch, .04, HOLLOW), (0, .93, .02), (math.pi / 2, 0, 0)))
for n in range(3): o.append(put(solid((1.02 - n * .12, .02, .03), DIM[3 + (n > 0)], .004), (0, .87 + n * .006, .1 + n * .13))) # Karanlıkta seçilen alt basamaklar.
rune = [[(0, .1), (0, -.09)], [(-.075, -.01), (0, -.095), (.075, -.01)]]
for line in rune: shine.append(put(strip([V(x, y, 0) for x, y in line], .034, light("run", "8fd8ff")), (0, .598, 1.79), (math.pi / 2 - .3, 0, 0)))
for line in ([(-.12, -.16), (-.12, .03)], [(-.2, -.045), (-.12, .055), (-.04, -.045)]): o.append(put(strip([V(x, y, 0) for x, y in line], .034, CHALK), (-.18, -.7, .243))) # Önceki ulağın tebeşir oku.
for k in range(3): o.append(put(strip([V(0, -.05, 0), V(.008, .05, 0)], .018, CHALK), (.16 + k * .045, -.72, .243))) # Üç kez indi.
for x, y, z, h, r, on in ((-.8, -.66, .34, .16, .045, 1), (-.8, -.3, .5, .12, .045, 1), (.8, -.62, .44, .2, .045, 1), (.79, .32, .55, .13, .045, 1), (.45, -.74, .235, .1, .04, 1), (-.44, .16, .11, .06, .04, 0)):
    o.append(put(lathe([(r * 1.8, 0), (r, .025), (r, h), (r * .5, h - .01)], WAX, 6, .004), (x, y, z))); o.append(put(solid((.008, .008, .03), BURN, 0), (x, y, z + h + .005)))
    if on: shine.append(put(lathe([(.008, 0), (.024, .03), (.002, .1)], FIRE, 5, 0), (x, y, z + h + .012)))
rope = [(.6, .67, .95), (.5, .6, .55), (.4, .56, .22), (.26, .6, .13), (.12, .74, .11), (.03, .9, .08)] # İnenin ipi: ucu karanlıkta.
o += [tube([(V(*p), .02) for p in rope], ROPE, 5)] + [put(ring(.19, .022, ROPE, 8, 3), (.72, .8, z), (R(-.1, .1), R(-.1, .1), 0)) for z in (.92, .97, 1.02)]
add("merdiven", shine, *o)

bake(list(parts.values()), "tuzak", 1024, 4 if FAST else 24)
parts["alev"] = bpy.data.objects["alev"]; lit["alev"] = (None, None)
for name, (l, at) in lit.items():
    if l: parts[name] = join([parts[name], l], name)
    if at: pivot(parts[name], at)
    c = [parts[name].matrix_world @ v.co for v in parts[name].data.vertices]
    print(name, sum(len(p.vertices) - 2 for p in parts[name].data.polygons), [(round(min(p[k] for p in c), 2), round(max(p[k] for p in c), 2)) for k in range(3)])
export(list(parts.values()), "assets/models/MDL_036.glb", 9000)
