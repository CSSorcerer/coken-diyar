"""MDL_062 Mektup Güveleri (boyanmış): kapanmış ulak deposunun güveleri. Mühür mumuyla mürekkep yediler, kanatlarına el yazısı geçti.
Dokuz güve ve ortalarında kemirdikleri mektup. Klipler: idle run attack hit die + pervane (ışığın çevresinde)."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from sanat import *
from iskelet import *

FAST = "--hizli" in sys.argv
reset(62)
WING = paint("kanat", "2e2018", "93754e", "ecd6a4", scale=3.4, stroke=(.7, 4, 4), bump=.35, edge=.85, crack=.35, stain="5a1c22")
FUR = paint("tuy", "17100e", "4e3a2e", "a88c6a", scale=5, stroke=(3, 3, 3), bump=.7, edge=.6)
INK = paint("murekkep", "05060c", "11131f", "2a3048", scale=3, edge=.2)
PAPER = paint("kagit", "7a6444", "cfb588", "fff2d2", scale=2.4, stain="6a3a20", edge=.6, crack=.3)
SEAL = paint("muhur", "2a0508", "8a1c22", "e05a4c", scale=5, edge=.9)
EYE = light("goz", "3dff9a")
R = random.uniform; V = lambda *a: Vector(a)
# (merkez, boy, bakış açısı); en irisi öndedir ve sürüyü yönetir.
MOTHS = [(V(0, -.24, 1.1), 1.45, 0.0), (V(.36, -.02, .82), 1.0, .5), (V(-.36, -.08, .92), 1.05, -.45), (V(.2, .28, 1.24), .95, .25), (V(-.24, .3, 1.16), .9, -.2), (V(.42, .3, 1.02), .8, .7), (V(-.44, .24, .66), .85, -.7), (V(.08, .1, .6), .95, .1), (V(-.06, .06, 1.48), .8, -.1)]
bones = {"kok": (None, (0, 0, 0)), "suru": ("kok", (0, 0, 1.0)), "mektup": ("suru", (0, .02, .95))}
for k, (c, s, a) in enumerate(MOTHS):
    bones["b%d" % k] = ("suru", c)
    for w, n in ((1, "l"), (-1, "r")): bones["%s%d" % (n, k)] = ("b%d" % k, c + Matrix.Rotation(a, 3, 'Z') @ V(w * .012 * s, 0, .012 * s))
arm = rig(bones); o, eyes = [], []
def line(w, h):
    bm = bmesh.new(); bm.faces.new([bm.verts.new(p) for p in ((-w / 2, -h / 2, 0), (w / 2, -h / 2, 0), (w / 2, h / 2, 0), (-w / 2, h / 2, 0))]); return make(bm, INK)
def wing(side, front, s):
    """İki yüzlü ince kanat: kenarı kemirilmiş, üstünde el yazısı satırları."""
    pts = [(.0, .03), (.08, -.05), (.2, -.12), (.27, -.1), (.26, -.02), (.21, .03), (.1, .06)] if front else [(.0, .02), (.1, .04), (.19, .08), (.2, .15), (.13, .19), (.07, .15), (.02, .09)]
    pts = [(x * R(.92, 1.06) * s, y * s) for x, y in pts]
    if side < 0: pts = [(-x, y) for x, y in reversed(pts)]
    out = []
    for up in (1, -1):
        bm = bmesh.new(); vs = [bm.verts.new((x, y, .016 * s + up * .003 + abs(x) * .06)) for x, y in (pts if up > 0 else pts[::-1])]; bm.faces.new(vs); m = make(bm, WING, 0)
        if (m.data.polygons[0].normal.z > 0) != (up > 0): m.data.flip_normals()
        out.append(m)
    if front: # Kanada geçmiş iki satır yazı ve göz lekesi
        for r in (0, 1):
            m = put(line(.09 * s, .012 * s), (side * .14 * s, (-.075 + r * .034) * s, .016 * s + .14 * s * .06 + .008), (0, side * -.06, side * -.35)); out.append(m)
    else: out.append(put(line(.04 * s, .04 * s), (side * .12 * s, .11 * s, .016 * s + .012)))
    return out
for k, (c, s, a) in enumerate(MOTHS):
    s *= 1.25; rot = Matrix.Rotation(a, 4, 'Z')
    def at(m, b): m.data.transform(Matrix.Translation(c) @ rot); return bind(m, b % k)
    o += [at(put(orb(.032 * s, FUR, 1, .004, scale=(.9, 1.2, .9)), (0, -.02 * s, 0)), "b%d"), at(tube([(V(0, .0, 0), .026 * s), (V(0, .07 * s, -.01 * s), .022 * s), (V(0, .14 * s, -.035 * s), .003)], FUR, 5), "b%d")]
    for w, n in ((1, "l"), (-1, "r")):
        for m in wing(w, True, s) + wing(w, False, s): o.append(at(m, n + "%d"))
        o.append(at(tube([(V(w * .01 * s, -.05 * s, .02 * s), .004 * s), (V(w * .035 * s, -.1 * s, .04 * s), .005 * s), (V(w * .05 * s, -.12 * s, .02 * s), .001)], FUR, 3), "b%d"))
        eyes.append(at(put(orb(.0125 * s, EYE, 1, 0), (w * .018 * s, -.053 * s, .008 * s)), "b%d"))
# Taşıdıkları mektup: yarısı yenmiş, mührü sağlam.
def sheet(pts, z, mat):
    out = []
    for up in (1, -1):
        bm = bmesh.new(); vs = [bm.verts.new((x, y, z + .05 * math.sin(x * 9) + up * .003)) for x, y in (pts if up > 0 else pts[::-1])]; bm.faces.new(vs); m = make(bm, mat, 0)
        if (m.data.polygons[0].normal.z > 0) != (up > 0): m.data.flip_normals()
        out.append(m)
    return out
for m in sheet([(-.17, -.11), (0, -.12), (.17, -.1), (.18, .02), (.1, .05), (.12, .1), (.02, .08), (-.04, .13), (-.18, .11)], 0, PAPER): o.append(bind(put(m, (0, .02, .95), (.35, .15, .3)), "mektup"))
o.append(bind(put(orb(.028, SEAL, 1, .003, scale=(1, 1, .4)), (0.02, -.01, .985)), "mektup"))
for k in range(5): o.append(bind(put(block((R(.03, .06), R(.03, .05), .004), PAPER, 0, 0), (R(-.4, .4), R(-.2, .35), R(.45, 1.45)), (R(-1, 1), R(-1, 1), R(0, 3))), "b%d" % (k + 2)))
body = join(o, "guve")
bake([body], "guve", 512, 8 if FAST else 12)

def flock(t, beat, wide, spin=0.0, power=1.0):
    p = {"suru": (0, 0, spin), "mektup": (.25 * wave(t), .3 * wave(t, 1, .2), .4 * wave(t, 1, .1)), "mektup.p": (0, 0, .06 * wave(t, 2, .3))}
    for k in range(len(MOTHS)):
        u = k * .137; f = beat + (k % 3 - 1); a = wave(t, 1, u); b = wave(t, 1, u + .25)
        p["b%d.p" % k] = (wide * a * (1 if k % 2 else -1), wide * b, wide * .7 * wave(t, 2, u)); p["b%d" % k] = (.2 * b, .25 * a, .35 * a)
        w = wave(t, f, u); p["l%d" % k] = (0, (-.45 - .85 * w) * power, 0); p["r%d" % k] = (0, (.45 + .85 * w) * power, 0)
    return p
def idle(t): return flock(t, 9, .06)
def run(t):
    p = flock(t, 6, .08); p["suru"] = (.25, .08 * wave(t), 0); return p
def circle(t):
    """Pervane: ışığın çevresinde tek yöne döner."""
    return flock(t, 8, .05, math.tau * t)
def attack(t):
    """Toplanıp tek bir ağız gibi kapanırlar."""
    c = key(t, (0, 0), (.4, 1), (.6, 1), (1, 0)); d = key(t, (.3, 0), (.5, 1), (.75, .5), (1, 0)); p = flock(t, 7, .05)
    for k, (m, s, a) in enumerate(MOTHS): to = (V(0, -.1, 1.0) - m) * .55 * c; q = p["b%d.p" % k]; p["b%d.p" % k] = (q[0] + to.x, q[1] + to.y - .42 * d, q[2] + to.z - .1 * d)
    p["mektup.p"] = (0, -.2 * d, 0); return p
def hit(t):
    v = key(t, (0, .4), (.3, 1), (1, 0)); p = flock(t, 3, .03)
    for k, (m, s, a) in enumerate(MOTHS): d = (m - V(0, 0, 1.0)) * .7 * v; q = p["b%d.p" % k]; p["b%d.p" % k] = (q[0] + d.x, q[1] + d.y, q[2] + d.z)
    return p
def die(t):
    """Kanatları kapanır, kâğıt parçaları gibi döne döne yere iner; mektup en son düşer."""
    p = {}
    for k, (m, s, a) in enumerate(MOTHS):
        d = key(t, (.05 + k * .035, 0), (.62 + k * .04, 1)); g = key(t, (0, 0), (.3, 1)); x = .25 * math.sin(k * 2.1); y = .25 * math.cos(k * 1.7)
        p["b%d.p" % k] = (x * d + .1 * math.sin(t * 9 + k) * (1 - d), y * d, (.04 - m.z) * d); p["b%d" % k] = (.3 * math.sin(t * 11 + k) * (1 - d), (1.2 if k % 2 else -.25) * d, (3 + k * .4) * d * (1 if k % 2 else -1))
        w = math.sin(t * 40 + k) * (1 - g); p["l%d" % k] = (0, -.9 * w - 1.1 * g * (1 - d) - .1 * d, 0); p["r%d" % k] = (0, .9 * w + 1.1 * g * (1 - d) + .1 * d, 0)
    e = key(t, (.2, 0), (.95, 1)); p["mektup.p"] = (.14 * math.sin(t * 8) * (1 - e), -.1 * e, -.92 * e); p["mektup"] = (.5 * math.sin(t * 9) * (1 - e) - .33 * e, .5 * math.cos(t * 7) * (1 - e) - .14 * e, 1.5 * e); return p
for n, sec, f in (("idle", 1.6, idle), ("run", 1.0, run), ("attack", .7, attack), ("hit", .3, hit), ("die", 1.3, die), ("pervane", 1.8, circle)): clip(arm, n, sec, f)
export_rig(arm, join([body] + eyes, "guve"), "assets/models/MDL_062.glb", 2700)
