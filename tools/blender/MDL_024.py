"""MDL_024 Mezarlık takımı: kırık zemin taşları, harabe, mezar, ağaç, fener. Tek atlas."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from sanat import *

FAST = "--hizli" in sys.argv
reset(24)
FLOOR = paint("zemin", "1d2126", "4d504f", "8a8879", moss=0.2, moss_color="36584a", crack=1.0, stain="6b4a30", edge=0.6, bump=0.5)
STONE = paint("tas", "1e222b", "535a60", "a19f92", moss=0.4, moss_color="3a6152", crack=0.8, stain="6d5a4c", edge=0.7)
MARBLE = paint("mermer", "3a3f4c", "7f858c", "c3c4b8", moss=0.4, moss_color="4a7560", crack=0.5, edge=0.8, stroke=(1, 1, 0.45))
WOOD = paint("agac", "17131a", "3d3236", "6e5c55", scale=1.6, stroke=(1.6, 1.6, 0.3), bump=0.6, edge=0.6)
IRON = paint("demir", "0d0e14", "23252e", "5a5660", scale=2.0, stain="8a4a28", edge=0.9)
WAX = paint("mum", "8a7450", "cbb68a", "f0e2bd", scale=2.0, edge=0.3)
BONE = paint("kemik", "5d5648", "a99e84", "dcd3b8", scale=3.0, edge=0.5)
FIRE = light("alev", "ffc46a")
R = random.uniform
parts, lights = {}, {}
def add(name, *objs): parts[name] = join(list(objs), name)
def glow(name, *objs): lights[name] = join(list(objs), name + "_isik")

# --- Zemin: köşeler 4x4 desende ortak oynatılır; komşu taşlar birbirine oturur.
jit = {(x, y): (R(-0.36, 0.36), R(-0.36, 0.36)) for x in range(4) for y in range(4)}
def corner(cx, cz, vx, vz):
    jx, jz = jit[((vx + cx) % 4, (vz + cz) % 4)]
    return (-1 + 2 * cx + jx, 1 - 2 * cz - jz) # Godot z = -Blender y
def shift(o, dz, tilt):
    for v in o.data.vertices: v.co.z += dz + v.co.x * tilt[0] + v.co.y * tilt[1]
    return o
for vz in range(4):
    for vx in range(4):
        q = [corner(0, 1, vx, vz), corner(1, 1, vx, vz), corner(1, 0, vx, vz), corner(0, 0, vx, vz)]
        mode, objs = (vx * 7 + vz * 5) % 4, []
        lerp = lambda a, b, t: (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)
        if mode == 0:
            pieces = [q]
        elif mode == 1:
            a, b = lerp(q[0], q[1], R(0.35, 0.65)), lerp(q[3], q[2], R(0.35, 0.65))
            pieces = [[q[0], a, b, q[3]], [a, q[1], q[2], b]]
        elif mode == 2:
            a, b = lerp(q[1], q[2], R(0.35, 0.6)), lerp(q[0], q[3], R(0.4, 0.65))
            pieces = [[q[0], q[1], a, b], [b, a, q[2], q[3]]]
        else:
            m = (R(-0.2, 0.2), R(-0.2, 0.2)); a, b, d = lerp(q[0], q[1], R(.4, .6)), lerp(q[1], q[2], R(.4, .6)), lerp(q[3], q[0], R(.4, .6))
            pieces = [[q[0], a, m, d], [a, q[1], b, m], [d, m, b, q[2], q[3]]]
        for p in pieces:
            objs.append(shift(slab(p, R(0.6, 0.95), FLOOR), R(-0.07, 0.035), (R(-0.03, 0.03), R(-0.03, 0.03))))
        add(f"zemin_{vz * 4 + vx}", *objs)

# --- Sütunlar
def column(high, jag, broken):
    o = [put(block((1.15, 1.15, 0.28), STONE), (0, 0, 0.14)), put(block((0.95, 0.95, 0.2), STONE), (0.02, 0, 0.36), (0, 0, 0.05))]
    bm_profile = [(0.4, 0.44), (0.44, 0.52), (0.35, 0.62)]
    z = 0.62
    while z < high:
        step = R(0.55, 0.8); top = min(z + step, high)
        last = top >= high
        o.append(put(lathe([(0.35, z), (0.36, z + 0.03), (0.345, top - 0.04), (0.33, top)], MARBLE, 10, 0.02, jag=0.28 if last and broken else None), (R(-.03, .03), R(-.03, .03), 0), (0, 0, R(0, 3))))
        z = top
    o.append(lathe(bm_profile, STONE, 10, 0.01))
    if not broken:
        o += [put(lathe([(0.34, 0), (0.46, 0.14), (0.5, 0.2)], STONE, 10), (0, 0, high)), put(block((1.1, 1.1, 0.24), STONE), (0, 0, high + 0.32), (0.03, 0.02, 0.1))]
    return o
add("sutun", *column(3.5, 0, False)); add("sutun_kirik", *column(1.9, .3, True))

# --- Yıkık sivri kemer: tek tek taşlar.
def arch():
    o = []
    for side, high in ((-1, 3.6), (1, 3.6)):
        z = 0.0
        o.append(put(block((1.3, 1.2, 0.35), STONE), (side * 2.4, 0, 0.17)))
        z = 0.35
        while z < high:
            h = R(0.42, 0.62)
            o.append(put(block((R(0.8, 0.95), R(0.75, 0.9), h * 0.97), STONE, 0.035), (side * 2.4 + R(-.05, .05), R(-.05, .05), z + h / 2), (0, 0, R(-.08, .08)))); z += h
        o.append(put(block((1.1, 1.0, 0.22), MARBLE), (side * 2.4, 0, z + 0.1)))
    z0 = 3.95
    for side in (-1, 1): # Sivri yay: merkezi karşı ayakta olan çember parçası.
        n = 8
        for k in range(n if side < 0 else 4):
            a = (k + 0.5) / n * math.radians(62); r = 4.75
            x = -side * 2.35 + side * r * math.cos(a); zz = z0 + r * math.sin(a) * 0.95
            o.append(put(block((0.78 + (0.14 if k % 2 else 0), 0.72, 0.6), STONE, 0.04), (x, R(-.04, .04), zz), (0, -side * a + R(-.03, .03), 0)))
    o.append(put(block((0.5, 0.8, 0.7), MARBLE), (-0.05, 0, z0 + 4.1), (0, 0.1, 0)))
    for k in range(4):
        o.append(put(block((R(.5, .8), .6, R(.4, .55)), STONE, 0.05), (-2.75 - k * .12, 0, z0 + .4 + k * .5), (0, R(-.1, .1), R(-.2, .2))))
    return o
add("kemer", *arch())

# --- Mezar taşları
def stone_slab(outline, depth, mat, rough=0.02):
    bm = bmesh.new()
    f = bm.faces.new([bm.verts.new((x, -depth / 2, z)) for x, z in outline])
    g = bmesh.ops.extrude_face_region(bm, geom=[f])
    for v in [e for e in g["geom"] if isinstance(e, bmesh.types.BMVert)]: v.co.y += depth
    return make(bm, mat, rough, 3.0, sharp=35, bevel=0.03)
def dome(w, h, n=8, sharp=1.0): return [(-w, 0), (w, 0)] + [(w * math.cos(a), h + w * sharp * math.sin(a)) for a in [math.pi * k / n for k in range(n + 1)]]
base = lambda w: put(block((w, 0.55, 0.22), STONE), (0, 0, 0.1), (0, 0, R(-.05, .05)))
add("mezar_1", base(1.05), put(stone_slab(dome(0.4, 0.75), 0.2, MARBLE), (0, 0, 0.18), (-0.06, 0.03, 0)), put(stone_slab(dome(0.28, 0.6), 0.05, STONE), (0, -0.12, 0.26), (-0.06, 0.03, 0)))
add("mezar_2", base(0.9), put(block((0.24, 0.2, 1.5), MARBLE), (0, 0, 0.9), (0, 0.05, 0)), put(block((0.95, 0.19, 0.22), MARBLE), (0.02, 0, 1.18), (0, 0.05, 0)), put(lathe([(0.27, 0), (0.27, 0.08)], STONE, 10), (0.02, -0.06, 1.18), (math.pi / 2, 0, 0)))
add("mezar_3", base(1.2), put(stone_slab([(-.45, 0), (.45, 0), (.45, .9), (.3, 1.12), (0, 1.5), (-.3, 1.12), (-.45, .9)], 0.24, STONE), (0, 0, 0.18), (0.05, -0.06, 0)), put(orb(0.12, MARBLE, 2, 0.0), (0, -0.14, 1.15)))
add("mezar_4", base(1.0), put(stone_slab([(-.42, 0), (.42, 0), (.42, .5), (.2, .62), (.05, .48), (-.15, .75), (-.42, .7)], 0.2, MARBLE), (0, 0, 0.16), (0.14, 0.08, 0)), put(stone_slab([(-.3, 0), (.25, -.05), (.3, .3), (0, .45), (-.3, .3)], 0.19, MARBLE), (0.5, -0.55, 0.12), (1.45, 0, 0.5)))

# --- Ağlayan melek: başı eğik, kanatlı, kırık.
def angel():
    o = [put(block((1.5, 1.5, 0.3), STONE), (0, 0, 0.15)), put(block((1.2, 1.2, 0.7), STONE, 0.03, taper=0.08), (0, 0, 0.62)), put(block((1.32, 1.32, 0.16), MARBLE), (0, 0, 1.03))]
    bm = bmesh.new(); rings = []
    prof = [(0.5, 1.1), (0.46, 1.35), (0.36, 1.8), (0.3, 2.2), (0.27, 2.45), (0.31, 2.7), (0.29, 2.88), (0.14, 3.0)]
    for n, (r, z) in enumerate(prof):
        deep = max(0.0, 0.13 - n * 0.018)
        rings.append([bm.verts.new((math.cos(a) * r * (1 + deep * math.sin(a * 7 + n * .25)), math.sin(a) * r * .85 * (1 + deep * math.sin(a * 7 + n * .25)), z)) for a in [math.tau * k / 28 for k in range(28)]])
    for a, b in zip(rings, rings[1:]):
        for k in range(28): bm.faces.new((a[k], a[(k + 1) % 28], b[(k + 1) % 28], b[k]))
    bm.faces.new(rings[-1])
    o.append(make(bm, MARBLE, 0.01, sharp=60))
    o += [put(orb(0.2, MARBLE, 3, 0.01, scale=(.9, 1, 1.15)), (0, -0.1, 3.1), (0.5, 0, 0)), put(orb(0.25, MARBLE, 3, 0.02, scale=(1, 1, 1.1)), (0, 0.0, 3.14), (0.5, 0, 0))]
    for s in (-1, 1): # Yüzünü kapatan kollar.
        o.append(tube([(Vector((s * .3, 0, 2.75)), .11), (Vector((s * .4, -.22, 2.5)), .1), (Vector((s * .22, -.36, 2.75)), .075), (Vector((s * .08, -.32, 3.02)), .06)], MARBLE, 7))
        feathers = 9 if s < 0 else 6
        for k in range(feathers):
            t = k / 8; a = 0.25 + t * 1.75
            root = Vector((s * (.12 + t * .1), .24, 2.75 - t * .28)); length = 1.75 - t * 0.85
            tip = root + Vector((s * math.sin(a) * length * .62, .3 + t * .1, math.cos(a) * length))
            mid = root.lerp(tip, .5) + Vector((s * .16, .08, .1))
            f = tube([(root, .09), (mid, .13), (tip, .02)], MARBLE, 5); o.append(f)
        o.append(tube([(Vector((s * .1, .22, 2.7)), .1), (Vector((s * .45, .32, 3.2)), .12), (Vector((s * .72, .4, 3.9 if s < 0 else 3.45)), .06)], MARBLE, 6))
    return o
add("melek", *angel())

# --- Kuru ağaç
def tree():
    o = []; main, pts = branch((0, 0, -0.1), (0.15, 0.1, 1), 3.0, 0.42, WOOD, 7, 0.2); o.append(main)
    for k in range(7):
        a = k * 0.9 + R(-.2, .2); b, _ = branch((math.cos(a) * .2, math.sin(a) * .2, .25), (math.cos(a), math.sin(a), -.12), R(.9, 1.5), .17, WOOD, 5, .25, .08); o.append(b)
    def grow(p, d, length, r, deep):
        b, q = branch(p, d, length, r, WOOD, 5, 0.32, -0.02); o.append(b)
        if deep:
            for i in (2, 3, 4):
                if R(0, 1) < .8: grow(q[i][0], (d + Vector((R(-1, 1), R(-1, 1), R(-.1, .7)))).normalized(), length * R(.45, .65), q[i][1] * .75, deep - 1)
    for n, a in ((4, 0.4), (5, 2.6), (5, 4.4), (6, 1.4), (7, 5.6)):
        grow(pts[n][0], Vector((math.cos(a), math.sin(a), R(.35, .8))).normalized(), R(1.4, 2.1), .17, 2 if n > 4 else 1)
    return o
add("agac", *tree())

# --- Demir işleri
def lantern(x, y, z, s=1.0):
    o = [put(lathe([(.17, 0), (.17, .04)], IRON, 6, 0), (x, y, z)), put(lathe([(.2, 0), (.15, .1), (.05, .22), (.02, .3)], IRON, 6, 0), (x, y, z + .36))]
    for k in range(6):
        a = math.tau * k / 6; o.append(tube([(Vector((x + math.cos(a) * .15, y + math.sin(a) * .15, z)), .014), (Vector((x + math.cos(a) * .15, y + math.sin(a) * .15, z + .38)), .014)], IRON, 4))
    return o, put(orb(.1, FIRE, 2, 0, scale=(1, 1, 1.35)), (x, y, z + .19))
lamp, flame = lantern(0.62, 0, 1.95)
add("fener", put(block((.55, .55, .25), STONE), (0, 0, .1)), tube([(Vector((0, 0, .1)), .07), (Vector((0, 0, 1.4)), .05), (Vector((.01, 0, 2.5)), .045)], IRON, 6),
    tube([(Vector((0, 0, 2.4)), .04), (Vector((.12, 0, 2.75)), .035), (Vector((.42, 0, 2.82)), .03), (Vector((.62, 0, 2.65)), .025), (Vector((.62, 0, 2.55)), .02)], IRON, 5),
    tube([(Vector((0, 0, 2.05)), .025), (Vector((.25, 0, 2.25)), .02), (Vector((.3, 0, 2.7)), .02)], IRON, 4), tube([(Vector((.62, 0, 2.6)), .012), (Vector((.62, 0, 2.25)), .012)], IRON, 4), *lamp)
glow("fener", flame)
fence = [put(block((2.0, .05, .07), IRON, .01), (0, 0, z)) for z in (.3, 1.05)]
for k in range(8):
    x, h, lean = -.88 + k * .25, 1.35 + (.12 if k % 2 else 0), R(-.05, .05)
    if k == 5: h = .8
    fence.append(tube([(Vector((x, 0, 0)), .025), (Vector((x + lean, 0, h)), .025), (Vector((x + lean, 0, h + .03)), .055), (Vector((x + lean, 0, h + .2)), .004)], IRON, 4))
add("parmaklik", *fence)

# --- Küçükler
for n in range(5):
    add(f"moloz_{n}", *[put(block((R(.25, .6), R(.25, .5), R(.18, .4)), STONE, .06, 1), (R(-.35, .35) * (k > 0), R(-.35, .35) * (k > 0), .1), (R(-.4, .4), R(-.4, .4), R(0, 3))) for k in range(2 + n % 3)])
c, f = [], []
for x, y, h, r in ((0, 0, .34, .07), (.17, .06, .2, .06), (-.13, .1, .26, .055), (.03, -.16, .13, .065)):
    c.append(put(lathe([(r * 1.7, 0), (r * 1.1, .03), (r, .06), (r, h), (r * .6, h - .01)], WAX, 8, .006), (x, y, 0)))
    f.append(put(orb(.03, FIRE, 1, 0, scale=(.8, .8, 2)), (x, y, h + .06)))
add("mumlar", *c); glow("mumlar", *f)
def skull(p, turn, s=1.0):
    return [put(orb(.16 * s, BONE, 2, .01, scale=(.9, 1.1, .95)), (p[0], p[1], p[2] + .15 * s), (0, 0, turn)), put(block((.15 * s, .12 * s, .1 * s), BONE, .005, 0, .02), (p[0] + math.sin(turn) * .12 * s, p[1] - math.cos(turn) * .12 * s, p[2] + .05 * s), (0, 0, turn))]
bones = skull((0, 0, 0), .3) + skull((.3, .12, 0), -.6, .9) + skull((.12, .1, .2), .1, .85)
for k in range(6):
    a = R(0, 6); p = Vector((R(-.35, .5), R(-.3, .3), .04)); d = Vector((math.cos(a), math.sin(a), R(0, .15))) * .22
    bones.append(tube([(p - d, .04), (p - d * .8, .022), (p + d * .8, .022), (p + d, .042)], BONE, 5))
add("kemikler", *bones)

objs = list(parts.values())
bake(objs, "mezarlik", 1024 if FAST else 2048, 6 if FAST else 10)
for name, l in lights.items():
    parts[name] = join([parts[name], l], name)
# Uzak kuleler: sis içinde silüet; dokuda yer tutmaz.
def tower(name, w, h, spikes):
    o = [put(block((w, w, h), STONE, .15, 3, 0, taper=.12), (0, 0, h / 2)), put(lathe([(w * .62, 0), (w * .5, h * .03), (w * .2, h * .25), (.02, h * .5)], STONE, 6, .05), (0, 0, h))]
    for k in range(spikes):
        a = math.tau * k / spikes + .78; r = w * .58
        o.append(put(lathe([(w * .13, 0), (w * .12, h * .75), (.01, h * 1.05)], STONE, 5, .04), (math.cos(a) * r, math.sin(a) * r, 0)))
    t = join(o, name); t.data.materials.clear(); t.data.materials.append(bpy.data.materials["boya"])
    uv = t.data.uv_layers.new(name="UVMap")
    ref = parts["sutun"].data.uv_layers[0].data[0].uv
    for d in uv.data: d.uv = ref
    parts[name] = t
tower("kule_0", 3.2, 13, 4); tower("kule_1", 2.2, 17, 0); tower("kule_2", 4.5, 9, 4)
export(list(parts.values()), "assets/models/MDL_024.glb", 45000)
