"""MDL_091 Kül Ocağı ve Saat Kulesi takımı. Tek atlas (pirinc_renk 2048, pirinc_kabartma 1024). Boyalar ve hikâye: pirinc.py.
Karolar 4x4 ortak köşe deseninde (MDL_024 ile aynı); kadran_0..15 aynı desenin camdan hâlidir (MAP_021, boyası kadran.gdshader)."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from pirinc import *
import pirinc
FAST = "--hizli" in sys.argv
random.seed(911)

# ================= Zemin: bazalt döşeme, tuğla, pirinç kapak, altında kor yanan ızgara, taşa gömülü çark
rows = lambda *cuts: [(a, j / len(cuts), b, (j + 1) / len(cuts)) for j, c in enumerate(cuts) for a, b in zip((0, *c), (*c, 1))]
LAY = [("tas", [(0, 0, .55, .42), (.55, 0, 1, .55), (0, .42, .55, 1), (.55, .55, 1, 1)]), ("tas", rows((.4,), (.62,))), ("izgara", 0), ("plaka", 2),
    ("tas", [(0, 0, .62, .6), (.62, 0, 1, .6), (0, .6, 1, 1)]), ("cark", 0), ("tas", rows((.3, .68), (.5,), (.36, .7))), ("tugla", 0),
    ("plaka", 1), ("tas", [(0, 0, .3, 1), (.3, 0, 1, .34), (.3, .34, .7, 1), (.7, .34, 1, 1)]), ("tugla", 1), ("tas", rows((.5,), (.34, .72), (.6,))),
    ("tas", [(0, 0, .46, .5), (.46, 0, 1, .32), (0, .5, .46, 1), (.46, .32, 1, 1)]), ("izgara", 1), ("yarik", 0), ("plaka", 3)]
def frame_(q): at = lambda u, v: (q[0].lerp(q[1], u)).lerp(q[3].lerp(q[2], u), v); return at, lambda *uv: [tuple(at(*p)) for p in uv]
def quad_of(vx, vz): return [corner(0, 1, vx, vz), corner(1, 1, vx, vz), corner(1, 0, vx, vz), corner(0, 0, vx, vz)]
def floor_tile(n, vx, vz, ad="zemin", lay_=None):
    q = quad_of(vx, vz); at, P = frame_(q); kind, a = lay_ or LAY[n]; c = at(.5, .5); hot = None
    objs = [put(apron(slab([tuple(p) for p in q], R(.5, .8), DIP, .004, .22), (*q[0].lerp(q[2], .5), 0)), (0, 0, -.17), (0, 0, 0), (1.05, 1.05, 1))]
    def lay(o, sink=0.0, tilt=.014):
        t = (R(-tilt, tilt), R(-tilt, tilt)); z = R(-.024, .006) - sink
        for v in o.data.vertices: v.co.z += z + v.co.x * t[0] + v.co.y * t[1]
        objs.append(o)
    if kind == "tas":
        for r in a: lay(flag(P((r[0], r[1]), (r[2], r[1]), (r[2], r[3]), (r[0], r[3])), FLOOR, chip=.4, gap=.012))
    elif kind == "tugla":
        o = flag(P((0, 0), (1, 0), (1, 1), (0, 1)), HOT if a else BRICK, chip=.2, gap=.012); lay(o, .01)
        if a: hot = ((c.x, c.y, .2), .10)
    elif kind == "izgara": # Altı kor: ocağın soluğu buradan çıkar; mektubun biri düşerken takılmış
        k = .13; inner = [at(k, k), at(1 - k, k), at(1 - k, 1 - k), at(k, 1 - k)]; objs.append(put(patch(inner, VOID if lay_ else EMBER, .05, 4), (0, 0, -.16)))
        if lay_: objs += gear(.56, 12, .05, BRASS, .7, 4, .24, .16, (c.x - .16, c.y + .1, -.15)) + gear(.3, 8, .05, COPPER, .6, 0, .3, .2, (c.x + .5, c.y - .42, -.15)) # Kulede ızgaranın altında kor değil, saatin çarkları vardır
        for r in ([(0, 0), (1, 0), (1 - k, k), (k, k)], [(1, 0), (1, 1), (1 - k, 1 - k), (1 - k, k)], [(1, 1), (0, 1), (k, 1 - k), (1 - k, 1 - k)], [(0, 1), (0, 0), (k, k), (k, 1 - k)]): lay(flag(P(*r), IRON if a else FLOOR, .16, .008, .8, .1, .02), 0, .004)
        d = (q[1] - q[0]).angle_signed(V((1, 0))) if (q[1] - q[0]).length else 0
        for j in range(7): p, r = at(k + (1 - 2 * k) * (j + .5) / 7, k - .01), at(k + (1 - 2 * k) * (j + .5) / 7, 1.01 - k); objs.append(beam((*p, -.035), (*r, -.035), .055, .05, "IRON", 0, 0, 0))
        for v in (.36, .66): p, r = at(k - .01, v), at(1.01 - k, v); objs.append(beam((*p, -.055), (*r, -.055), .06, .04, "RUST", 0, 0, 0))
        if a: p = at(.4, .55); objs += letter((p.x, p.y, .012), (.5, .25, .4), 1.1, BURN)
        hot = None if lay_ else ((c.x, c.y, -.02), .55)
    elif kind == "plaka":
        if a == 2: # İki pirinç levha, arasında dakika çizgisi
            lay(flag(P((0, 0), (.46, 0), (.46, 1), (0, 1)), IRON, .1, .008, .9, .1, .015), 0, .005); lay(flag(P((.54, 0), (1, 0), (1, 1), (.54, 1)), IRON, .1, .008, .9, .1, .015), 0, .005); lay(flag(P((.46, 0), (.54, 0), (.54, 1), (.46, 1)), BRASS, .1, .006, .9, 0, .01), .005, 0)
            for j in range(6): p = at(.5, (j + .5) / 6); objs.append(put(block((.1, .02, .012), GOLD, 0, 0, 0), (p.x, p.y, -.004)))
        elif a == 1: # Bakım kapağı: kulpu parlak, sık açılır
            for r in rows((.5,), (.5,)): lay(flag(P((r[0], r[1]), (r[2], r[1]), (r[2], r[3]), (r[0], r[3])), FLOOR, chip=.2, gap=.012))
            objs += [put(lathe([(.62, -.06), (.62, .012), (.58, .024), (.5, .018), (.49, .008)], BRASS, 16, 0), (*c, 0)), carve(put(lathe([(.47, -.03), (.47, .014), (.1, .016)], IRON, 14, 0), (*c, 0)), SEAL, (*c, 0), (.9, 0, 0), (0, .9, 0), (0, 0, 1)), link((c.x, c.y - .2, .03), (1, 0, 0), (0, 1, .15), .2, .12, .016, GOLD, 7)]
        else:
            o = flag(P((0, 0), (1, 0), (1, 1), (0, 1)), IRON, .1, .01, .9, .1, .02); lay(o, 0, .006); carve(o, ROUTES, (*c, 0), (1.5, 0, 0), (0, 1.5, 0), (0, 0, 1)) # Eski teslimat haritası levhası: ocağa dökülmemiş son şey
        if a != 1:
            for u, v in ((.08, .1), (.92, .1), (.92, .9), (.08, .9)): p = at(u, v); objs.append(rivet((p.x, p.y, -.004), .026))
    elif kind == "cark": # Taşa gömülü çark: yarısı dışarıda, dişinde ezilmiş zarf
        for r in rows((.5,), (.5,)): lay(flag(P((r[0], r[1]), (r[2], r[1]), (r[2], r[3]), (r[0], r[3])), FLOOR, chip=.5, gap=.012), .03)
        objs += gear(.74, 11, .06, BRASS, .74, 5, .22, .12, (c.x, c.y, -.032), (0, 0, .2)) + sheet_((c.x + .5, c.y + .42, .025), (.05, .1, .7), 1.0, BURN)
    elif kind == "yarik": # Basınçtan çatlamış döşeme: altındaki hat kızgın
        for r in ([(0, 0), (.42, 0), (.3, .45), (.46, 1), (0, 1)], [(.5, 0), (1, 0), (1, .55), (.44, .48)], [(.44, .52), (1, .59), (1, 1), (.56, 1)]): lay(flag(P(*r), FLOOR, gap=.012))
        objs.append(put(patch([at(.25, .02), at(.62, .02), at(.62, .98), at(.25, .98)], VOID if lay_ else EMBER, 0, 2), (0, 0, -.07))); hot = None if lay_ else ((*at(.43, .5), .05), .22)
    elif kind == "dakika": # Taşa gömülü dakika yolu: her karo beş dakika, altıncı çentik hep silik
        for r in rows((.42,), (.42,)): lay(flag(P((r[0], r[1]), (r[2], r[1]), (r[2], r[3]), (r[0], r[3])), FLOOR, chip=.3, gap=.012))
        objs += [put(lathe([(.72, -.05), (.72, .006), (.70, .012), (.63, .012), (.61, .006), (.61, -.05)], BRASS, 24, 0), (*c, 0)), carve(put(lathe([(.5, -.05), (.5, .004), (.05, .008)], ENAMEL, 20, 0), (*c, 0)), KADRAN, (*c, 0), (1.0, 0, 0), (0, 1.0, 0), (0, 0, 1))]
    if n in (4, 11, 7): p = at(R(.25, .75), R(.25, .75)); objs.append(ashfall(p.x, p.y, .45, .32, .03, -.012))
    if n == 6: p = at(.4, .6); objs += letter((p.x, p.y, .006), (.02, .02, 2.0), 1.0) # Kaçan tek zarf
    if n == 12: p = at(.6, .4); objs += [pebble((p.x + R(-.4, .4), p.y + R(-.3, .3), .0), R(.02, .045), COAL) for _ in range(5)]
    add(f"{ad}_{n}", *objs, sicak=hot)
for vz in range(4):
    for vx in range(4): floor_tile(vz * 4 + vx, vx, vz)
# saat_5 ve saat_8: çarklı ve kapaklı karonun düz eşi, desen her sekiz metrede bir yinelenmesin (gorunum.json `zemin_es`).
# Kulenin kendi karoları: korlu karoların yerine geçer (gorunum.json `zemin`): ocak kızıl, kule pirinçtir
for n, k in ((2, ("izgara", 0)), (10, ("dakika", 0)), (13, ("izgara", 1)), (14, ("yarik", 0)), (5, ("tas", [(0, 0, .5, .44), (.5, 0, 1, .6), (0, .44, .5, 1), (.5, .6, 1, 1)])), (8, ("tas", [(0, 0, .38, .55), (.38, 0, 1, .48), (0, .55, .38, 1), (.38, .48, 1, 1)]))): floor_tile(n, n % 4, n // 4, "saat", k)
# Camdan kadran karosu: üstü dümdüz (deseni gölgelendirici verir), derz ince; kırık kenarın kalınlığı altında kalır
def glass_tile(n, vx, vz):
    q = quad_of(vx, vz); c = sum(q, V((0, 0))) / 4; bm = bmesh.new(); edge = []
    for k in range(4):
        a, b = q[k], q[(k + 1) % 4]
        for t in (0, .5): p = a.lerp(b, t); edge.append(p if t == 0 else p)
    def ring(pull, z, w=0.0): return [bm.verts.new((*(p + (c - p).normalized() * (pull + (R(0, w)))), z - R(0, w) * .5)) for p in edge]
    rs = [ring(.022, 0), ring(.004, -.03), ring(.03, -.2, .05), ring(.2, -.34, .16)]; top = bm.verts.new((*c, 0)); m = len(edge)
    for k in range(m): bm.faces.new((top, rs[0][k], rs[0][(k + 1) % m]))
    for a, b in zip(rs, rs[1:]):
        for k in range(m): bm.faces.new((a[k], b[k], b[(k + 1) % m], a[(k + 1) % m]))
    bm.normal_update(); bm.faces.ensure_lookup_table()
    if bm.faces[0].normal.z < 0: bmesh.ops.reverse_faces(bm, faces=bm.faces)
    return shell(bm, GLASS, 30)
KAD = {f"kadran_{vz * 4 + vx}": glass_tile(vz * 4 + vx, vx, vz) for vz in range(4) for vx in range(4)}

# ================= Baca sütunu: tuğla gövde, pirinç bilezik, yanından çıkan bakır hat; yüzünde duran saat
random.seed(912)
def shaft(h, cut=False):
    o = [put(block((1.24, 1.24, .2), STONE, .025, 1, .03), (0, 0, .08)), put(block((1.0, 1.0, .16), IRON, .004, 0, .02), (0, 0, .25)), brickbox(0, 0, .3, h, .78, .78, None, .06, 2)]
    o += [put(block((.86 - z * .012, .86 - z * .012, .09), BRASS, .002, 0, .015), (0, 0, z)) for z in ((.62,) if cut else (.62, 2.42))]
    return o + [rivet((s * .28, -.44, .62), .022) for s in (-1, 0, 1)]
add("sutun", shaft(2.62), put(block((1.06, 1.06, .16), STONE, .02, 0, .03), (0, 0, 2.7)), put(block((1.22, 1.22, .14), IRON, .004, 0, .02), (0, 0, 2.85)), clock((0, -.41, 1.62), .29), vent(0, -.40, .74, .3, .26, 3), pipe(bend((.52, .1, .15), (.52, .1, 2.2), (.36, .1, 2.2), .14), .06, None, (0, 1)), wheel((.52, -.06, 1.15), .12), pipe([(.52, .1, 1.15), (.52, -.05, 1.15)], .035), ashfall(-.38, -.42, .36, .26, .1, .15), coals(4, -.35, -.5, .19, .12), sicak=((0, -.62, .9), .55))
k = brickbox(0, 0, .3, 1.34, .78, .78, None, .02, 3)
for v in k.data.vertices:
    if v.co.z > 1.2: v.co.z += .5 * noise.noise(V((v.co.x * 2.4, v.co.y * 2.4, 3))) - .12 * v.co.x
add("sutun_kirik", shaft(.62, True)[:2], k, put(block((.86, .86, .09), BRASS, .002, 0, .015), (0, 0, .62)), vent(0, -.40, .74, .3, .26, 3), pipe([(.52, .1, .15), (.52, .1, .8), (.56, .06, 1.12), (.72, -.02, 1.3)], .06, None, (1,)), clock((-.42, -.62, .16), .29, (.5, -.28, .4)), [put(block((.32, .15, .12), BRICK, .01, 0, .015), p, (R(-.3, .3), R(-.3, .3), R(0, 3))) for p in ((.3, -.72, .1), (.62, -.5, .06), (-.74, .1, .06), (-.1, .06, 1.3))], ashfall(.2, .1, .3, .3, .16, 1.12), coals(3, .1, -.7, .05, .3), sicak=((0, -.62, .9), .5))

# ================= Fener: gazı ocaktan gelir. Kolu +X, alevi (0.62, 0, 2.14). Direkteki gösterge kırmızıda.
lampbox = [lathe([(.05, -.24), (.15, -.2), (.16, -.16), (.13, -.14)], BRASS, 8, 0), lathe([(.17, .2), (.18, .22), (.1, .33), (.11, .36), (.04, .42)], COPPER, 8, 0)] + [tube([(V((math.cos(a) * .13, math.sin(a) * .13, -.15)), .010), (V((math.cos(a) * .165, math.sin(a) * .165, .21)), .010)], IRON, 3) for a in [math.tau * k / 6 for k in range(6)]]
add("fener", put(block((.46, .46, .16), STONE, .015, 0, .03), (0, 0, .06)), lathe([(.16, .13), (.14, .2), (.07, .28), (.055, .9), (.08, .94), (.08, 1.0), (.05, 1.05), (.042, 2.42), (.07, 2.46), (.02, 2.56)], IRON, 8, 0), pipe(bend((.02, 0, 2.3), (.62, 0, 2.62), (.62, 0, 2.5), .16, 3), .028, BRASS), tube([(V((.05, 0, 1.98)), .016), (V((.3, 0, 2.2)), .014), (V((.36, 0, 2.44)), .014)], IRON, 4), clock((0, -.09, 1.38), .1, (1.57, 0, 0), None, OLCEK, 10), move(lampbox, (.62, 0, 2.14)), flame((.62, 0, 2.12), .9), ashfall(-.12, -.18, .22, .16, .05, .12), sicak=((.62, 0, 2.14), .55))

# ================= Mumlar: yakılan her mektup için bir mum. Cep saati duranın, kâsedeki kül adı okunamayanlarındır.
bowl = put(lathe([(.10, 0), (.17, .05), (.2, .11), (.18, .11), (.12, .05)], BRASS, 10, 0), (-.2, -.02, .02)); random.seed(913)
CAN = ((.12, .1, .2, .05), (.26, -.06, .13, .045), (.02, -.17, .1, .05), (-.02, .16, .13, .045))
add("mumlar", [candle(x, y, h, r) for x, y, h, r in CAN], [flame((x, y, h + .07), .52) for x, y, h, r in CAN], bowl, ashfall(-.2, -.02, .15, .15, .05, .08), clock((.3, .2, .05), .09, (.35, .1, .4), GOLD), letter((-.12, -.3, .012), (0, .04, .3)), sheet_((.24, -.28, .01), (0, 0, 1.2), 1, BURN), [spill((x, y, .008), .06) for x, y in ((.12, .02), (.2, -.16))], sicak=((.1, 0, .32), .3))

# ================= Moloz
random.seed(914)
def bricks(n, w, z=.05): return [put(block((.3, .15, .11), BRICK if k % 3 else HOT, .012, 0, .018), (R(-w, w), R(-w, w), z), (R(-.35, .35), R(-.35, .35), R(0, 3))) for k in range(n)]
add("moloz_0", bricks(5, .34), coals(5, 0, 0, .03, .42), ashfall(0, 0, .5, .4, .05))
add("moloz_1", heap(0, 0, .42, .34, .14, 6, CHAR, .7), coals(4, .1, .1, .04, .4), sicak=((0, -.1, .2), .15)) # Yarısı yanmış yığın
add("moloz_2", gear(.3, 9, .06, BRASS, .62, 4, .3, .2, (.1, .05, .02), (.14, .1, 0)), gear(.17, 7, .05, COPPER, .5, 0, .4, .2, (-.3, -.18, .02), (-.2, .15, 0)), tube([(V((-.35, .2, .04)), .02), (V((.05, .3, .05)), .02), (V((.16, .26, .16)), .015)], IRON, 5), stones(3, 0, 0, .03, .4), ashfall(.05, 0, .4, .3, .03))
add("moloz_3", pipe([(-.42, -.1, .09), (.05, .06, .08), (.3, .15, .16)], .085, COPPER, (1,)), stones(4, 0, 0, .04, .42), bricks(2, .35), ashfall(-.1, .1, .4, .34, .05))
add("moloz_4", chunk(-.1, .05, .1, (.5, .42, .28)), chunk(.3, -.2, .06, (.3, .26, .18)), [put(block((.2 + .06 * k, .14, .012), GLASS, 0, 0, 0), (R(-.4, .4), R(-.4, .3), .03 + .02 * k), (R(-.3, .3), R(-.3, .3), R(0, 3))) for k in range(4)], stones(3, 0, 0, .03, .45))

# ================= Duvarlar (2x2 karo): 0 fırın duvarı · 1 okunmayanlar dolabı (yüzü +Z) · 2 açık çark kutusu (yüzü +Z) · 3 kazan
random.seed(915)
def plinth(h=.16): return put(block((1.98, 1.98, h), STONE, .015, 0, .03), (0, 0, h / 2 - .02))
def cap(z, s=1.96): return put(block((s, s, .13), STONE, .025, 1, .03), (0, 0, z))
arch = lambda x, y, z, r, n=5: [put(block((.13, .1, .2), BRICK, .006, 0, .012), (x + math.cos(a) * r, y, z + math.sin(a) * r), (0, math.pi / 2 - a, 0)) for a in [math.pi * (k + .5) / n for k in range(n)]]
add("duvar_0", plinth(), brickbox(0, 0, .1, 1.24, 1.78, 1.78, None, .02, 2), cap(1.3), [vent(x, -.90, .34, .4, .34, 4) for x in (-.45, .45)], [arch(x, -.90, .72, .3) for x in (-.45, .45)], move(vent(0, -.90, .34, .4, .34, 4), (0, 0, 0), (0, 0, 1.57)), pipe(bend((-.96, -.5, 1.42), (.3, -.5, 1.42), (.3, .96, 1.42), .2), .09, None, (1, 4)), pipe([(-.5, .96, 1.4), (-.5, .1, 1.4), (-.5, .1, 1.7)], .07, IRON, (2,)), ashfall(.6, .3, .36, .6, .12, 1.34), ashfall(-.1, .5, .3, .4, .1, 1.34), coals(5, 0, -.88, .16, .8, .06), sicak=((0, -1.25, .55), .5))
def cabinet():
    W, H, X0, Z0 = 6, 5, -.84, .22; w, h = 1.68 / W, 1.06 / H; o = [plinth(), brickbox(0, .16, .1, 1.3, 1.8, 1.5, None, 0, 1), cap(1.4, 1.92)]
    o += [quad((X0, -.62, Z0), (-X0, -.62, Z0), (-X0, -.62, Z0 + H * h), (X0, -.62, Z0 + H * h), VOID, (0, -1, 0))]
    o += [put(block((1.76, .34, .035), TX, .003, 0, 0), (0, -.78, Z0 + j * h)) for j in range(H + 1)] + [put(block((.03, .33, H * h), TZ, .002, 0, 0), (X0 + k * w, -.78, Z0 + H * h / 2)) for k in range(W + 1)]
    for j in range(H):
        for k in range(W):
            t = R(0, 1); x, z = X0 + (k + .5) * w, Z0 + j * h + .03
            if t < .62: o.append(carve(put(block((w * .72, .2, h * R(.3, .72)), PAPER if R(0, 1) > .42 else BURN, .008, 0, 0), (x, -.8, z + h * .25), (0, R(-.12, .12), 0)), BAND, (x, -.8, z + h * .25), (w, 0, 0), (0, 0, h * .3), (0, -1, 0)))
            elif t < .72: o += letter((x, -.94, z + .06), (.9, R(-.3, .3), R(-.3, .3)), .9)
    return o + [carve(put(block((.9, .05, .2), GOLD, .002, 0, .01), (0, -.96, 1.4)), BAND, (0, -.96, 1.4), (.86, 0, 0), (0, 0, .17), (0, -1, 0))] + letter((.2, -.95, .0), (0, 0, .5)) + sheet_((-.5, -.92, .16), (.1, 0, 2), 1, BURN)
add("duvar_1", cabinet(), ashfall(-.4, .3, .5, .4, .12, 1.44), heap(.4, .2, .4, .36, .26, 7, PAPER, .5, 1.44), sicak=((-.9, -1.3, .9), .22))
gb = lambda p, r, t, mat, sp=5, rot=0.0: move(gear(r, t, .09, mat, .7, sp, .24, .14, (0, 0, 0), (0, 0, rot)), p, (1.57, 0, 0))
add("duvar_2", plinth(), brickbox(0, .3, .1, 1.3, 1.84, 1.3, None, 0, 1), cap(1.38, 1.92), quad((-.88, -.38, .18), (.88, -.38, .18), (.88, -.38, 1.32), (-.88, -.38, 1.32), IRON, (0, -1, 0)), [put(block((.16, .66, 1.22), BRASS, .003, 0, .02), (s * .88, -.62, .74)) for s in (-1, 1)], [put(block((1.92, .66, .12), BRASS, .003, 0, .02), (0, -.62, z)) for z in (.19, 1.33)],
    gb((-.34, -.52, .78), .46, 14, BRASS), gb((.33, -.44, .60), .33, 10, COPPER, 4, .16), gb((.44, -.62, 1.02), .24, 8, GOLD, 4, .2), pipe([(.44, -.4, 1.02), (.44, -.86, 1.02)], .03, IRON), pipe([(-.34, -.4, .78), (-.34, -.84, .78)], .045, IRON), [rivet((s * .88, -.96, z), .024) for s in (-1, 1) for z in (.3, .75, 1.2)], carve(put(block((.5, .04, .16), GOLD, 0, 0, .008), (0, -.96, 1.33)), NUMARA, (0, -.96, 1.33), (.48, 0, 0), (0, 0, .3), (0, -1, 0)), move(gear(.62, 16, .1, BRASS, .74, 5, .2, .12), (.1, .3, 1.46), (.05, -.04, 0)), ashfall(-.6, .5, .34, .4, .1, 1.42))
def boiler():
    prof = [(.1, -.98), (.42, -.95), (.62, -.82), (.66, -.7), (.66, .7), (.62, .82), (.42, .95), (.1, .98)]; b = put(lathe(prof, IRON, 16, .004), (0, 0, .82), (0, 1.57, 0))
    return [plinth(), [brickbox(x, 0, .1, .52, .3, 1.7) for x in (-.62, 0, .62)], b, [put(lathe([(.675, -.05), (.69, -.03), (.69, .03), (.675, .05)], BRASS, 16, 0), (x, 0, .82), (0, 1.57, 0)) for x in (-.6, 0, .6)], [rivet((x, -.69 * math.cos(a), .82 + .69 * math.sin(a)), .02) for x in (-.6, 0, .6) for a in (-.3, .25, .8, 1.35)]]
add("duvar_3", boiler(), clock((-.3, -.62, 1.16), .19, (1.05, 0, 0), None, OLCEK, 14), pipe(bend((.3, 0, 1.42), (.3, 0, 1.78), (.3, .96, 1.78), .16), .085, None, (0, 4)), wheel((.3, -.12, 1.62), .16), pipe([(.3, 0, 1.62), (.3, -.1, 1.62)], .04), quad((-.96, -.5, .16), (.96, -.5, .16), (.96, -.5, .4), (-.96, -.5, .4), EMBER, (0, -1, 0)), lathe([(.12, 1.42), (.1, 1.5), (.14, 1.56), (.02, 1.66)], GOLD, 8, 0), coals(6, 0, -.8, .15, .8, .1), ashfall(-.55, .1, .34, .4, .09, 1.46), sicak=((0, -.95, .2), .5))

# ================= Ocağın ağzı: gövdesi fırın, ağzı mektup kutusu. Üstünde loncanın mührü, altında "gönderen" rafı boş.
random.seed(916)
def mouth():
    o = [put(block((1.9, 1.6, .2), STONE, .02, 1, .03), (0, .1, .08)), [brickbox(s * .7, .1, .15, 1.75, .44, 1.36, None, .03, 2) for s in (-1, 1)], brickbox(0, .5, .15, 1.75, 1.1, .5), brickbox(0, .1, 1.36, 2.06, 1.84, 1.4, None, .04, 2), put(block((1.98, 1.54, .14), IRON, .006, 0, .02), (0, .1, 2.12)), brickbox(0, .24, 2.18, 2.72, .82, .8, None, .08, 1), put(block((.96, .94, .1), BRASS, .003, 0, .02), (0, .24, 2.74))]
    o += [quad((-.5, .24, .2), (.5, .24, .2), (.5, .24, 1.4), (-.5, .24, 1.4), EMBER, (0, -1, 0)), put(patch([V((-.52, -.5)), V((.52, -.5)), V((.52, .26)), V((-.52, .26))], EMBER, .16, 4), (0, 0, .3))]
    o += [put(block((.15, .14, .24), HOT, .008, 0, .015), (math.cos(a) * .56, -.6, 1.2 + math.sin(a) * .34), (0, math.pi / 2 - a, 0)) for a in [math.pi * (k + .5) / 7 for k in range(7)]]
    o += [flame((x, y, z), s) for x, y, z, s in ((-.26, -.1, .56, 2.2), (.02, .02, .62, 2.9), (.28, -.08, .54, 2.0), (-.08, -.28, .46, 1.4), (.2, -.3, .44, 1.2))]
    o += [carve(put(lathe([(.27, -.03), (.3, 0), (.28, .03), (.1, .04)], GOLD, 16, 0), (0, -.64, 1.78), (1.57, 0, 0)), SEAL, (0, -.66, 1.78), (.54, 0, 0), (0, 0, .54), (0, -1, 0)), put(block((1.24, .24, .07), IRON, .003, 0, .012), (0, -.68, .3)), [put(block((.05, .05, .5), IRON, 0, 0, 0), (x, -.62, .52), (.0, 0, 0)) for x in (-.36, -.12, .12, .36)]]
    return o + [letter((-.1, -.72, .345), (0, 0, .3), 1, BURN), letter((.34, -.7, .345), (0, 0, -.5)), sheet_((-.3, -.36, .6), (.7, .3, .4), 1, BURN), pipe(bend((.95, .3, .3), (.95, .3, 1.9), (.6, .3, 1.9), .16), .08, None, (0, 1)), clock((-.7, -.62, 1.02), .15, (1.57, 0, 0), None, OLCEK, 12), ashfall(.0, -.95, .7, .28, .07), ashfall(-.5, .1, .4, .5, .12, 2.17), coals(6, .1, -.9, .05, .6, .15)]
add("ocak_agzi", mouth(), sicak=((0, -.55, .7), 1.5))

# ================= Borular
add("boru_dikey", put(block((.6, .6, .12), IRON, .005, 0, .02), (0, 0, .05)), pipe([(0, 0, .1), (0, 0, 1.0), (0, 0, 2.1)], .15, COPPER, (0, 1, 2), 10), pipe(bend((.24, 0, .1), (.24, 0, 1.5), (.05, 0, 1.5), .1), .045, BRASS, (0,)), lathe([(.17, 2.1), (.2, 2.16), (.12, 2.34), (.15, 2.38), (.04, 2.44)], BRASS, 10, 0), clock((0, -.17, 1.45), .12, (1.57, 0, 0), None, OLCEK, 12), wheel((0, -.26, .82), .17), pipe([(0, 0, .82), (0, -.24, .82)], .04), [rivet((s * .22, -.22, .115), .024) for s in (-1, 1)], ashfall(-.2, .1, .26, .22, .05, .1))
add("boru_kose", pipe(bend((-1, 0, .3), (.0, 0, .3), (.0, -.0, 1.1), .34, 4), .15, COPPER, (0, 1, 5), 10), [put(block((.14, .4, .3), IRON, .003, 0, .015), (x, 0, .1)) for x in (-.72, -.34)], lathe([(.2, 1.06), (.21, 1.1), (.17, 1.16), (.06, 1.16)], BRASS, 10, 0), wheel((0, 0, 1.24), .2, (0, 0, 0)), pipe([(0, 0, 1.12), (0, 0, 1.24)], .035), ashfall(-.5, -.28, .3, .2, .05), coals(3, -.4, -.3, .02, .3))

# ================= Bant: X boyunca, +X'e akar. bant_yuk oyunda kayar (mechanics/belt.gd): iki lata, üstünde okunmamış mektup.
random.seed(917)
add("bant", [put(block((2.0, .14, .17), IRON, .003, 0, .02), (0, s * .72, .07)) for s in (-1, 1)], quad((-1, -.66, .075), (1, -.66, .075), (1, .66, .075), (-1, .66, .075), HIDE, (0, 0, 1)), [put(lathe([(.075, -.1), (.075, .1)], GOLD, 8, 0), (x, s * .72, .17), (0, 0, 0), (1, 1, .25)) for x in (-.66, 0, .66) for s in (-1, 1)], [rivet((x, s * .8, .1), .02) for x in (-.33, .33) for s in (-1, 1)], ashfall(.4, -.86, .4, .1, .05), coals(2, -.3, .86, .02, .4, .03))
add("bant_yuk", [put(block((.06, 1.28, .035), RUST, 0, 0, 0), (x, 0, .09)) for x in (-1.0, -.33, .33)], [letter((x, y, z), (R(-.1, .1), R(-.1, .1), a), s) for x, y, z, a, s in ((-.7, .2, .1, .4, 1.1), (-.55, -.3, .1, 1.6, 1.0), (-.05, .05, .11, 2.4, 1.15), (.1, .36, .1, .2, 1.0), (.7, -.12, .1, 1.1, 1.1))], sheet_((.62, .3, .1), (0, .06, .7), 1.1, BURN), sheet_((-.05, -.38, .1), (0, 0, 2.2), 1.1), heap(-.62, -.02, .16, .2, .1, 3, PAPER, 0, .08))
hood = [brickbox(.28, 0, 0, .95, 1.1, 1.7, None, .03, 1), put(block((1.3, 1.86, .12), IRON, .004, 0, .02), (.24, 0, .98)), [put(block((.03, .2, .56), HIDE, .006, 0, 0), (-.34, -.5 + k * .25, .42), (0, .1 + R(-.05, .05), 0)) for k in range(5)], quad((-.285, -.66, .06), (-.285, .66, .06), (-.285, .66, .74), (-.285, -.66, .74), EMBER, (-1, 0, 0)), [put(block((.12, .12, .8), IRON, .003, 0, .015), (-.32, s * .74, .4)) for s in (-1, 1)], put(block((.14, 1.6, .12), BRASS, .002, 0, .015), (-.33, 0, .8))]
add("bant_bas", hood, lathe([(.2, 1.02), (.17, 1.5), (.22, 1.54), (.2, 1.6), (.12, 1.6)], IRON, 10, .004), put(block((.1, .5, .3), GOLD, .002, 0, .01), (-.33, 0, 1.0)), ashfall(.5, .4, .3, .3, .08, 1.02), sicak=((-.6, 0, .35), .6)) # Ağzı -X'e bakar: bant buraya girer
random.seed(918)
add("bant_kaynak", brickbox(-.28, 0, 0, .7, 1.1, 1.7, None, .03, 1), put(block((1.3, 1.86, .1), TX, .006, 0, .02), (-.24, 0, .74)), put(block((.14, 1.6, .12), BRASS, .002, 0, .015), (.33, 0, .62)), quad((.285, -.66, .06), (.285, .66, .06), (.285, .66, .56), (.285, -.66, .56), VOID, (1, 0, 0)), [put(block((.03, .2, .4), HIDE, .006, 0, 0), (.34, -.5 + k * .25, .38), (0, -.1 + R(-.05, .05), 0)) for k in range(5)], heap(-.3, 0, .5, .62, .5, 16, PAPER, .06, .76)) # Gelen posta: hiç bakılmadan banda verilir

# ================= Mektup yığınları: 0 bağlı desteler · 1 dökülmüş dağ · 2 çuvallar
random.seed(919)
def bundle(p, turn, n=5):
    o = [carve(put(block((.27, .19, .035), PAPER if k % 3 else BURN, .006, 0, 0), (R(-.012, .012), R(-.012, .012), .02 + k * .036), (0, 0, R(-.09, .09))), ZARF, (0, 0, 0), (.27, 0, 0), (0, .19, 0), (0, 0, 1)) for k in range(n)]; h = n * .036 + .012
    return move(o + [put(block((.29, .014, h), CORD, 0, 0, 0), (0, .0, h / 2)), put(block((.014, .21, h), CORD, 0, 0, 0), (.0, 0, h / 2))], p, (0, 0, turn))
add("mektup_yigini_0", [bundle(p, t, n) for p, t, n in (((-.26, .1, 0), .2, 7), ((.1, .16, 0), -.1, 9), ((-.08, -.16, 0), .5, 5), ((.38, -.06, 0), 1.2, 6), ((-.24, .1, .255), .8, 4))], letter((.2, -.34, .012), (0, 0, .4)), letter((-.42, -.24, .012), (0, 0, 1.4)), ashfall(.05, -.05, .6, .42, .03))
add("mektup_yigini_1", heap(0, .05, .74, .58, .56, 30, PAPER, .22), letter((-.66, -.4, .012), (0, 0, .4)), letter((.6, -.46, .012), (0, 0, 2)), sheet_((.1, -.66, .012), (0, 0, 1), 1.1, BURN))
sack = lambda p, r, t: [put(orb(r, CARD, 2, .03, 3, (1.0, .82, 1.02)), (p[0], p[1], p[2] + r * .86), (R(-.15, .15), R(-.15, .15), t)), put(lathe([(r * .3, 0), (r * .2, .08), (r * .34, .18)], CARD, 8, .012), (p[0], p[1], p[2] + r * 1.72), (R(-.3, .3), R(-.3, .3), 0)), put(link((0, 0, 0), (1, 0, 0), (0, 1, 0), r * .5, r * .5, .014, CORD, 7), (p[0], p[1], p[2] + r * 1.8))]
s0 = sack((-.3, .1, 0), .34, .2); carve(s0[0], IADE, (-.3, -.2, .32), (.5, 0, 0), (0, 0, .5), (0, -1, 0))
add("mektup_yigini_2", s0, sack((.32, .2, 0), .3, 1.1), move(sack((0, 0, 0), .3, .4)[:1], (.34, -.32, .1), (1.2, 0, .5), (1, 1, .8)), heap(.2, -.62, .3, .2, .09, 6, PAPER, .1), letter((-.5, -.42, .012), (0, 0, .7)))

# ================= Ateşçinin arabası: kürek saplı, yükü kömür değil. Ceketi kolunda: molaya çıktı, dönmedi.
random.seed(920)
def barrow():
    bm = bmesh.new(); ring = lambda x0, x1, y, z: [bm.verts.new(p) for p in ((x0, -y, z), (x1, -y, z), (x1, y, z), (x0, y, z))]
    rs = [ring(-.34, .36, .24, .3), ring(-.5, .62, .38, .72), ring(-.45, .57, .34, .72), ring(-.31, .33, .21, .38)]
    for a, b in zip(rs, rs[1:]):
        for k in range(4): bm.faces.new((a[k], a[(k + 1) % 4], b[(k + 1) % 4], b[k]))
    bm.faces.new(rs[0]); bm.faces.new(rs[-1]); tub = make(bm, RUST, .008, 3, 30)
    o = [tub, heap(.05, 0, .42, .28, .26, 12, CHAR, .45, .66), put(lathe([(.21, -.04), (.23, -.02), (.23, .02), (.21, .04), (.06, .05)], IRON, 12, 0), (.62, 0, .23), (1.57, 0, 0)), [tube([(V((.7, s * .1, .24)), .03), (V((-.2, s * .26, .34)), .03), (V((-1.0, s * .3, .56)), .028)], TX, 5) for s in (-1, 1)], [tube([(V((-.42, s * .26, .36)), .026), (V((-.5, s * .28, 0)), .026)], IRON, 5) for s in (-1, 1)]]
    return o + shovel((.12, .06, .7), (-.5, .55, .2), .82) + [put(orb(.2, CLOTH, 2, .04, 4, (.5, .9, 1.1)), (-.72, -.31, .42)), put(block((.05, .26, .36), CLOTH, .012, 1, .012), (-.78, -.36, .24), (.1, .1, .2))]
add("kurek_arabasi", barrow(), letter((.3, -.55, .012), (0, 0, .8), 1, BURN), coals(4, .3, -.5, .02, .3, .12), sicak=((.05, 0, 1.05), .16))

# ================= Çarklar. disli_buyuk yerde döner (mekanik `cark`, yarıçap 2.9, üstünde yürünür); öbürleri düşmüş yedekler.
random.seed(921)
big = gear(2.9, 26, .09, BRASS, .80, 6, .20, .085, seal=SEAL)
def plate6(): # Kolların arasındaki ızgara: ayak boşa basmaz
    o = []
    for k in range(6):
        a0, a1 = math.tau * k / 6 + .2 + .09, math.tau * (k + 1) / 6 + .2 - .09; bm = bmesh.new(); m = 4; lo = [bm.verts.new((math.cos(a0 + (a1 - a0) * i / m) * .56, math.sin(a0 + (a1 - a0) * i / m) * .56, .045)) for i in range(m + 1)]; hi = [bm.verts.new((math.cos(a0 + (a1 - a0) * i / m) * 2.36, math.sin(a0 + (a1 - a0) * i / m) * 2.36, .045)) for i in range(m + 1)]
        for i in range(m): bm.faces.new((lo[i], hi[i], hi[i + 1], lo[i + 1]))
        s = shell(bm, IRON if k % 2 else RUST, 30); c = V((math.cos((a0 + a1) / 2) * 1.5, math.sin((a0 + a1) / 2) * 1.5, .045)); u = V((-c.y, c.x, 0)).normalized(); carve(s, BAND, c, u * 1.5, u.cross(V((0, 0, 1))) * -1.6, (0, 0, 1)); o.append(s)
    return o
add("disli_buyuk", big, plate6(), [rivet((math.cos(a) * 2.5, math.sin(a) * 2.5, .085), .035) for a in [math.tau * k / 12 for k in range(12)]], [put(lathe([(.3, .06), (.3, .1), (.24, .12)], GOLD, 10, 0), (math.cos(a) * 1.45, math.sin(a) * 1.45, 0)) for a in (.72, 2.82, 4.91)])
add("disli_orta", move(gear(.78, 14, .13, BRASS, .7, 5, .22, .14, arka=True), (0, .1, .7), (1.24, 0, .1)), gear(.5, 9, .1, IRON, .66, 4, .24, .16, (.42, -.5, .02), (.05, .1, .3)), stones(3, -.3, -.3, .04, .3), ashfall(-.2, -.12, .5, .3, .08))
add("disli_kucuk", gear(.32, 8, .07, BRASS, .62, 4, .3, .2, (0, 0, .01), (.06, .03, 0)), gear(.18, 7, .06, GOLD, .5, 0, .42, .2, (.38, .16, .01), (0, .1, 0)), gear(.14, 6, .05, COPPER, .5, 0, .42, .22, (-.3, -.2, .01)))
def bob(): return [lathe([(.05, .0), (.3, .06), (.46, .13), (.5, .18), (.46, .23), (.3, .3), (.05, .36)], BRASS, 16, 0)]
add("sarkac_agirlik", carve(move(bob(), (0, 0, 0), (1.18, 0, 0))[0].id_data if False else put(bob()[0], (0, .1, .34), (1.2, 0, .1)), SEAL, (0, -.02, .4), (.7, .07, 0), (0, .25, .66), (0, -1, .36)), tube([(V((-.02, .16, .86)), .035), (V((-.1, .5, 1.5)), .03), (V((-.12, .62, 1.72)), .012)], IRON, 6), put(block((.2, .12, .16), GOLD, .002, 0, .012), (-.02, .2, .94), (-.36, 0, 0)), stones(6, 0, 0, .04, .5, FLOOR, (.05, .11)), ashfall(.2, -.2, .5, .32, .05)) # Kopan sarkaç zemine saplanmış

# ================= Zemberek kutusu: kulenin bir gününü tutan yay. Kilidi mühürlü, anahtarı üstünde, kimse kurmuyor.
def coil(r0, r1, turns, z0, h, n=34):
    bm = bmesh.new(); lo, hi = [], []
    for k in range(n + 1): t = k / n; a = math.tau * turns * t; r = r0 + (r1 - r0) * t; lo.append(bm.verts.new((math.cos(a) * r, math.sin(a) * r, z0))); hi.append(bm.verts.new((math.cos(a) * r, math.sin(a) * r, z0 + h)))
    for k in range(n): bm.faces.new((lo[k], lo[k + 1], hi[k + 1], hi[k]))
    o = shell(bm, IRON, 60); o2 = sanat_dup(o); o2.data.flip_normals(); return [o, o2]
def sanat_dup(o): c = o.copy(); c.data = o.data.copy(); bpy.context.scene.collection.objects.link(c); return c
random.seed(922)
drum = [lathe([(.78, 0), (.8, .04), (.8, .5), (.78, .54), (.7, .54), (.69, .2)], BRASS, 20, 0), *coil(.12, .66, 3.2, .16, .32), lathe([(.13, .16), (.12, .62), (.15, .64), (.05, .7)], GOLD, 10, 0)] + [put(block((.05, .06, .34), IRON, 0, 0, .01), (math.cos(a) * .81, math.sin(a) * .81, .27), (0, 0, a)) for a in [math.tau * k / 9 for k in range(9)]]
add("zemberek_kutu", put(block((1.8, 1.7, .2), STONE, .02, 1, .03), (0, 0, .08)), [put(block((.24, 1.3, .7), IRON, .004, 0, .03), (s * .74, .1, .5)) for s in (-1, 1)], move(drum, (0, -.06, 1.0), (.62, 0, 0)), move([tube([(V((0, 0, 0)), .04), (V((0, 0, .42)), .04)], GOLD, 7), link((-.13, 0, .52), (1, 0, 0), (0, 0, 1), .26, .24, .035, GOLD, 8), link((.13, 0, .52), (1, 0, 0), (0, 0, 1), .26, .24, .035, GOLD, 8)], (0, -.46, 1.52), (.62, 0, 0)), carve(put(block((.4, .03, .28), PAPER, .003, 0, .004), (.0, -.86, .42), (.1, .06, 0)), IADE, (0, -.86, .42), (.38, 0, 0), (0, 0, .38), (0, -1, 0)), ashfall(-.5, .4, .5, .3, .08, .18))

# ================= Regülatör: hizmet saati; öbürleri buna göre kurulurdu. Camı temiz: Saatçi her gün silmiş.
random.seed(923)
def regulator():
    o = [put(block((.78, .52, .3), TX, .006, 0, .025), (0, 0, .13)), put(block((.62, .4, 1.5), TZ, .006, 0, .02), (0, .05, 1.02)), quad((-.22, -.16, .42), (.22, -.16, .42), (.22, -.16, 1.42), (-.22, -.16, 1.42), VOID, (0, -1, 0)), put(block((.8, .54, .1), TX, .005, 0, .025), (0, 0, 1.8)), put(block((.72, .48, .62), TZ, .006, 0, .03), (0, .02, 2.12)), put(block((.84, .56, .1), TX, .005, 0, .025), (0, 0, 2.46)), lathe([(.05, 2.5), (.09, 2.56), (.05, 2.64), (.02, 2.74)], GOLD, 8, 0)]
    o += [put(block((.05, .06, 1.1), GOLD, .001, 0, .01), (s * .25, -.17, .92)) for s in (-1, 1)] + [put(block((.55, .06, .05), GOLD, .001, 0, .01), (0, -.17, z)) for z in (.38, 1.46)] + [put(lathe([(.045, 2.5), (.05, 2.54), (.03, 2.62)], GOLD, 6, 0), (s * .34, -.1, 0)) for s in (-1, 1)]
    o += clock((0, -.24, 2.13), .24) + [tube([(V((.0, -.19, 1.42)), .012), (V((.05, -.19, .78)), .012)], GOLD, 4), put(lathe([(.03, -.03), (.11, 0), (.03, .03)], GOLD, 12, 0), (.055, -.2, .72), (1.57, 0, 0))]
    o += [put(lathe([(.045, 0), (.045, .3), (.02, .32)], BRASS, 8, 0), (x, -.18, z)) for x, z in ((-.13, .86), (.15, 1.05))] + [carve(put(block((.36, .02, .1), GOLD, 0, 0, .006), (0, -.27, .16)), LABEL, (0, -.27, .16), (.34, 0, 0), (0, 0, .16), (0, -1, 0))]
    return o + [put(orb(.07, CLOTH, 1, .012, scale=(1.4, 1, .5)), (.26, -.2, .3))] # Silme bezi
add("regulator", regulator())

# ================= Büyük çan: dili sökülmüş, yanında yatıyor; çalarsa gece yarısı olur.
random.seed(924)
bell = lathe([(.70, 0), (.72, .06), (.60, .2), (.50, .5), (.44, .82), (.34, 1.0), (.12, 1.08), (.1, 1.2)], BRASS, 20, .003)
carve(bell, BAND, (0, -.5, .5), (1.3, 0, 0), (0, 0, .5), (0, -1, 0)); inside = lathe([(.69, .01), (.55, .06), (.4, .1)], VOID, 16, 0)
add("can_buyuk", [beam((s * .92, -.05, 0), (s * .8, -.05, 2.36), .2, .24, "T", .01, 1) for s in (-1, 1)], beam((-1.0, -.05, 2.42), (1.0, -.05, 2.42), .3, .26, "T", .01, 1), [beam((s * .88, -.05, 1.75), (s * .46, -.05, 2.32), .13, .13, "T", .006, 0) for s in (-1, 1)], put(block((1.96, .8, .14), STONE, .02, 1, .03), (0, 0, .05)), move([bell, inside], (0, -.05, .98)), [strap(0, .001, 3, .001)] if False else [], [link((x, -.05, 2.24), (0, 0, 1), (0, 1, 0), .36, .3, .035, IRON, 8) for x in (-.12, .12)], tube([(V((-.45, -.52, .16)), .05), (V((.1, -.6, .14)), .035), (V((.32, -.63, .14)), .035)], IRON, 6), put(orb(.13, IRON, 2, 0), (-.5, -.51, .2)), ashfall(.5, -.42, .4, .24, .06, .1), letter((.55, -.62, .125), (0, 0, .4)))

# ================= Düşmüş kadran: 3 m, sırtını duvara dayamış; camı kırık, arkasında hâlâ ışık
random.seed(925)
def dial_fallen(r=1.32):
    face = put(lathe([(r, 0), (r, .05), (r * .5, .06)], ENAMEL, 28, 0), (0, 0, 0)); carve(face, KADRAN, (0, 0, .06), (r * 2.02, 0, 0), (0, r * 2.02, 0), (0, 0, 1))
    rim_ = lathe([(r * 1.0, -.06), (r * 1.1, -.03), (r * 1.1, .07), (r * 1.02, .1), (r * .98, .06), (r * .97, -.05)], BRASS, 28, 0)
    o = [face, rim_] + [tube([(V((math.cos(a) * r * .2, math.sin(a) * r * .2, .07)), .02), (V((math.cos(a) * r, math.sin(a) * r, .07)), .02)], IRON, 4) for a in [math.tau * k / 6 + .26 for k in range(6)]] + [lathe([(.14, .05), (.13, .13), (.06, .16)], GOLD, 10, 0)]
    return o
add("kadran_cam", move(dial_fallen(), (0, .28, 1.2), (1.12, 0, 0), 1.0), [put(block((.3 + .07 * k, .22, .02), GLASS, 0, 0, 0), (-.9 + .42 * k, -.85 + .07 * (k % 2), .03 + .02 * (k % 2)), (R(-.2, .2), R(-.15, .15), R(0, 3))) for k in range(5)], [beam((s * .9, 1.0, 0), (s * .74, .42, 1.5), .16, .16, "T", .008, 0) for s in (-1, 1)], stones(3, 0, -.7, .03, .9, None, (.05, .1)), ashfall(.6, -.6, .5, .26, .05))
# ================= Düşmüş ibre: kütleye saplı duran yelkovan; bir dakikayı kendi ağırlığıyla tutuyor
def hand_(l, w, mat=IRON):
    pts = [(-.10 * l, .5 * w), (0, w), (.12 * l, .55 * w), (.62 * l, .42 * w), (.72 * l, 1.15 * w), (.8 * l, .5 * w), (l, .02)]; bm = bmesh.new(); up = [bm.verts.new((x, y, .06)) for x, y in pts] ; dn = [bm.verts.new((x, -y, .06)) for x, y in pts]; mid = [bm.verts.new((x, 0, .13)) for x, y in pts]; b0 = [bm.verts.new((x, y, 0)) for x, y in pts]; b1 = [bm.verts.new((x, -y, 0)) for x, y in pts]
    for k in range(len(pts) - 1):
        bm.faces.new((dn[k], dn[k + 1], mid[k + 1], mid[k])); bm.faces.new((mid[k], mid[k + 1], up[k + 1], up[k])); bm.faces.new((up[k], up[k + 1], b0[k + 1], b0[k])); bm.faces.new((b1[k], b1[k + 1], dn[k + 1], dn[k]))
    bm.faces.new((mid[0], up[0], b0[0], b1[0], dn[0])); return [shell(bm, mat, 30), lathe([(w * 1.3, 0), (w * 1.3, .15), (w * .8, .2), (w * .4, .2)], GOLD, 12, 0)]
random.seed(926)
add("ibre_buyuk", move(hand_(2.7, .17, BRASS), (-.98, .1, 1.5), (0, .62, -.12)), chunk(-.86, .12, .55, (.7, .7, 1.2), None, (.02, .04, .3)), chunk(-.35, .3, .25, (.6, .5, .6)), stones(3, .7, -.05, .04, .3, FLOOR, (.05, .12)), ashfall(-.5, -.3, .6, .26, .07))

# ================= Bekleme salonu: bank, unutulmuş bavul, katlanmış battaniye (biri gece kalmış), yanında tek çorap
random.seed(927)
bench = [put(block((1.9, .13, .06), TX, .005, 0, .012), (0, y, .5)) for y in (-.2, -.05, .1)] + [put(block((1.9, .05, .13), TX, .005, 0, .012), (0, .26 + .05 * k, .68 + .17 * k), (-.2, 0, 0)) for k in range(3)] + [q for s in (-1, 0, 1) for q in (put(block((.07, .5, .07), IRON, .003, 0, .012), (s * .8, -.02, .44)), tube([(V((s * .8, -.24, .44)), .03), (V((s * .8, -.26, 0)), .035)], IRON, 5), tube([(V((s * .8, .2, 0)), .035), (V((s * .8, .24, .5)), .03), (V((s * .8, .42, 1.12)), .025)], IRON, 5))]
case = [put(block((.5, .2, .36), HIDE, .006, 0, .03), (0, 0, .2))] + [put(block((.05, .215, .37), IRON, 0, 0, .006), (x, 0, .2)) for x in (-.15, .15)] + [link((0, 0, .4), (1, 0, 0), (0, 0, 1), .16, .1, .014, IRON, 6), carve(put(block((.12, .01, .09), CARD, 0, 0, 0), (.05, -.106, .22)), LABEL, (.05, -.11, .22), (.11, 0, 0), (0, 0, .09), (0, -1, 0))]
add("bekleme_bankosu", bench, move(case, (-.6, -.52, 0), (0, 0, .15)), [put(block((.46 - .02 * k, .34, .06), RED if k % 2 else CLOTH, .012, 1, .02), (.5, -.04, .565 + .055 * k), (0, 0, R(-.06, .06))) for k in range(3)], put(block((.13, .08, .012), PAPER, .001, 0, 0), (-.1, -.12, .54), (0, 0, .3)), sheet_((-.32, -.02, .54), (0, 0, .4), .9), ashfall(.4, -.5, .5, .2, .03))
# ================= Numara makinesi: 0024'te kalmış; sıradaki sensin. Koparılmış fişler yerde.
random.seed(928)
add("numara_makinesi", put(lathe([(.26, 0), (.27, .04), (.2, .09), (.07, .14), (.06, .78), (.1, .84)], IRON, 12, 0)), put(block((.46, .3, .5), BRASS, .003, 0, .04), (0, 0, 1.08)), carve(put(block((.36, .03, .2), ENAMEL, .001, 0, .008), (0, -.155, 1.2)), NUMARA, (0, -.16, 1.2), (.34, 0, 0), (0, 0, .34), (0, -1, 0)), put(block((.2, .05, .03), VOID, 0, 0, 0), (0, -.15, 1.0)), put(block((.12, .012, .16), PAPER, .001, 0, 0), (0, -.19, .93), (.25, 0, 0)), put(orb(.1, GOLD, 2, 0, scale=(1, 1, .7)), (0, 0, 1.36)), tube([(V((.23, 0, 1.12)), .018), (V((.33, 0, 1.18)), .018), (V((.33, -.02, 1.34)), .026)], GOLD, 5), [put(block((.12, .08, .004), PAPER, .001, 0, 0), (R(-.45, .45), R(-.5, -.2), .012 + .003 * k), (0, 0, R(0, 6))) for k in range(6)], sheet_((.34, .1, .012), (0, 0, .5), .9))
# ================= Döner merdiven: kadranın arkasına çıkardı; üstü yok. Basamağı basıla basıla parlamış.
random.seed(929)
step = lambda k: move([put(block((.78, .28, .05), IRON, .003, 0, .01), (.44, 0, 0)), put(block((.76, .05, .062), GOLD, .001, 0, .008), (.45, -.125, .003)), tube([(V((.8, 0, 0)), .014), (V((.8, 0, .62)), .012)], IRON, 4)], (0, 0, .2 + k * .2), (0, 0, -2.5 + k * .5))
rail_ = [(math.cos(-2.5 + k * .5) * .8, math.sin(-2.5 + k * .5) * .8, .82 + k * .2) for k in range(11)]
add("merdiven_doner", put(block((1.7, 1.7, .12), STONE, .02, 1, .03), (0, 0, .04)), lathe([(.13, .08), (.075, .16), (.07, 2.5), (.1, 2.54), (.03, 2.66)], IRON, 10, 0), [step(k) for k in range(11)], tube([(V(p), .024) for p in rail_], BRASS, 5), ashfall(.5, -.5, .3, .22, .05, .1), put(block((.13, .26, .1), HIDE, .004, 0, .03), (.52, -.72, .14), (0, 0, .4))) # İlk basamakta tek ayakkabı

# ================= Bölge kapısı: makinenin çatı kemeri; ortasında bir dakika kalayı gösteren saat
random.seed(930)
def gate():
    o = [[brickbox(s * 2.0, 0, 0, 3.0, .9, .9, None, .04, 1), put(block((1.16, 1.16, .24), STONE, .02, 1, .03), (s * 2.0, 0, .1)), put(block((1.06, 1.06, .16), BRASS, .004, 0, .02), (s * 2.0, 0, 3.02)), put(block((.98, .98, .1), IRON, .004, 0, .02), (s * 2.0, 0, 1.5))] for s in (-1, 1)]
    for k in range(9): a = math.pi * (k + .5) / 9; o.append(put(block((.66, .7, .62), BRICK if k % 2 else STONE, .02, 0, .04), (math.cos(a) * 1.96, 0, 3.05 + math.sin(a) * 1.12), (0, math.pi / 2 - a, 0)))
    o += [clock((0, -.42, 4.16), .62, (1.5, 0, 0), None, KADRAN, 16), move(gear(.72, 11, .12, BRASS, .72, 5, .2, .13), (-1.25, -.4, 3.72), (1.5, 0, 0)), move(gear(.5, 9, .1, COPPER, .68, 4, .22, .16), (1.12, -.4, 3.86), (1.5, 0, 0)), pipe(bend((2.55, -.2, .2), (2.55, -.2, 3.3), (1.7, -.2, 3.9), .4), .1, None, (0, 1)), [vent(s * 2.0, -.46, .55, .4, .5, 4) for s in (-1, 1)], ashfall(-.5, 0, .6, .3, .12, 4.42)]
    return o + [carve(put(block((1.5, .06, .34), GOLD, .003, 0, .012), (0, -.42, 3.2)), BAND, (0, -.42, 3.2), (1.44, 0, 0), (0, 0, .3), (0, -1, 0))] + chain([(-.6, -.42, 3.36), (-.6, -.42, 3.7)], RUST, .14, .015) + chain([(.6, -.42, 3.36), (.6, -.42, 3.7)], RUST, .14, .015)
add("kemer", gate(), sicak=((0, -.9, .9), .8))

counts = {n: tri(o) for n, o in parts.items()}; print("üçgen:", counts, sum(counts.values()))
if "--olc" in sys.argv: sys.exit()
pirinc.pisir("pirinc", 1024 if FAST else 2048, 3 if FAST else 6)

# ================= Uzak silüetler ve cam karolar: dokuda yer tutmaz, bir karonun içini paylaşır
def spot(part, test):
    p = max((p for p in parts[part].data.polygons if test(p)), key=lambda p: p.area); return sum((parts[part].data.uv_layers[0].data[l].uv.copy() for l in p.loop_indices), V((0, 0))) / 3
SPOT = {"tas": spot("zemin_9", lambda p: p.normal.z > .9), "tugla": spot("duvar_0", lambda p: p.normal.y < -.9), "demir": spot("zemin_15", lambda p: p.normal.z > .9), "pirinc": spot("disli_buyuk", lambda p: p.normal.z > .9 and p.center.xy.length > 2.4), "alev_boya": spot("ocak_agzi", lambda p: p.normal.y < -.3 and .5 < p.center.z < .9 and abs(p.center.x) < .4 and abs(p.center.y) < .4), "mine": spot("kadran_cam", lambda p: p.normal.y < -.6 and p.center.z > .8)}
def far(name, *objs):
    flat = []
    def ac(x):
        for y in x: ac(y) if isinstance(y, (list, tuple)) else flat.append(y)
    ac(objs)
    for o in flat:
        while o.data.uv_layers: o.data.uv_layers.remove(o.data.uv_layers[0])
        sp = SPOT.get(o.data.materials[0].name, SPOT["tas"]); uv = o.data.uv_layers.new(name="UVMap"); w = .001 if o.data.materials[0].name in ("alev_boya", "mine") else .004
        for d, l in zip(uv.data, o.data.loops): p = o.data.vertices[l.vertex_index].co; d.uv = sp + V((math.sin(p.x * .7 + p.y), math.sin(p.z * .55 + p.y))) * w
        o.data.materials.clear(); o.data.materials.append(bpy.data.materials["boya"])
    parts[name] = join(flat, name)
random.seed(931)
bx = lambda x, y, z0, z1, w, d, m=BRICK, t=0.0: put(block((w, d, z1 - z0), m, .06, 1, .1, .6, t), (x, y, (z0 + z1) / 2))
lit = lambda x, y, z, w, h: quad((x - w / 2, y, z), (x + w / 2, y, z), (x + w / 2, y, z + h), (x - w / 2, y, z + h), FLAME, (0, -1, 0))
def upgear(x, y, z, r, t, m=BRASS): return move(gear(r, t, r * .16, m, .76, 5, .2, .13), (x, y, z), (1.5, 0, 0))
far("kule_0", bx(0, 0, 0, 7, 7, 5), bx(0, 0, 7, 8, 7.8, 5.6, STONE), [bx(x, .2, 7, h, 1.7, 1.7, BRICK, .22) for x, h in ((-2.3, 17), (.1, 21), (2.4, 15.5))], [put(block((1.9, 1.9, .5), IRON, .02, 0, .05), (x, .2, h)) for x, h in ((-2.3, 16.6), (.1, 20.6), (2.4, 15.1))], [lit(x, -2.56, 2.2, .9, 1.7) for x in (-2.2, 0, 2.2)], pipe([(-3.6, -2, 0), (-3.6, -2, 9), (-2.4, -1, 11)], .35, IRON)) # Bacalar: hepsi hâlâ tüter
far("kule_1", bx(0, 1.4, 0, 16, 6, 3, STONE, .1), upgear(-1.4, -.4, 12.2, 4.2, 18), upgear(3.0, -1.0, 6.6, 2.9, 14, IRON), upgear(-2.6, -1.4, 4.0, 2.3, 12), bx(0, 1.0, 15.6, 17, 7, 4, IRON)) # Makinenin açıkta kalan çarkları
far("kule_2", bx(0, 0, 0, 15, 4.4, 4.4, STONE, .06), bx(0, 0, 14.4, 15.2, 5.2, 5.2, IRON), bx(0, 0, 15, 19.4, 4.4, 4.4), put(lathe([(1.75, 0), (1.75, .2), (.3, .22)], ENAMEL, 18, 0), (0, -2.2, 17.2), (1.57, 0, 0)), put(lathe([(1.95, -.05), (2.0, .1), (1.75, .24)], BRASS, 18, 0), (0, -2.2, 17.2), (1.57, 0, 0)), put(block((.16, .1, 1.6), IRON, 0, 0, 0), (-.08, -2.48, 17.9), (0, -.1, 0)), put(block((.2, .1, 1.1), IRON, 0, 0, 0), (0, -2.48, 17.65)), put(lathe([(3.2, 19.3), (2.6, 20.4), (1.0, 23.6), (.12, 26.5)], COPPER, 8, .05)), [bx(s * 1.8, s2 * 1.8, 15, 20.6, .7, .7, STONE) for s in (-1, 1) for s2 in (-1, 1)]) # Yüzü aydınlık saat: on ikiye bir var
for n, o in KAD.items(): parts[n] = o; far(n, o)
for o in parts.values():
    for a in ("oyma", "yon", "kayma", "acik", "pay", "resim", "nur_soguk", "nur_sicak", "nur_guc", "kul_kenar"):
        if a in o.data.attributes: o.data.attributes.remove(o.data.attributes[a])
export(list(parts.values()), "assets/models/MDL_091.glb", 45000)
